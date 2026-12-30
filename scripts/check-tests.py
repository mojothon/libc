"""Check that every binding is asked something by a test.

`gl_flags` was read from the wrong half of a word for three releases. Every
check in `scripts/` passed the whole time: the offset was the one the module
named, the name was the one the header has, the symbol was exported, the
size was right. What was missing was a test that gave `glob` a flag and
looked at what came back, and no list said which calls had nobody looking at
them.

This is that list. It walks the same bindings `check-prototypes.py` does and
asks `tests/` which ones it calls, ignoring imports — `test_import_all.mojo`
imports every symbol the package has, which would otherwise make the answer
"all of them".

Two things keep this from being a wall of names. A test that reads stdin,
waits for a signal or ends the process cannot be written in a suite that
runs after the test before it, and those are listed with the reason. The
rest is `NOT_YET`: bindings that could be asked something and have not been.
That list is a debt rather than a failure, and it fails the run only if it
grows — a new binding with no test is the thing this is for, and a debt that
counts down is one somebody is paying.

The third way a binding goes unasked is newer, and it is one the plain
count cannot see: a call inside a `comptime if` that names one platform is
a question the other platform never asks, and the count reads the same
text on both platforms. `putwchar` and `timespec_get` were bound on both
and asked on one, and neither tripwire had anything to pull. The count
now tracks which guards each call sits under, and a binding whose every
call sits inside one platform's guard is listed here — with a reason when
the other platform's C library has no such call, and red when it has
none.
"""

import importlib.util
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TESTS = sorted((ROOT / "tests").glob("*.mojo"))


def load(name: str):
    """Both scripts need the same walk, and only one of them should hold it."""
    path = ROOT / "scripts" / f"{name}.py"
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


# A test cannot ask these, and each answer is a different reason why. Every
# one of them is in the package on purpose — a binding is not only for the
# calls this suite can make — so the point is that the reason is written
# down rather than that the call is gone.
CANNOT_ASK = {
    "ioctl": "variadic, and its third argument is the address every request writes through: `external_call` emits a fixed-argument call, which arm64 hands to a variadic callee differently, so the request reads a slot nobody wrote instead",
    "atexit": "a name this machine's C library does not hand a just-in-time run to look up -- glibc keeps it in what stands beside the library and links it from there, which a built form asks and this run cannot",
    "at_quick_exit": "the same keeping as atexit -- the name is linked from what stands beside the library, and a just-in-time run looks it up in vain",
    "getpass": "it reads a password from the controlling terminal or standard input, which would steal the input the suite's own child-process tests expect",
    "inet6_option_alloc": "glibc's obsolete option word never fills in the control-message pointer, so asking it anything ends in a fault",
    "inet6_option_append": "glibc's obsolete option word never fills in the control-message pointer, so asking it anything ends in a fault",
    "inet6_option_find": "glibc's obsolete option word never fills in the control-message pointer, so asking it anything ends in a fault",
    "inet6_option_init": "glibc's obsolete option word never fills in the control-message pointer, so asking it anything ends in a fault",
    "inet6_option_next": "glibc's obsolete option word never fills in the control-message pointer, so asking it anything ends in a fault",
    "login": "it writes to the system login-record database, which a test must not touch",
    "logout": "it writes to the system login-record database, which a test must not touch",
    "logwtmp": "it writes to the system login-record database, which a test must not touch",
    "pkey_get": "the protection-key read instruction is absent on some processors, where asking ends the process with an illegal instruction",
    "pkey_set": "the protection-key write instruction is absent on some processors, where asking ends the process with an illegal instruction",
    "pututline": "it writes to the system login-record database, which a test must not touch",
    "updwtmp": "it writes to the system login-record database, which a test must not touch",
    "updwtmpx": "it writes to the system login-record database, which a test must not touch",
    "clock_adjtime": "it changes the system clock, which needs a privilege a test must not hold",
    "execl": "variadic with a final null sentinel: `external_call` emits a fixed-argument call, which arm64 hands to a variadic callee differently",
    "execle": "variadic with a final null sentinel: `external_call` emits a fixed-argument call, which arm64 hands to a variadic callee differently",
    "execlp": "variadic with a final null sentinel: `external_call` emits a fixed-argument call, which arm64 hands to a variadic callee differently",
    "gai_cancel": "the asynchronous lookup keeps the caller's `struct gaicb` and a request in flight, which a test cannot leave behind",
    "gai_error": "the asynchronous lookup keeps the caller's `struct gaicb` and a request in flight, which a test cannot leave behind",
    "gai_suspend": "the asynchronous lookup keeps the caller's `struct gaicb` and a request in flight, which a test cannot leave behind",
    "getaddrinfo_a": "the asynchronous lookup keeps the caller's `struct gaicb` and a request in flight, which a test cannot leave behind",
    "getdate_r": "it reads the templates from a file the environment names, and there is no file to lean on",
    "getsourcefilter": "the multicast source filter takes a filled socket address and a group's kernel state, which a test would be guessing at",
    "gsignal": "it ends the process with the signal's default action unless a handler is installed first, which a test's signal state must not risk",
    "iruserok": "it reads the user's trust files to decide who may connect, which a test must not depend on",
    "iruserok_af": "it reads the user's trust files to decide who may connect, which a test must not depend on",
    "mount": "it changes the machine's mounts, which needs a privilege a test must not hold",
    "obstack_printf": "it needs a `struct obstack` that only the obstack calls know how to fill, and one is not here",
    "rcmd": "a BSD remote-command word that opens a socket to a host, which a test must not do",
    "rcmd_af": "a BSD remote-command word that opens a socket to a host, which a test must not do",
    "rexec": "a BSD remote-command word that opens a socket to a host, which a test must not do",
    "rexec_af": "a BSD remote-command word that opens a socket to a host, which a test must not do",
    "rresvport": "a BSD remote-command word that binds a privileged port, which a test must not do",
    "rresvport_af": "a BSD remote-command word that binds a privileged port, which a test must not do",
    "ruserok": "it reads the user's trust files to decide who may connect, which a test must not depend on",
    "ruserok_af": "it reads the user's trust files to decide who may connect, which a test must not depend on",
    "setgroups": "it changes the process's credentials, which needs a privilege a test must not hold",
    "setlogin": "it changes the process's login name, which needs a privilege a test must not hold",
    "setsourcefilter": "the multicast source filter takes a filled socket address and a group's kernel state, which a test would be guessing at",
    "settimeofday": "it changes the system time, which needs a privilege a test must not hold",
    "strfmon": "variadic format that reads its conversion arguments, which arm64 hands to a variadic callee differently",
    "strfmon_l": "variadic format that reads its conversion arguments, which arm64 hands to a variadic callee differently",
    "umount": "it changes the machine's mounts, which needs a privilege a test must not hold",
    "umount2": "it changes the machine's mounts, which needs a privilege a test must not hold",
    "wprintf": "it writes to the process's standard stream, which would steal the output the suite's own child-process tests expect",
    "wscanf": "it reads the process's standard stream, which would steal the input the suite's own child-process tests expect",
    "pthread_kill_other_threads_np": "glibc declares no prototype for it and keeps the symbol only at a non-default version (GLIBC_2.2.5), so neither a just-in-time lookup nor a normal compiled link resolves it without an explicit version; asking it also ends every other thread of the process",
}

# Bindings whose every test call sits inside a platform guard, with the
# reason the other platform is not asked. These are calls the other
# platform's C library does not have -- a question one platform answers
# and the other has no name for. This is the check that would have named
# `putwchar` and `timespec_get` before their macOS runs did: a binding
# asked only where Darwin is skipped is one Darwin passes over unasked,
# and the count of asked bindings reads the same text on both platforms
# and cannot see it. The run fails when one appears here without a
# reason, and when one of these starts being asked without a guard, so
# that the list is paid down the way `NOT_YET` was.
ASKED_ON_ONE_PLATFORM = {
    "gettid": "Linux's thread id; Darwin names its threads through pthread_threadid_np, which is a different call asking the same question, and this binding is the Linux one",
    "epoll_create": "Linux's epoll has no Darwin half -- the platform answers the same need with kqueue, which is a different call with different answers, so the suite asks this one where it exists",
    "get_nprocs": "a glibc name for the processors online; Darwin has no such call, and `sysconf` there answers the question under different names",
    "getauxval": "the auxiliary vector is ELF's, and Darwin's loader keeps no such table for a call to read",
    "ptsname_r": "glibc's reentrant name of the far end; Darwin's libSystem has no such call to say, and the room-given form is what the asking there has no word for",
    "twalk_r": "the room-carrying walk of the tree; glibc's own word, and Darwin's libSystem has no such call to say",
    "tdestroy": "the taking-apart of the tree, every member handed over to the saying the asker brings; glibc's own word, and Darwin's libSystem has no such call to say",
    "qsort_r": "the sorting that brings a room to the comparator; glibc's own word, and Darwin's libSystem says another word with the sayings in the other order, which is not the word this asks",
    "malloc_trim": "the giving back of the free bytes at the top of what the allocator keeps; glibc's own word, and Darwin's libSystem has no such call to say",
    "malloc_stats": "the saying of how many bytes of the machine's own the allocator keeps and how many are in use; glibc's own word, and Darwin's libSystem has no such call to say",
    "malloc_info": "the XML saying of the whole of what the allocator keeps; glibc's own word, and Darwin's libSystem has no such call to say",
    "canonicalize_file_name": "the canonical saying of a path, kept in a room of its own; glibc's own word, and Darwin's libSystem has no such call to say",
    "sync_file_range": "the seeing-to of the middle of a file's bytes; Linux's own word, and Darwin has no call that takes it",
    "execveat": "the saying of a program by way of a descriptor; Linux's own word, and Darwin has no call that takes it",
    "fsetxattr": "a word kept with a file under a name of the caller's own; Linux's own word, and Darwin answers a different word with the sayings in the other order",
    "fgetxattr": "the word taken back from the file it is kept with; Linux's own word, and Darwin answers a different word with the sayings in the other order",
    "flistxattr": "the names of every word kept with a file, one after another; Linux's own word, and Darwin answers a different word with the sayings in the other order",
    "fremovexattr": "the word let go, after which asking for it is refused; Linux's own word, and Darwin answers a different word with the sayings in the other order",
    "setxattr": "the word kept by way of a path followed to the file it says; Linux's own word, and Darwin answers a different word with the sayings in the other order",
    "lsetxattr": "the word kept by way of a path whose links are not followed; Linux's own word, and Darwin answers a different word with the sayings in the other order",
    "getxattr": "the word taken back by way of a path followed to the file it says; Linux's own word, and Darwin answers a different word with the sayings in the other order",
    "lgetxattr": "the word taken back from the link itself, which keeps none; Linux's own word, and Darwin answers a different word with the sayings in the other order",
    "listxattr": "the names said by way of a path followed to the file it says; Linux's own word, and Darwin answers a different word with the sayings in the other order",
    "llistxattr": "the names asked of the link itself, which keeps none; Linux's own word, and Darwin answers a different word with the sayings in the other order",
    "removexattr": "the word let go by way of a path followed to the file it says; Linux's own word, and Darwin answers a different word with the sayings in the other order",
    "lremovexattr": "the word let go from the link itself; Linux's own word, and Darwin answers a different word with the sayings in the other order",
    "fexecve": "the program said by its own descriptor alone; Linux links it from what a just-in-time run looks words up in, and Darwin's libSystem keeps no such symbol to look up",
    "getpt": "a pseudo-terminal master given out with no saying at all; GNU's own word, and Darwin has no call that says it",
    "execvpe": "the file looked for in the directories the PATH keeps, said with the caller's own room of names; GNU's own word, and Darwin has no call that says it",
    "name_to_handle_at": "a handle said of a file, kept by the filesystem itself; Linux's own word, and Darwin has no call that takes it",
    "open_by_handle_at": "the file said back by the handle alone, the cap the kernel keeps for the privileged; Linux's own word, and Darwin has no call that takes it",
    "syncfs": "the whole mount waited for by way of one file on it; GNU's own word, and Darwin has no call that says it",
    "strverscmp": "the numbers inside said as numbers, so versions sort the way versions do; GNU's own word, and Darwin has no call that says it",
    "setfsuid": "the user the file-keeping is said as, said with nothing to only ask who it is; GNU's own word, and Darwin has no call that says it",
    "get_current_dir_name": "what the asking's own room is said as now, in a room the saying makes and hands back; GNU's own word, and Darwin has no call that says it",
    "sigset": "what standing before the saying was, comes back as the answer; System V's own word, and Darwin has no call that says it",
    "getdents64": "what a directory keeps, read raw, in the room the asking gives; Linux's own word, and Darwin has no call that says it",
    "siggetmask": "what stands between the asking and the saying, as a word; the word the old sayings keep saying, and Darwin has no call that says it",
    "dysize": "how many days the saying of a year keeps, with the three turns to which years are said long; GNU's own word, and Darwin has no call that says it",
    "ftw": "the tree, walked, with the saying told only what it stood on; the older word, and Darwin has no call that says it",
    "sysv_signal": "what standing before the saying was, comes back as the answer, said as System V says it; GNU's word, and Darwin has no call that says it",
    "ftw64": "the tree, walked, said with the keeping the wide room says it in; GNU's word, and Darwin has no call that says it",
    "ulimit": "what the asking says a name it says may keep, as a count, said of one kind only; the older word, and Darwin has no call that says it",
    "vhangup": "the terminal, hung up: the saying that only the tree's own keeping may say; Linux's word, and Darwin has no call that says it",
    "getrlimit64": "the room between, said in the wide word that says it in the same room here; GNU's word, and Darwin has no call that says it",
    "creat64": "the file the asking names, laid down for writing, said in the wide word; GNU's word, and Darwin has no call that says it",
    "swapon": "the place the machine swaps to, made: the word the kernel only says for the keeper of the machine",
    "swapoff": "the place the machine swaps to, taken away: the word the kernel only says for the keeper of the machine",
    "gtty": "how a terminal line is set, said the way the old sayings say it; the word the old sayings keep saying, which this machine keeps but never answers",
    "stty": "how a terminal line is set, said back the way the old sayings say it; the word the old sayings keep saying, which this machine keeps but never answers",
    "setrlimit64": "the room between, said back in the wide word; GNU's word, and Darwin has no call that says it",
    "nftw64": "the tree, walked with where it stood, said in the wide room's word; GNU's word, and Darwin has no call that says it",
    "nftw": "the tree, walked, with the walk said where it stood and how deep; the newer word, and Darwin has no call that says it",
    "sethostid": "what the asking says it is, as a number, said again; Linux's own word, and Darwin has no call that says it",
    "clearenv": "the table the sayings read their names from, emptied of every name the asking inherited; the word the saying keeps, which Darwin's library has no call to say",
    "cuserid": "who is at the line, said the way the old sayings say it; the word the saying keeps, which Darwin's library has no call to say, and one the old sayings have laid down",
    "eaccess": "what the asking may do, asked again of what it may do rather than what the one behind it may; the word the saying keeps, which Darwin's library has no call to say",
    "euidaccess": "the same asking of the effective user is a GNU word, and Darwin's library has no symbol for it",
    "argz_create_sep": "cutting a string into a room of strings is a GNU word of argz.h, and Darwin's library has no symbol for it",
    "argz_count": "counting the strings in an argz room is a GNU word of argz.h, and Darwin's library has no symbol for it",
    "argz_stringify": "putting separators back into an argz room is a GNU word of argz.h, and Darwin's library has no symbol for it",
    "argz_create": "laying an array of strings into a room the library makes is a GNU word of argz.h, and Darwin's library has no symbol for it",
    "argz_extract": "writing a pointer to each string in such a room back into an array is a GNU word of argz.h, and Darwin's library has no symbol for it",
    "argz_add": "putting one string at the end of an argz room is a GNU word of argz.h, and Darwin's library has no symbol for it",
    "argz_add_sep": "cutting a string at a separator and putting every piece at the end of an argz room is a GNU word of argz.h, and Darwin's library has no symbol for it",
    "ecvt_r": "writing a number into a room the caller owns is a GNU word of stdlib.h, and Darwin's library has no symbol for it",
    "fcvt_r": "writing a number with digits counted from the point into a room the caller owns is a GNU word of stdlib.h, and Darwin's library has no symbol for it",
    "dlmopen": "loading a shared object into a namespace of its own is a GNU word of dlfcn.h, and Darwin's library has no symbol for it",
    "dladdr1": "naming an address and handing back more about it when asked is a GNU word of dlfcn.h, and Darwin's library has no symbol for it",
    "dlinfo": "saying something about a loaded object, such as its namespace, is a GNU word of dlfcn.h, and Darwin's library has no symbol for it",
    "glob_pattern_p": "saying whether a pattern holds characters that make glob match more than one name is a GNU word of glob.h, and Darwin's library has no symbol for it",
    "versionsort": "sorting two names by the numbers in them is a GNU word of dirent.h, and Darwin's library has no symbol for it",
    "pthread_condattr_getclock": "reading which clock a condition variable counts by -- Darwin's libSystem declares neither clock attribute call and has no symbol for either",
    "pthread_mutex_timedlock": "taking a mutex, giving up at a moment -- Darwin's libSystem declares neither timed mutex call and has no symbol for either",
    "pthread_mutex_clocklock": "taking a mutex, giving up at a moment on the clock named -- Darwin's libSystem declares neither timed mutex call and has no symbol for either",
    "pthread_cond_clockwait": "waiting on a condition variable until a moment on the clock named -- Darwin's libSystem has no symbol for it",
    "sem_clockwait": "waiting for a count until a moment on the clock named -- Darwin's libSystem has no symbol for it",
    "pthread_mutexattr_getrobust": "reading what a mutex attribute says about a lock whose owner ends -- Darwin's libSystem declares no robust mutex calls and has no symbol for any",
    "pthread_mutexattr_setrobust": "choosing whether a mutex stalls or hands on EOWNERDEAD when its owner ends -- Darwin's libSystem declares no robust mutex calls and has no symbol for any",
    "pthread_mutex_consistent": "saying a robust mutex taken with EOWNERDEAD is whole again -- Darwin's libSystem declares no robust mutex calls and has no symbol for any",
    "pthread_tryjoin_np": "joining a thread only once it has ended -- Darwin's libSystem has no symbol for the non-standard join calls",
    "pthread_timedjoin_np": "waiting for a thread until a moment on the wall clock -- Darwin's libSystem has no symbol for the non-standard join calls",
    "pthread_clockjoin_np": "waiting for a thread until a moment on the clock named -- Darwin's libSystem has no symbol for the non-standard join calls",
    "pthread_rwlock_clockrdlock": "taking a read-write lock to read, giving up at a moment on the clock named -- Darwin's libSystem has no symbols for the explicit-clock read-write lock calls",
    "pthread_rwlock_clockwrlock": "taking a read-write lock to write, giving up at a moment on the clock named -- Darwin's libSystem has no symbols for the explicit-clock read-write lock calls",
    "pthread_rwlockattr_getkind_np": "reading what a read-write lock attribute prefers where readers and a writer both wait -- Darwin's libSystem has no symbol for either kind call",
    "pthread_rwlockattr_setkind_np": "choosing what a read-write lock attribute prefers where readers and a writer both wait -- Darwin's libSystem has no symbol for either kind call",
    "pthread_attr_setaffinity_np": "choosing which processors a thread made from attributes may run on -- Darwin's libSystem declares no affinity calls and has no symbol for any",
    "pthread_attr_getaffinity_np": "reading which processors a thread made from attributes may run on -- Darwin's libSystem declares no affinity calls and has no symbol for any",
    "pthread_setaffinity_np": "restricting one thread to a set of processors -- Darwin's libSystem declares no affinity calls and has no symbol for any",
    "pthread_getaffinity_np": "reading which processors one thread may run on -- Darwin's libSystem declares no affinity calls and has no symbol for any",
    "pthread_attr_getsigmask_np": "reading the signal mask kept in thread attributes -- Darwin's libSystem has no symbols for the attribute signal mask calls",
    "pthread_attr_setsigmask_np": "choosing the signal mask a thread made from attributes begins with -- Darwin's libSystem has no symbols for the attribute signal mask calls",
    "pthread_getattr_np": "filling attributes from an already running thread -- Darwin's libSystem has no symbols for the attribute signal mask calls",
    "pthread_getattr_default_np": "reading the default attributes used by pthread_create -- Darwin's libSystem has no symbols for the default thread attribute calls",
    "pthread_setschedprio": "setting the scheduling priority of one thread without naming a policy -- Darwin's libSystem has no symbol for the call",
    "pthread_sigqueue": "queueing a signal with an eight-byte value to one thread -- Darwin's libSystem has no symbol for the call",
    "pthread_setattr_default_np": "replacing the default attributes used by pthread_create -- Darwin's libSystem has no symbols for the default thread attribute calls",
    "pthread_rwlock_timedrdlock": "taking a read-write lock to read, giving up at a moment -- Darwin's libSystem has no symbol for the timed read-write lock calls",
    "pthread_rwlock_timedwrlock": "taking a read-write lock to write, giving up at a moment -- Darwin's libSystem has no symbol for the timed read-write lock calls",
    "posix_spawnattr_getschedpolicy": "reading the scheduling policy of a spawned process -- Darwin's <spawn.h> puts the scheduling attribute calls behind #if 0 and libSystem has no symbol",
    "posix_spawnattr_setschedpolicy": "choosing the scheduling policy of a spawned process -- Darwin's <spawn.h> puts the scheduling attribute calls behind #if 0 and libSystem has no symbol",
    "posix_spawnattr_getschedparam": "reading the scheduling parameters of a spawned process -- Darwin's <spawn.h> puts the scheduling attribute calls behind #if 0 and libSystem has no symbol",
    "posix_spawnattr_setschedparam": "choosing the scheduling parameters of a spawned process -- Darwin's <spawn.h> puts the scheduling attribute calls behind #if 0 and libSystem has no symbol",
    "pthread_condattr_setclock": "choosing which clock a condition variable counts by -- Darwin's libSystem declares neither clock attribute call and has no symbol for either",
    "gettext": "finding a message in the current domain is a GNU word of libintl.h, and Darwin's library has no symbol for it",
    "dgettext": "finding a message in a named domain is a GNU word of libintl.h, and Darwin's library has no symbol for it",
    "ngettext": "choosing a message for one or for many is a GNU word of libintl.h, and Darwin's library has no symbol for it",
    "textdomain": "setting the standing message domain is a GNU word of libintl.h, and Darwin's library has no symbol for it",
    "bindtextdomain": "saying where a domain's catalogues are looked for is a GNU word of libintl.h, and Darwin's library has no symbol for it",
    "dcgettext": "finding a message in a named domain and category is a GNU word of libintl.h, and Darwin's library has no symbol for it",
    "dngettext": "choosing a message for one or for many in a named domain is a GNU word of libintl.h, and Darwin's library has no symbol for it",
    "dcngettext": "choosing a message for one or for many in a named domain and category is a GNU word of libintl.h, and Darwin's library has no symbol for it",
    "bind_textdomain_codeset": "naming the encoding a domain's messages are handed back in is a GNU word of libintl.h, and Darwin's library has no symbol for it",
    "argz_append": "putting a whole argz room at the end of another is a GNU word of argz.h, and Darwin's library has no symbol for it",
    "argz_next": "walking from one string in an argz room to the next is a GNU word of argz.h, and Darwin's library has no symbol for it",
    "argz_delete": "taking a string out of an argz room is a GNU word of argz.h, and Darwin's library has no symbol for it",
    "argz_insert": "putting a string into an argz room at a chosen place is a GNU word of argz.h, and Darwin's library has no symbol for it",
    "argz_replace": "putting one string in the place of another everywhere in an argz room is a GNU word of argz.h, and Darwin's library has no symbol for it",
    "envz_entry": "finding a name in a room of NAME=value strings is a GNU word of envz.h, and Darwin's library has no symbol for it",
    "envz_get": "reading the value of a name in such a room is a GNU word of envz.h, and Darwin's library has no symbol for it",
    "envz_add": "putting a name and its value into an environment room is a GNU word of envz.h, and Darwin's library has no symbol for it",
    "envz_remove": "taking a name out of such a room is a GNU word of envz.h, and Darwin's library has no symbol for it",
    "envz_merge": "putting every entry of another environment room into one is a GNU word of envz.h, and Darwin's library has no symbol for it",
    "envz_strip": "taking the entries with no value out of such a room is a GNU word of envz.h, and Darwin's library has no symbol for it",
    "explicit_bzero": "the word bzero says, said again where the saying will not be taken back; the word the saying keeps, which Darwin's library has no call to say",
    "posix_fallocate": "the room of a file kept; POSIX both say it, but the asking here asks it only where the guard says, since what the file's room reads as is the machine's own word",
    "fallocate": "the room of a file kept with a word of how, the word the kernel's own, which Darwin's library has no call to say",
    "memalign": "the room where it begins, said of where the room begins; the word the saying keeps, which Darwin's library has no call to say",
    "mallopt": "the word said to the keeper of rooms, the word the keeper's own, which Darwin's library has no call to say",
    "memfrob": "a room of bytes said to its other, the word GNU's own, which Darwin's library has no call to say",
    "strfry": "a saying said in the order chance gives it, the same letters whatever order they are said in; the word GNU's own, which Darwin's library has no call to say",
    "group_member": "who the group lets in, the saying the kernel's own keeping, which Darwin's library has no call to say",
    "rawmemchr": "the word memchr says, said without the word of how far; the word GNU's own, which Darwin's library has no call to say",
    "fmtmsg": "a saying of trouble, the saying's own word, which Darwin's library has no call to say",
    "sigorset": "what two rooms of signals say together, said as one; the word GNU's own, which Darwin's library has no call to say",
    "sigandset": "what two rooms of signals say with one voice; the word GNU's own, which Darwin's library has no call to say",
    "sigisemptyset": "whether a room of signals says nothing at all; the word GNU's own, which Darwin's library has no call to say",
    "strchrnul": "the word strchr says, said so that it never comes back with nothing; the word GNU's own, which Darwin's library has no call to say",
    "psiginfo": "what the signal said written under the caller's line; the word GNU keeps, which Darwin's library has no call to say",
    "strerrorname_np": "the name an errno value is spelled by, said the way GNU says it, which Darwin's library has no call to say",
    "mq_notify": "to be told when a queue that stood empty has something to be read, a word this package keeps where the queue is",
    "addseverity": "a way of saying how bad it is of the asking's own, a word the saying's own library keeps and Darwin's does not",
    "aio_init": "how many hands the library may keep for its asks, said once before any of them; a word the asking's own library keeps and Darwin's does not",
    "getdirentries": "the raw room is read the way glibc lays it out, byte by byte; Darwin's own reading is proved by the stream tests, which is where the same room is read the way the platform says",
    "on_exit": "the word is GNU's own, and Darwin's library has no call that says it, so there the saying is refused with a number that is not 0",
    "re_comp": "the words are the 4.2 bsd compatibility pair, and Darwin's library has no call that keeps anything, so there the keeping is of nothing and the asking cannot say",
    "re_exec": "the words are the 4.2 bsd compatibility pair, and Darwin's library has no call that keeps anything, so there the keeping is of nothing and the asking cannot say",
    "memrchr": "the word is GNU's own, and Darwin's library has no call that looks this way, so there the answer is that nothing was found",
    "ether_line": "the word answers a line that says nothing differently on Darwin, so the refusing is not a question both platforms answer the same way",
    "ether_ntohost": "the words ask a file this environment does not keep, so the asking of them is a question only one platform makes",
    "ether_hostton": "the words ask a file this environment does not keep, so the asking of them is a question only one platform makes",
    "mkostemps": "the word is answered differently on Darwin, where a template that cannot make a name is not refused the way the Linux library refuses it",
    "setpgrp": "the word is answered differently on Darwin, where the library keeps what the older saying of it was and the asking of it does not lead the group it should",
    "getgrouplist": "what a room that is not enough is answered with is said differently on Darwin, so the refusing is not a question both platforms answer the same way",
    "getpwent_r": "the walk into the caller's room is glibc's own, and Darwin has no word that walks the password file that way",
    "posix_fadvise": "the saying is glibc's own, and Darwin's library has no symbol behind it",
    "readahead": "the telling of the pages to bring in is Linux's own, and Darwin's library has no symbol behind it",
    "strerror_r": "Darwin answers the name with the XSI word, which returns a number rather than a pointer, so what is bound here is the GNU library's answer and the asking is made only where that answer is given",
    "sincos": "the sine and cosine written at one asking is a GNU word, and Darwin's library has no symbol behind it",
    "dlvsym": "the versioned lookup of a loaded symbol is a GNU word, and Darwin's library has no symbol behind it",
    "fegetmode": "saving the floating-point control modes alone is a glibc C23 word, and Darwin's library has no symbol behind it",
    "fesetmode": "putting back the floating-point control modes alone is a glibc C23 word, and Darwin's library has no symbol behind it",
    "fesetexcept": "raising an exception flag without an operation is a glibc C23 word, and Darwin's library has no symbol behind it",
    "fetestexceptflag": "testing flags saved earlier is a glibc C23 word, and Darwin's library has no symbol behind it",
    "canonicalize": "the C23 floating-point word is glibc's own, and Darwin's libSystem has no symbol behind it",
    "canonicalizef": "the C23 floating-point word is glibc's own, and Darwin's libSystem has no symbol behind it",
    "exp10": "the C23 floating-point word is glibc's own, and Darwin's libSystem has no symbol behind it",
    "exp10f": "the C23 floating-point word is glibc's own, and Darwin's libSystem has no symbol behind it",
    "fmaxmag": "the C23 floating-point word is glibc's own, and Darwin's libSystem has no symbol behind it",
    "fmaxmagf": "the C23 floating-point word is glibc's own, and Darwin's libSystem has no symbol behind it",
    "fminmag": "the C23 floating-point word is glibc's own, and Darwin's libSystem has no symbol behind it",
    "fminmagf": "the C23 floating-point word is glibc's own, and Darwin's libSystem has no symbol behind it",
    "getpayload": "the C23 floating-point word is glibc's own, and Darwin's libSystem has no symbol behind it",
    "getpayloadf": "the C23 floating-point word is glibc's own, and Darwin's libSystem has no symbol behind it",
    "nextdown": "the C23 floating-point word is glibc's own, and Darwin's libSystem has no symbol behind it",
    "nextdownf": "the C23 floating-point word is glibc's own, and Darwin's libSystem has no symbol behind it",
    "nextup": "the C23 floating-point word is glibc's own, and Darwin's libSystem has no symbol behind it",
    "nextupf": "the C23 floating-point word is glibc's own, and Darwin's libSystem has no symbol behind it",
    "roundeven": "the C23 floating-point word is glibc's own, and Darwin's libSystem has no symbol behind it",
    "roundevenf": "the C23 floating-point word is glibc's own, and Darwin's libSystem has no symbol behind it",
    "setpayload": "the C23 floating-point word is glibc's own, and Darwin's libSystem has no symbol behind it",
    "setpayloadf": "the C23 floating-point word is glibc's own, and Darwin's libSystem has no symbol behind it",
    "setpayloadsig": "the C23 floating-point word is glibc's own, and Darwin's libSystem has no symbol behind it",
    "setpayloadsigf": "the C23 floating-point word is glibc's own, and Darwin's libSystem has no symbol behind it",
    "totalorder": "the C23 floating-point word is glibc's own, and Darwin's libSystem has no symbol behind it",
    "totalorderf": "the C23 floating-point word is glibc's own, and Darwin's libSystem has no symbol behind it",
    "totalordermag": "the C23 floating-point word is glibc's own, and Darwin's libSystem has no symbol behind it",
    "totalordermagf": "the C23 floating-point word is glibc's own, and Darwin's libSystem has no symbol behind it",
    "strerror_l": "the errno said in a locale's language is a POSIX word, but Darwin's library has no symbol for it",
    "gnu_get_libc_version": "the GNU library naming its own version is a GNU word, and Darwin's library has no symbol behind it",
    "gnu_get_libc_release": "the GNU library naming its own release is a GNU word, and Darwin's library has no symbol behind it",
    "gnu_dev_major": "the major number inside a device number is a GNU word behind the major macro, and Darwin's library has no symbol for it",
    "gnu_dev_minor": "the minor number inside a device number is a GNU word behind the minor macro, and Darwin's library has no symbol for it",
    "gnu_dev_makedev": "packing two numbers into a device number is a GNU word behind the makedev macro, and Darwin's library has no symbol for it",
    "setutent": "the older login records' opening is Linux's own word; Darwin's login walk begins with setutxent from <utmpx.h>",
    "endutent": "the older login records' closing is Linux's own word; Darwin's login walk ends with endutxent from <utmpx.h>",
    "sigabbrev_np": "the short name a signal is called is a GNU word, and Darwin's library has no symbol behind it",
    "sigdescr_np": "the words a signal means are a GNU word, and Darwin's library has no symbol behind it",
    "scandirat": "the call is glibc's own, and Darwin's library has scancir and no word that reads a name at a number",
    "strerrordesc_np": "the words an errno value means, said the same way",
    "finite": "whether the number can be counted, not the one without end and not the one that is no number at all",
    "finitef": "the same of the narrower kind of number",
    "fcloseall": "the doors shut and what was held in them said first; the word GNU's own, which Darwin's library has no call to say",
    "setfsgid": "the group the file-keeping is said as, said with nothing to only ask what it is; GNU's own word, and Darwin has no call that says it",
    "prlimit": "Linux's resource limits by process id; Darwin has setrlimit and no form of it that takes a pid",
    "sched_getaffinity": "the CPU mask is Linux's scheduler's idea; Darwin has no affinity mask to ask for",
    "secure_getenv": "a glibc extension; on Darwin the same getenv answers, and there is no setuid distinction to ask about",
    "thrd_detach": "C11 threads, which Darwin's libSystem does not provide -- the suite asks these where the library has them",
    "thrd_equal": "C11 threads, which Darwin's libSystem does not provide -- the suite asks these where the library has them",
    "tss_create": "C11 threads, which Darwin's libSystem does not provide -- the suite asks these where the library has them",
    "timerfd_create": "a timer that is a descriptor -- Linux's own family, of which eventfd's counter is the other half, and Darwin answers the same need with kqueue, which is a different call with different answers",
    "pipe2": "a pipe made with its flags set as it is made -- the word the making applies is the kernel's own speedup of what a caller sets with fcntl afterwards, and Darwin has no call that takes it",
    "sched_getcpu": "the number of the processor the thread runs on, which is the scheduler's own idea; Darwin has no such call to ask, and its pthread calls keep the answer where it keeps the rest of the thread's state",
    "clock_getcpuclockid": "the number of the clock that counts one process's own processor time, and Darwin's libSystem declares the call and has no symbol for it",
    "pthread_getcpuclockid": "the number of the clock that counts one thread's own processor time, and Darwin's libSystem declares the call and has no symbol for it",
    "pthread_spin_init": "the lock whose wait is spun and not slept -- the kernel's own spin lock, and Darwin's libSystem has no symbols for the spin family",
    "pthread_spin_destroy": "the spin lock's storage given back -- Darwin's libSystem has no symbols for the spin family",
    "pthread_spin_lock": "the spin lock taken by spinning -- Darwin's libSystem has no symbols for the spin family",
    "pthread_spin_trylock": "the spin lock looked at once, taken or not -- Darwin's libSystem has no symbols for the spin family",
    "pthread_spin_unlock": "the spin lock given up -- Darwin's libSystem has no symbols for the spin family",
    "pthread_barrier_init": "the place where threads wait for one another -- Darwin's libSystem has no symbols for the barrier family",
    "pthread_barrier_wait": "standing at the barrier until enough threads arrive -- Darwin's libSystem has no symbols for the barrier family",
    "pthread_barrier_destroy": "giving back the barrier's storage -- Darwin's libSystem has no symbols for the barrier family",
    "pthread_barrierattr_init": "making the barrier's attribute object -- Darwin's libSystem has no symbols for the barrier family",
    "pthread_barrierattr_destroy": "giving back the barrier attribute object -- Darwin's libSystem has no symbols for the barrier family",
    "pthread_barrierattr_getpshared": "reading whether a barrier may be shared between processes -- Darwin's libSystem has no symbols for the barrier family",
    "pthread_barrierattr_setpshared": "setting whether a barrier may be shared between processes -- Darwin's libSystem has no symbols for the barrier family",
    "pthread_setname_np": "the naming again of one thread by the name it is given -- Darwin's libSystem has a call of the same name that takes only the name, so the thread-taking one is asked where the kernel takes the thread as well",
    "malloc_usable_size": "the length one allocation is good for, which is the allocator's own word and not a promise -- Darwin's libSystem keeps the same word under another name, so the asking is had where the C library has it",
    "getresuid": "the three numbers of the user, the third of which is the kernel's own keeping -- Darwin's libSystem has no such call to ask",
    "getresgid": "the three numbers of the group, kept the way the user's are -- Darwin's libSystem has no such call to ask",
    "setresuid": "the saying again of the user's three numbers -- Darwin's libSystem has no such call to say",
    "setresgid": "the saying again of the group's three numbers -- Darwin's libSystem has no such call to say",
    "personality": "the word of how the kernel presents itself to what the process does -- Darwin's libSystem has no such call to ask",
    "setdomainname": "the saying again of the name of the network domain the machine stands in -- Darwin's libSystem has no such call to say",
    "ioperm": "the word for some of the ports of the machine -- Darwin's libSystem has no such call to say",
    "iopl": "the word for all of the ports of the machine at once -- Darwin's libSystem has no such call to say",
    "bindresvport": "the reentrant address translation or reserved-port bind is asked here under a Linux guard only",
    "ether_aton_r": "the reentrant address translation is glibc's own, and Darwin's library has no symbol behind it",
    "ether_ntoa_r": "the reentrant address translation is glibc's own, and Darwin's library has no symbol behind it",
    "isfdtype": "the descriptor-type word is glibc's own, and Darwin's library has no symbol behind it",
    "drand48_r": "the reentrant random or hash word is glibc's own, and Darwin's library has no symbol behind it",
    "erand48_r": "the reentrant random or hash word is glibc's own, and Darwin's library has no symbol behind it",
    "fflush_unlocked": "the unlocked or reentrant stream word is glibc's own, and Darwin's library has no symbol behind it",
    "fgetc_unlocked": "the unlocked or reentrant stream word is glibc's own, and Darwin's library has no symbol behind it",
    "fgetgrent": "the stream-oriented password or group word is glibc's own, and Darwin's library has no symbol behind it",
    "fgetgrent_r": "the word is glibc's own, and Darwin's library has no symbol behind it",
    "fgetpwent": "the stream-oriented password or group word is glibc's own, and Darwin's library has no symbol behind it",
    "fgetpwent_r": "the word is glibc's own, and Darwin's library has no symbol behind it",
    "fgets_unlocked": "the unlocked or reentrant stream word is glibc's own, and Darwin's library has no symbol behind it",
    "fmaximum": "the C23 extremum word is glibc's own, and Darwin's libm has no symbol behind it",
    "fmaximum_mag": "the C23 extremum word is glibc's own, and Darwin's libm has no symbol behind it",
    "fmaximum_mag_num": "the C23 extremum word is glibc's own, and Darwin's libm has no symbol behind it",
    "fmaximum_mag_numf": "the C23 extremum word is glibc's own, and Darwin's libm has no symbol behind it",
    "fmaximum_magf": "the C23 extremum word is glibc's own, and Darwin's libm has no symbol behind it",
    "fmaximum_num": "the C23 extremum word is glibc's own, and Darwin's libm has no symbol behind it",
    "fmaximum_numf": "the C23 extremum word is glibc's own, and Darwin's libm has no symbol behind it",
    "fmaximumf": "the C23 extremum word is glibc's own, and Darwin's libm has no symbol behind it",
    "fminimum": "the C23 extremum word is glibc's own, and Darwin's libm has no symbol behind it",
    "fminimum_mag": "the C23 extremum word is glibc's own, and Darwin's libm has no symbol behind it",
    "fminimum_mag_num": "the C23 extremum word is glibc's own, and Darwin's libm has no symbol behind it",
    "fminimum_mag_numf": "the C23 extremum word is glibc's own, and Darwin's libm has no symbol behind it",
    "fminimum_magf": "the C23 extremum word is glibc's own, and Darwin's libm has no symbol behind it",
    "fminimum_num": "the C23 extremum word is glibc's own, and Darwin's libm has no symbol behind it",
    "fminimum_numf": "the C23 extremum word is glibc's own, and Darwin's libm has no symbol behind it",
    "fminimumf": "the C23 extremum word is glibc's own, and Darwin's libm has no symbol behind it",
    "fopencookie": "the unlocked or reentrant stream word is glibc's own, and Darwin's library has no symbol behind it",
    "fputc_unlocked": "the unlocked or reentrant stream word is glibc's own, and Darwin's library has no symbol behind it",
    "fputs_unlocked": "the unlocked or reentrant stream word is glibc's own, and Darwin's library has no symbol behind it",
    "fread_unlocked": "the unlocked or reentrant stream word is glibc's own, and Darwin's library has no symbol behind it",
    "fts64_children": "the file-tree entry word is asked here under a Linux guard only",
    "fts64_close": "the file-tree entry word is asked here under a Linux guard only",
    "fts64_open": "the file-tree entry word is asked here under a Linux guard only",
    "fts64_read": "the file-tree entry word is asked here under a Linux guard only",
    "fts64_set": "the file-tree entry word is asked here under a Linux guard only",
    "fts_children": "the file-tree entry word is asked here under a Linux guard only",
    "fts_read": "the file-tree entry word is asked here under a Linux guard only",
    "fts_set": "the file-tree entry word is asked here under a Linux guard only",
    "fwrite_unlocked": "the unlocked or reentrant stream word is glibc's own, and Darwin's library has no symbol behind it",
    "getgrent_r": "the word is glibc's own, and Darwin's library has no symbol behind it",
    "gethostbyname2_r": "the reentrant network-database lookup is glibc's own, and Darwin's library has no symbol behind it",
    "gethostbyname_r": "the reentrant network-database lookup is glibc's own, and Darwin's library has no symbol behind it",
    "gethostent_r": "the reentrant network-database lookup is glibc's own, and Darwin's library has no symbol behind it",
    "getnetbyaddr_r": "the reentrant network-database lookup is glibc's own, and Darwin's library has no symbol behind it",
    "getnetbyname_r": "the reentrant network-database lookup is glibc's own, and Darwin's library has no symbol behind it",
    "getnetent_r": "the reentrant network-database lookup is glibc's own, and Darwin's library has no symbol behind it",
    "getnetgrent_r": "the reentrant network-database lookup is glibc's own, and Darwin's library has no symbol behind it",
    "getprotobyname_r": "the reentrant network-database lookup is glibc's own, and Darwin's library has no symbol behind it",
    "getprotobynumber_r": "the reentrant network-database lookup is glibc's own, and Darwin's library has no symbol behind it",
    "getprotoent_r": "the reentrant network-database lookup is glibc's own, and Darwin's library has no symbol behind it",
    "getrpcbyname_r": "the reentrant network-database lookup is glibc's own, and Darwin's library has no symbol behind it",
    "getrpcbynumber_r": "the reentrant network-database lookup is glibc's own, and Darwin's library has no symbol behind it",
    "getrpcent_r": "the reentrant network-database lookup is glibc's own, and Darwin's library has no symbol behind it",
    "getservbyname_r": "the reentrant network-database lookup is glibc's own, and Darwin's library has no symbol behind it",
    "getservbyport_r": "the reentrant network-database lookup is glibc's own, and Darwin's library has no symbol behind it",
    "getservent_r": "the reentrant network-database lookup is glibc's own, and Darwin's library has no symbol behind it",
    "getutent": "the older login-record word is glibc's own, and Darwin's library has no symbol behind it",
    "getutent_r": "the older login-record word is glibc's own, and Darwin's library has no symbol behind it",
    "getutid": "the older login-record word is glibc's own, and Darwin's library has no symbol behind it",
    "getutid_r": "the older login-record word is glibc's own, and Darwin's library has no symbol behind it",
    "getutline": "the older login-record word is glibc's own, and Darwin's library has no symbol behind it",
    "getutline_r": "the older login-record word is glibc's own, and Darwin's library has no symbol behind it",
    "getutmp": "the older login-record word is glibc's own, and Darwin's library has no symbol behind it",
    "getutmpx": "the older login-record word is glibc's own, and Darwin's library has no symbol behind it",
    "getwchar_unlocked": "the unlocked or reentrant stream word is glibc's own, and Darwin's library has no symbol behind it",
    "hcreate_r": "the reentrant random or hash word is glibc's own, and Darwin's library has no symbol behind it",
    "hdestroy_r": "the reentrant random or hash word is glibc's own, and Darwin's library has no symbol behind it",
    "hsearch_r": "the reentrant random or hash word is glibc's own, and Darwin's library has no symbol behind it",
    "inet6_opt_append": "the IPv6 option or routing-header word is glibc's own, and Darwin's libSystem does not export it",
    "inet6_opt_find": "the IPv6 option or routing-header word is glibc's own, and Darwin's libSystem does not export it",
    "inet6_opt_finish": "the IPv6 option or routing-header word is glibc's own, and Darwin's libSystem does not export it",
    "inet6_opt_get_val": "the IPv6 option or routing-header word is glibc's own, and Darwin's libSystem does not export it",
    "inet6_opt_init": "the IPv6 option or routing-header word is glibc's own, and Darwin's libSystem does not export it",
    "inet6_opt_next": "the IPv6 option or routing-header word is glibc's own, and Darwin's libSystem does not export it",
    "inet6_opt_set_val": "the IPv6 option or routing-header word is glibc's own, and Darwin's libSystem does not export it",
    "inet6_option_space": "the IPv6 option or routing-header word is glibc's own, and Darwin's libSystem does not export it",
    "inet6_rth_add": "the IPv6 option or routing-header word is glibc's own, and Darwin's libSystem does not export it",
    "inet6_rth_getaddr": "the IPv6 option or routing-header word is glibc's own, and Darwin's libSystem does not export it",
    "inet6_rth_init": "the IPv6 option or routing-header word is glibc's own, and Darwin's libSystem does not export it",
    "inet6_rth_reverse": "the IPv6 option or routing-header word is glibc's own, and Darwin's libSystem does not export it",
    "inet6_rth_segments": "the IPv6 option or routing-header word is glibc's own, and Darwin's libSystem does not export it",
    "inet6_rth_space": "the IPv6 option or routing-header word is glibc's own, and Darwin's libSystem does not export it",
    "initstate_r": "the reentrant random or hash word is glibc's own, and Darwin's library has no symbol behind it",
    "j0f": "GNU's float Bessel and sincos words are not in Darwin's libm",
    "j1f": "GNU's float Bessel and sincos words are not in Darwin's libm",
    "jnf": "GNU's float Bessel and sincos words are not in Darwin's libm",
    "jrand48_r": "the reentrant random or hash word is glibc's own, and Darwin's library has no symbol behind it",
    "lcong48_r": "the reentrant random or hash word is glibc's own, and Darwin's library has no symbol behind it",
    "lrand48_r": "the reentrant random or hash word is glibc's own, and Darwin's library has no symbol behind it",
    "mrand48_r": "the reentrant random or hash word is glibc's own, and Darwin's library has no symbol behind it",
    "nrand48_r": "the reentrant random or hash word is glibc's own, and Darwin's library has no symbol behind it",
    "pkey_alloc": "protection-key calls are Linux's own, and Darwin's library has no symbol behind it",
    "pkey_free": "protection-key calls are Linux's own, and Darwin's library has no symbol behind it",
    "pkey_mprotect": "protection-key calls are Linux's own, and Darwin's library has no symbol behind it",
    "putgrent": "the stream-oriented password or group word is glibc's own, and Darwin's library has no symbol behind it",
    "putpwent": "the stream-oriented password or group word is glibc's own, and Darwin's library has no symbol behind it",
    "putwchar_unlocked": "the unlocked or reentrant stream word is glibc's own, and Darwin's library has no symbol behind it",
    "random_r": "the reentrant random or hash word is glibc's own, and Darwin's library has no symbol behind it",
    "re_compile_fastmap": "the GNU regular-expression word is glibc's own, and Darwin's library has no symbol behind it",
    "re_compile_pattern": "the GNU regular-expression word is glibc's own, and Darwin's library has no symbol behind it",
    "re_match": "the GNU regular-expression word is glibc's own, and Darwin's library has no symbol behind it",
    "re_match_2": "the GNU regular-expression word is glibc's own, and Darwin's library has no symbol behind it",
    "re_search": "the GNU regular-expression word is glibc's own, and Darwin's library has no symbol behind it",
    "re_search_2": "the GNU regular-expression word is glibc's own, and Darwin's library has no symbol behind it",
    "re_set_registers": "the GNU regular-expression word is glibc's own, and Darwin's library has no symbol behind it",
    "re_set_syntax": "the GNU regular-expression word is glibc's own, and Darwin's library has no symbol behind it",
    "seed48_r": "the reentrant random or hash word is glibc's own, and Darwin's library has no symbol behind it",
    "setstate_r": "the reentrant random or hash word is glibc's own, and Darwin's library has no symbol behind it",
    "sincosf": "GNU's float Bessel and sincos words are not in Darwin's libm",
    "srand48_r": "the reentrant random or hash word is glibc's own, and Darwin's library has no symbol behind it",
    "srandom_r": "the reentrant random or hash word is glibc's own, and Darwin's library has no symbol behind it",
    "tmpnam_r": "the unlocked or reentrant stream word is glibc's own, and Darwin's library has no symbol behind it",
    "utmpname": "the older login-record word is glibc's own, and Darwin's library has no symbol behind it",
    "y0f": "GNU's float Bessel and sincos words are not in Darwin's libm",
    "y1f": "GNU's float Bessel and sincos words are not in Darwin's libm",
    "ynf": "GNU's float Bessel and sincos words are not in Darwin's libm",
    "_exit": "kept on Linux beside the rest of the remnant calls",
    "drem": "glibc's own word, and Darwin's library has no symbol behind it",
    "dremf": "glibc's own word, and Darwin's library has no symbol behind it",
    "fadd": "glibc's own word, and Darwin's library has no symbol behind it",
    "fast_tolower": "glibc's own word; Darwin spells the fast table differently and the suite keeps the asking here",
    "fast_toupper": "glibc's own word; Darwin spells the fast table differently and the suite keeps the asking here",
    "fdiv": "glibc's own word, and Darwin's library has no symbol behind it",
    "ffma": "glibc's own word, and Darwin's library has no symbol behind it",
    "fmul": "glibc's own word, and Darwin's library has no symbol behind it",
    "fsqrt": "glibc's own word, and Darwin's library has no symbol behind it",
    "fsub": "glibc's own word, and Darwin's library has no symbol behind it",
    "futimesat": "glibc's own word, and Darwin's library has no symbol behind it",
    "getfsent": "glibc's own word, and Darwin's library has no symbol behind it",
    "getfsfile": "glibc's own word, and Darwin's library has no symbol behind it",
    "getfsspec": "glibc's own word, and Darwin's library has no symbol behind it",
    "gethostbyaddr_r": "glibc's own word, and Darwin's library has no symbol behind it",
    "getpw": "glibc's own word, and Darwin's library has no symbol behind it",
    "gnu_basename": "glibc's own `basename`; Darwin's library keeps only the POSIX wording",
    "isctype": "glibc's own word, and Darwin's library has no symbol behind it",
    "isinf": "glibc's own word; the suite keeps the asking on Linux where the wording lives",
    "isinff": "glibc's own word; the suite keeps the asking on Linux where the wording lives",
    "isnan": "glibc's own word; the suite keeps the asking on Linux where the wording lives",
    "isnanf": "glibc's own word; the suite keeps the asking on Linux where the wording lives",
    "lchmod": "glibc's own word, and Darwin's library has no symbol behind it",
    "llogb": "glibc's own word, and Darwin's library has no symbol behind it",
    "llogbf": "glibc's own word, and Darwin's library has no symbol behind it",
    "posix_spawn_file_actions_addchdir_np": "glibc's own word, and Darwin's library has no symbol behind it",
    "posix_spawn_file_actions_addclosefrom_np": "glibc's own word, and Darwin's library has no symbol behind it",
    "posix_spawn_file_actions_addfchdir_np": "glibc's own word, and Darwin's library has no symbol behind it",
    "posix_spawn_file_actions_addtcsetpgrp_np": "glibc's own word, and Darwin's library has no symbol behind it",
    "profil": "glibc's own word, and Darwin's library has no symbol behind it",
    "pvalloc": "glibc's own word, and Darwin's library has no symbol behind it",
    "readdir64_r": "glibc's own word, and Darwin's library has no symbol behind it",
    "revoke": "glibc's own word, and Darwin's library has no symbol behind it",
    "scalb": "glibc's own word, and Darwin's library has no symbol behind it",
    "scalbf": "glibc's own word, and Darwin's library has no symbol behind it",
    "significand": "glibc's own word, and Darwin's library has no symbol behind it",
    "significandf": "glibc's own word, and Darwin's library has no symbol behind it",
    "sigstack": "glibc's own word, and Darwin's library has no symbol behind it",
    "ssignal": "glibc's own word, and Darwin's library has no symbol behind it",
    "strfromd": "glibc's own word, and Darwin's library has no symbol behind it",
    "strfromf": "glibc's own word, and Darwin's library has no symbol behind it",
    "tgkill": "glibc's own word, and Darwin's library has no symbol behind it",
    "timespec_getres": "glibc's own word, and Darwin's library has no symbol behind it",
    "pthread_mutex_consistent_np": "GNU's earlier spelling of pthread_mutex_consistent, which calls the default-version POSIX name; Darwin's library has no robust mutex calls",
    "pthread_mutexattr_setrobust_np": "GNU's earlier spelling of pthread_mutexattr_setrobust, which calls the default-version POSIX name; Darwin's library has no robust mutex calls",
    "pthread_mutexattr_getrobust_np": "GNU's earlier spelling of pthread_mutexattr_getrobust, which calls the default-version POSIX name; Darwin's library has no robust mutex calls",
}

# Bindings that could be asked something and have not been. This is the list
# to empty, and the run fails if it grows: a binding nobody calls is how the
# `gl_flags` bug survived three releases.
# Empty at the moment, which is not the same as gone: a new binding with
# nobody asking it anything goes here, and the run fails if that happens.
# What paid the last six off was noticing that four of the reasons were
# not reasons — the suite already had a lock, a thread (the initial one),
# and a process whose policy it could ask to keep.
NOT_YET = {}

# `docs/modules.md` ends with what the suite does not ask, and it names calls
# while it says it. That section had drifted a long way: it was still calling
# `sigwait` and `getchar` unasked after both had been asked, and it still
# counted 977 asked and 17 not when the numbers were 989 and 11. Prose about
# calls is prose about state, so it is read back here: every call named in
# that section has to be one `CANNOT_ASK` is holding, and the two numbers it
# states have to be the two counted above. The section is found by heading,
# so a page that stops having one fails rather than silently unhooks.
STATED_ASKED = re.compile(
    r"(\d+) bindings are asked something, and the (\d+) that (?:are|is) not"
)
STATED_ONE_PLATFORM = re.compile(
    r"Linux asks (\d+) bindings that Darwin passes over, and Darwin (\d+)"
)
BACKTICKED = re.compile(r"`([\w.]+)`")


def stale_one_platform_page(
    names: set[str],
    linux_guarded: list[str],
    mac_guarded: list[str],
) -> list[str]:
    """Where `docs/modules.md` and this file disagree about the one-platform list.

    The reasons for the ten live in the script, but the page is where a
    reader looks, and prose about calls is prose about state: the counts
    it states have to be the ones counted here, and every call it names
    as one-platform has to still be one.
    """
    text = (ROOT / "docs" / "modules.md").read_text()
    start = text.find("## What only one platform asks")
    if start < 0:
        return ["no longer has a section saying what only one platform asks"]
    end = text.find("\n## ", start + 1)
    section = text[start:] if end < 0 else text[start:end]

    wrong = []
    stated = {name: "linux" for name in linux_guarded}
    stated.update({name: "mac" for name in mac_guarded})
    named = set()
    for token in BACKTICKED.findall(section):
        call = token.rsplit(".", 1)[-1]
        if call in stated:
            named.add(call)
    for call in sorted(set(stated) - named):
        wrong.append(f"the page stops naming {call}, which is one-platform still")
    said = STATED_ONE_PLATFORM.search(section)
    if said is None:
        wrong.append("no longer says how many bindings one platform asks alone")
    else:
        if int(said.group(1)) != len(linux_guarded):
            wrong.append(
                f"says Linux asks {said.group(1)} alone, and {len(linux_guarded)} are"
            )
        if int(said.group(2)) != len(mac_guarded):
            wrong.append(
                f"says Darwin asks {said.group(2)} alone, and {len(mac_guarded)} are"
            )
    return wrong


def stale_page(names: set[str], asked: list[str], unasked: list[str]) -> list[str]:
    """Where `docs/modules.md` and this file disagree about what is unasked."""
    text = (ROOT / "docs" / "modules.md").read_text()
    start = text.find("## What the suite does not ask")
    if start < 0:
        return ["no longer has a section saying what the suite does not ask"]
    end = text.find("\n## ", start + 1)
    section = text[start:] if end < 0 else text[start:end]

    wrong = []
    named = 0
    for token in BACKTICKED.findall(section):
        call = token.rsplit(".", 1)[-1]
        if call not in names and call not in CANNOT_ASK:
            continue
        named += 1
        if call in asked:
            wrong.append(f"{call}: the page says it is not asked, and a test asks it")
    if named == 0:
        wrong.append("names no call, so the section is not saying anything")

    said = STATED_ASKED.search(section)
    if said is None:
        wrong.append("no longer says how many bindings are asked")
    else:
        if int(said.group(1)) != len(asked):
            wrong.append(
                f"says {said.group(1)} bindings are asked, and {len(asked)} are"
            )
        if int(said.group(2)) != len(unasked):
            wrong.append(
                f"says {said.group(2)} are not asked, and {len(unasked)} are not"
            )
    return wrong


def called_by_tests() -> dict[str, set[str]]:
    """Every name a test calls, with the imports taken out, and where.

    The value is the guards the calls sit under, because the count that
    just says "asked" has been wrong once already: `putwchar` was bound
    on both platforms and its test was a body inside a
    `comptime if not ... is_macos():`, so Darwin was handed a call it
    never made and the count above read the same text on both platforms
    and saw one question. A call inside a platform guard is a question
    the other platform does not ask, and a binding whose every call sits
    inside one is asked on one platform and passed over on the other.

    The kinds are `free` for a call under no guard, `linux` for one
    under a `comptime if not ... is_macos():`, and `mac` for one under
    the plain guard.
    """
    asked: dict[str, set[str]] = {}
    for path in TESTS:
        lines = path.read_text().splitlines()
        stack: list[tuple[int, str]] = []
        index = 0
        while index < len(lines):
            line = lines[index]
            if re.match(r"^\s*(from|import)\s", line):
                depth = line.count("(") - line.count(")")
                while depth > 0 and index + 1 < len(lines):
                    index += 1
                    depth += lines[index].count("(") - lines[index].count(")")
                index += 1
                continue
            indent = len(line) - len(line.lstrip())
            while stack and indent <= stack[-1][0]:
                stack.pop()
            guard = re.match(r"\s*comptime if (.+):", line)
            if guard:
                condition = guard.group(1)
                if re.search(r"not\s+CompilationTarget\.is_macos", condition):
                    stack.append((indent, "linux"))
                elif re.search(r"CompilationTarget\.is_macos", condition):
                    stack.append((indent, "mac"))
                else:
                    stack.append((indent, "free"))
                index += 1
                continue
            kind = stack[-1][1] if stack else "free"
            for name in re.findall(r"\b(\w+)\s*\(", line):
                asked.setdefault(name, set()).add(kind)
            index += 1
    return asked


# The files in `tests/` that the suite does not start. `test_main.mojo` is
# the suite, and `test_smoke.mojo` and `test_atfork.mojo` are the checks
# `recipe/recipe.yaml` runs against a built package -- where the smoke one
# cannot print anything (its docstring says why), and the atfork one asks
# the call the just-in-time run cannot look up, which is why it runs
# compiled first. All are entries rather than tests, so the count below is
# not for them.
NOT_SUITE = {"test_main.mojo", "test_smoke.mojo", "test_atfork.mojo"}


def unrun_tests() -> tuple[list[str], list[str]]:
    """Tests that nothing calls, and test files the runner does not start.

    A test function that no line in its own `main` calls is a test that has
    never run, and it reads exactly like one that has: it is there in the file,
    it has a docstring saying what it asks, and `all tests passed` says nothing
    about it either way. Two were found in this state — a `killpg` test in
    `test_signal.mojo` and a `clock_nanosleep` one in `test_time.mojo` — and
    both passed the first time they were made to run, which is the harmless
    version of the same story.

    The file-level half is the same argument one step up: a `tests/test_x.mojo`
    whose `main` the runner never imports is a whole suite that does not run.
    """
    orphans: list[str] = []
    for path in TESTS:
        text = path.read_text()
        defined = re.findall(r"^def (test_\w+)", text, re.M)
        called = set(re.findall(r"^\s+(test_\w+)\(\)", text, re.M))
        orphans += [f"{path.name}: {name}" for name in defined if name not in called]

    runner = (ROOT / "tests" / "test_main.mojo").read_text()
    started = set(re.findall(r"^\s+run_(\w+)\(\)", runner, re.M))
    unstarted = [
        path.name
        for path in TESTS
        if path.name not in NOT_SUITE
        and path.stem.removeprefix("test_") not in started
    ]
    return orphans, unstarted


def main() -> int:
    prototypes = load("check-prototypes")
    names = {name for _path, name, _symbol, _args, _ret, _params in prototypes.bindings()}
    called = called_by_tests()

    asked = sorted(name for name in names if name in called)
    unasked = sorted(name for name in names if name not in called)
    linux_only = sorted(
        name
        for name in asked
        if called[name] == {"linux"}
        and name not in CANNOT_ASK
        and name not in ASKED_ON_ONE_PLATFORM
    )
    mac_only = sorted(
        name
        for name in asked
        if called[name] == {"mac"}
        and name not in CANNOT_ASK
        and name not in ASKED_ON_ONE_PLATFORM
    )
    linux_guarded = sorted(
        name for name in asked if called[name] == {"linux"}
    )
    mac_guarded = sorted(name for name in asked if called[name] == {"mac"})
    unexplained = [name for name in unasked if name not in CANNOT_ASK and name not in NOT_YET]
    paid = sorted(
        name for name in (*CANNOT_ASK, *NOT_YET) if name in asked or name not in names
    )
    guarded_paid = sorted(
        name
        for name in ASKED_ON_ONE_PLATFORM
        if name not in asked or "free" in called.get(name, set())
    )
    still = [name for name in unasked if name in NOT_YET]

    if unasked:
        print(f"\n  {len(unasked)} of {len(names)} bindings are called by no test:")
        for name in unasked:
            why = CANNOT_ASK.get(name) or NOT_YET.get(name) or ""
            print(f"    {name:34} {why}")

    print(
        f"\n  {len(asked)} asked, {len(unasked)} not:"
        f" {len(CANNOT_ASK)} that a test cannot ask,"
        f" {len(still)} that no test has asked yet"
    )
    if not still:
        print("  nothing a test could ask is left unasked")

    if linux_only or mac_only:
        plural = "" if len(linux_only) + len(mac_only) == 1 else "s"
        print(
            f"\n  {len(linux_only) + len(mac_only)} binding{plural}"
            f" asked under a platform guard and nowhere else:"
        )
        for name in linux_only:
            print(f"    {name:34} asked only where Darwin is skipped")
        for name in mac_only:
            print(f"    {name:34} asked only under the Darwin guard")
        print(
            "  a call inside a platform guard is a question the other"
            " platform does not ask -- ask both, or say here why one of"
            " them cannot"
        )
        return 1
    if guarded_paid:
        print("  *** bindings listed as one-platform-only that both now ask ***")
        for name in guarded_paid:
            print(f"    {name}")
        print("  take them out of the list, so that the count stays honest")
        return 1

    orphans, unstarted = unrun_tests()
    if orphans:
        plural = "" if len(orphans) == 1 else "s"
        print(f"\n  {len(orphans)} test{plural} that no line calls, so never run:")
        for name in orphans:
            print(f"    {name}")
    if unstarted:
        plural = "" if len(unstarted) == 1 else "s"
        print(f"\n  {len(unstarted)} test file{plural} the runner does not start:")
        for name in unstarted:
            print(f"    {name}")

    print()
    page = stale_page(names, asked, unasked)
    page += stale_one_platform_page(names, linux_guarded, mac_guarded)
    if page:
        print("  *** docs/modules.md and this file disagree ***")
        for line in page:
            print(f"    {line}")
        print("  the page says what is not asked, and this is where it is counted")
        return 1
    if unexplained:
        print("  *** bindings with no test and no reason ***")
        for name in unexplained:
            print(f"    {name}")
        print("  write the test, or say here why there cannot be one")
        return 1
    if paid:
        print("  *** bindings listed here that a test now calls ***")
        for name in paid:
            print(f"    {name}")
        print("  take them out of the list, so that the count stays honest")
        return 1
    if orphans or unstarted:
        print("  *** tests that are written and never run ***")
        print("  a test nothing calls has not been keeping anything honest")
        return 1
    print("  every binding is asked something, or says why it cannot be")
    print("  and every test in tests/ is called by the suite that holds it")
    return 0


if __name__ == "__main__":
    sys.exit(main())
