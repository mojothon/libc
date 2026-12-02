"""Check that every symbol this package calls is one the C library exports.

A binding is a name in a string and a signature next to it. Both can be
right while the symbol itself is not there: `isascii_l` is a macro in
glibc's `<ctype.h>` with no symbol behind it, and nothing about the call
says so. The mistake only shows up when the loader goes looking, which is
to say at run time, in whichever job happens to be the one that calls it.

`check-prototypes` cannot catch this: it reads what the headers declare,
and a symbol that is only declared is one it has nothing to compare
against, so it skips it. This asks the libraries instead, with `nm`.

Whether a symbol has to be there depends on the branch it is called from.
One called inside `comptime if CompilationTarget.is_macos()` is not
supposed to exist here, and one in the `else` of that is not supposed to
exist there. Only the unbranched ones have to be everywhere.
"""

import importlib.util
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SOURCES = sorted((ROOT / "src" / "libc").rglob("*.mojo"))

# Symbols called unbranched that no library here exports. Each one is a
# platform difference that has been looked at and written up in the
# docstring of the call, so this says so rather than failing: the point of
# the check is the next one, not these.
#
# Two names used to be excused here on the grounds that the BSDs export
# them, and the BSD that mattered was not asked: `isascii_l` is a macro on
# glibc with no symbol behind it and is absent from Darwin's `_ctype.h`,
# and `sched_getcpucount` is FreeBSD's, absent from both. Both were bound,
# compiled, and could not be called anywhere. They are gone; the guard at
# the bottom of this file is what would have said so.
KNOWN_MISSING = {
    # Linux-specific man pages (epoll(7), getrandom(2), mlock2(2), prctl(2))
    # say so on the first line: the symbols are not on the other side at all.
    "epoll_create": "Linux only; Darwin has kqueue instead",
    "eventfd": "Linux only; <sys/eventfd.h> is not on the other side",
    "eventfd_read": "Linux only; <sys/eventfd.h> is not on the other side",
    "eventfd_write": "Linux only; <sys/eventfd.h> is not on the other side",
    "epoll_create1": "Linux only; Darwin has kqueue instead",
    "get_nprocs": "Linux only; <sys/sysinfo.h> is not on the other side",
    "get_nprocs_conf": "Linux only; <sys/sysinfo.h> is not on the other side",
    "get_phys_pages": "Linux only; <sys/sysinfo.h> is not on the other side",
    "get_avphys_pages": "Linux only; <sys/sysinfo.h> is not on the other side",
    "sysinfo": "Linux only; <sys/sysinfo.h> is not on the other side",
    "getrandom": "Linux only; Darwin uses arc4random_buf",
    "sigqueue": "Linux only; Darwin's <signal.h> declares neither of the three",
    "sigwaitinfo": "Linux only; Darwin's <signal.h> declares neither of the three",
    "sigtimedwait": "Linux only; Darwin's <signal.h> declares neither of the three",
    "inotify_init": "Linux only; <sys/inotify.h> is not on the other side",
    "timer_create": "Linux only; <time.h> is not on the other side",
    "timer_delete": "Linux only; <time.h> is not on the other side",
    "timer_getoverrun": "Linux only; <time.h> is not on the other side",
    "timer_gettime": "Linux only; <time.h> is not on the other side",
    "timer_settime": "Linux only; <time.h> is not on the other side",
    "inotify_init1": "Linux only; <sys/inotify.h> is not on the other side",
    "inotify_add_watch": "Linux only; <sys/inotify.h> is not on the other side",
    "inotify_rm_watch": "Linux only; <sys/inotify.h> is not on the other side",
    "mlock2": "Linux only; mlock2(2) is a Linux-specific call",
    "prctl": "Linux only; prctl(2) is a Linux-specific call",
    "thrd_create": "Linux only; Darwin has no <threads.h> at all",
    "thrd_equal": "Linux only; Darwin has no <threads.h> at all",
    "thrd_current": "Linux only; Darwin has no <threads.h> at all",
    "thrd_sleep": "Linux only; Darwin has no <threads.h> at all",
    "thrd_exit": "Linux only; Darwin has no <threads.h> at all",
    "thrd_detach": "Linux only; Darwin has no <threads.h> at all",
    "thrd_join": "Linux only; Darwin has no <threads.h> at all",
    "thrd_yield": "Linux only; Darwin has no <threads.h> at all",
    "call_once": "Linux only; Darwin has no <threads.h> at all",
    "mtx_init": "Linux only; Darwin has no <threads.h> at all",
    "mtx_lock": "Linux only; Darwin has no <threads.h> at all",
    "mtx_timedlock": "Linux only; Darwin has no <threads.h> at all",
    "mtx_trylock": "Linux only; Darwin has no <threads.h> at all",
    "mtx_unlock": "Linux only; Darwin has no <threads.h> at all",
    "mtx_destroy": "Linux only; Darwin has no <threads.h> at all",
    "cnd_init": "Linux only; Darwin has no <threads.h> at all",
    "cnd_signal": "Linux only; Darwin has no <threads.h> at all",
    "cnd_broadcast": "Linux only; Darwin has no <threads.h> at all",
    "cnd_wait": "Linux only; Darwin has no <threads.h> at all",
    "cnd_timedwait": "Linux only; Darwin has no <threads.h> at all",
    "cnd_destroy": "Linux only; Darwin has no <threads.h> at all",
    "tss_create": "Linux only; Darwin has no <threads.h> at all",
    "tss_get": "Linux only; Darwin has no <threads.h> at all",
    "tss_set": "Linux only; Darwin has no <threads.h> at all",
    "tss_delete": "Linux only; Darwin has no <threads.h> at all",
    "mbrtoc16": "Linux only; Darwin has no <uchar.h> at all",
    "mbrtoc32": "Linux only; Darwin has no <uchar.h> at all",
    "c16rtomb": "Linux only; Darwin has no <uchar.h> at all",
    "c32rtomb": "Linux only; Darwin has no <uchar.h> at all",
    "ppoll": "Linux only; ppoll(2) is a Linux-specific call",
    "remap_file_pages": "Linux only; the man page is gone and the call is no-op on the other side",
    # The ports are the machine's own ground, and the word for them is
    # x86's: aarch64's glibc does not export the calls at all, there
    # being no ports to say the word about. The test is guarded and the
    # asking is had where the machine has ports.
    # `pthread_atfork` is a name x86-64's glibc exports as a weak leftover
    # and aarch64's does not export at all -- the third machine is what
    # found the difference. The built form carries the answer where the
    # symbol is missing: the linker finds no definition and the register
    # call answers 0, which `tests/test_atfork.mojo` asserts.
    "pthread_atfork": "aarch64's glibc does not export it; x86-64's does, weakly",
    "ioperm": "aarch64's glibc does not export it; the ports are x86's own ground",
    "iopl": "aarch64's glibc does not export it; the ports are x86's own ground",
    # `atexit` and `at_quick_exit` are the sayings of the going, and
    # glibc keeps them in what stands beside the library and links
    # them from there -- `libc_nonshared.a`, which a built form asks
    # and a just-in-time run looks up in vain.
    "atexit": "glibc links it from what stands beside the library; a just-in-time run looks it up in vain",
    # `fpurge` is the name the Darwin side of the binding calls, and the headers
    # this machine parses are glibc's: the library here keeps the same call
    # under two underscores, and exports it. The macOS run skips this check
    # for want of a library to compare against, so the name is excused here
    # rather than there.
    "fpurge": "Darwin's spelling of the call glibc keeps as __fpurge",
    "at_quick_exit": "glibc links it from what stands beside the library; a just-in-time run looks it up in vain",
}


def library_symbols() -> set[str]:
    """Every name the libraries on this machine make callable.

    `T` is a definition, `i` an ifunc and `W` a weak one, and all three
    are called the same way from here. The `@GLIBC_2.x` suffix is a
    version, not part of the name.
    """
    have = set()
    for lib in ("libc.so.6", "libm.so.6", "libpthread.so.0", "libdl.so.2", "librt.so.1"):
        found = subprocess.run(
            ["cc", f"-print-file-name={lib}"], capture_output=True, text=True
        ).stdout.strip()
        if not found or "/" not in found:
            continue
        out = subprocess.run(
            ["nm", "-D", found], capture_output=True, text=True
        ).stdout
        for line in out.split("\n"):
            parts = line.split()
            if len(parts) == 3 and parts[1] in ("T", "i", "W"):
                have.add(parts[2].split("@")[0])
    return have


def branch_of(lines: list[str], i: int) -> str:
    """Which side of a `comptime if` line `i` sits on, if any.

    Returns `macos`, `linux` or `plain`. A symbol called on one side only
    has to exist on that side; one called plainly has to exist on both.
    """
    stack = []  # (indentation of the `if`, which branch the current block is)
    for j in range(i):
        line = lines[j]
        if not line.strip() or line.strip().startswith("#"):
            continue
        indent = len(line) - len(line.lstrip())
        while stack and indent <= stack[-1][0]:
            stack.pop()
        stripped = line.strip()
        if stack and stripped.startswith("else:"):
            if stack[-1][1] == "macos":
                stack[-1] = (stack[-1][0], "linux")
            continue
        if stripped.startswith("comptime if"):
            stack.append((indent, "macos" if "is_macos" in stripped else "other"))
    return stack[-1][1] if stack else "plain"


# Two calls cannot be bound at all, and it is not about the signature the
# C header gives them: the Mojo standard library declares both names itself,
# `std.io` keeping a `FILE *` of its own, and a second declaration of a name
# that is already declared is refused at compile time — `error: existing
# function with conflicting signature` out of `std/ffi`, and only in the
# module where the call is made, so a binding for one sits here looking bound
# until somebody calls it. Three lines that import nothing from this package
# are enough to see it:
#
#     from std.ffi import external_call
#     def main():
#         print(Int(external_call["fflush", Int32]()))
#
# Every other `FILE *` call in the package is fine, so this is about the two
# names. Both were bound until a test asked them something; they are gone,
# and this is what keeps them from being added back.
STDLIB_OWNS = {
    "fflush": "std.io declares it; a second declaration will not compile",
    "fdopen": "std.io declares it, as it declares `fflush`",
}


def load(name: str):
    """The other check holds half of the answer to this one's question."""
    path = ROOT / "scripts" / f"{name}.py"
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


# A name excused here and also excused there is one this machine says nothing
# about: no header declares it, so `check-prototypes` had nothing to compare
# it against, and no library exports it, so the walk above found nothing.
# Two silences are not one yes. What they hid was two bindings that could be
# called on neither of the platforms this package targets — `isascii_l` and
# `sched_getcpucount` — each sitting in the package looking bound until
# somebody called it.
SILENT = "called under a name neither declared nor exported here"


def main() -> int:
    have = library_symbols()
    if not have:
        print("  no library symbols to compare against")
        return 0

    called = {}  # name -> (file, branch)
    for path in SOURCES:
        text = path.read_text(errors="ignore")
        lines = text.split("\n")
        for i, line in enumerate(lines):
            # The symbol may be on the same line as `external_call[`,
            # or on one of the next few if the call was broken across
            # lines for legibility. `branch_of` looks at the line of
            # the `external_call` itself, not the symbol.
            if "external_call" not in line:
                continue
            m = re.search(r'"(\w+)"', line)
            if m:
                name = m.group(1)
            else:
                name = None
                for j in range(i + 1, min(i + 6, len(lines))):
                    m2 = re.search(r'"(\w+)"', lines[j])
                    if m2:
                        name = m2.group(1)
                        break
                if not name:
                    continue
            branch = branch_of(lines, i)
            # One called plainly anywhere counts as called everywhere.
            if name in called and called[name][1] == "plain":
                continue
            if name not in called or branch == "plain":
                called[name] = (str(path.relative_to(ROOT)), branch)

    print(f"  {len(called)} symbols are called through external_call")
    print(f"  {len(have)} names are exported by the libraries here")

    # `other` is a `comptime if` about something other than the platform, so
    # treat it as unbranched: it is not known to be about one side.
    must_exist = {
        n: v for n, v in called.items() if v[1] in ("plain", "other")
    }
    darwin_only = {n: v for n, v in called.items() if v[1] == "macos"}
    linux_only = {n: v for n, v in called.items() if v[1] == "linux"}

    missing = {n: v for n, v in must_exist.items() if n not in have}
    unexpected = {
        n: v
        for n, v in list(darwin_only.items()) + list(linux_only.items())
        if n in have and v[1] == "macos"
    }

    print(
        f"\n  {len(darwin_only)} are called on Darwin only,"
        f" {len(linux_only)} here only,"
        f" {len(must_exist)} on both"
    )

    # A name the standard library already declares compiles fine and fails
    # where it is called, which is the one place this walk cannot look, so
    # it is checked by name rather than by trying it.
    owned = {n: v for n, v in called.items() if n in STDLIB_OWNS}
    if owned:
        print("\n  bound under a name the standard library already declares:")
        for name in sorted(owned):
            where, _ = owned[name]
            print(f"    {name:24} {where} -- {STDLIB_OWNS[name]}")

    unexplained = {n: v for n, v in missing.items() if n not in KNOWN_MISSING}
    if missing:
        print("\n  called but not exported here:")
        for name in sorted(missing):
            where, _ = missing[name]
            why = KNOWN_MISSING.get(name)
            note = f" -- {why}" if why else ""
            print(f"    {name:24} {where}{note}")

    # The other half of the silence: `check-prototypes` keeps the names no
    # header here declares, and one that is excused by both lists has nothing
    # on this machine saying it exists at all.
    silent = sorted(
        name for name in KNOWN_MISSING if name in load("check-prototypes").NOT_DECLARED_HERE
    )
    if silent:
        print("\n  excused here and excused there:")
        for name in silent:
            where, _ = called.get(name, ("", ""))
            print(f"    {name:24} {where}")

    print()
    if unexplained:
        print("  *** symbols that are called everywhere but exported nowhere ***")
        return 1
    if silent:
        print(f"  *** {SILENT}: neither this platform nor a header here says it is there ***")
        return 1
    if owned:
        print("  *** names the standard library owns, which will not compile ***")
        return 1
    print("  every symbol that has to be here is here")
    return 0


if __name__ == "__main__":
    sys.exit(main())
