"""Tests for the `libc.dlfcn` bindings, none of which had been called."""
from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal, assert_true

from libc.constant import c_int, c_long, c_ptr, c_void
from libc.dlfcn import (
    RTLD_DI_LMID,
    RTLD_LAZY,
    RTLD_NOW,
    dl_info,
    dladdr,
    dladdr1,
    dlclose,
    dlerror,
    dlinfo,
    dlmopen,
    dlopen,
    dlsym,
    dlvsym,
)
from libc.stdlib import exit
from libc.sys.wait import waitpid
from libc.unistd import fork
from libc.utils import char_ptr_to_string, is_null, null_ptr, string_to_char_ptr


def _the_c_library() -> c_ptr[UInt8]:
    """The name of the C library on this platform, opened.

    Darwin and glibc spell it differently and there is no name that is
    right on both.
    """
    comptime LIBRARY = "libc.dylib" if CompilationTarget.is_macos() else "libc.so.6"
    return dlopen(string_to_char_ptr(LIBRARY), RTLD_NOW)


def test_loading_the_c_library() raises:
    """`dlopen` takes the name and then the flags, `dlsym` the handle and
    then the symbol, and each hands back a pointer that is nothing at all
    when it fails. `dlerror` is the one that says which of those it was.

    What is found cannot be called from here — Mojo has no way to make a
    call through a pointer it was handed — so what is asked of `dlsym` is
    only whether it found the thing, and what is asked of `dlerror` is
    whether it has anything to say about the ones it did not.
    """
    var handle = _the_c_library()
    assert_true(Int(UInt(handle)) != 0, "dlopen opens the C library")
    # Whatever was left over from before is not what is being asked
    # about, so it is read once and put aside.
    _ = dlerror()

    var found = dlsym(handle, string_to_char_ptr("strlen"))
    assert_true(Int(UInt(found)) != 0, "dlsym finds a symbol that is there")
    assert_true(
        Int(UInt(dlerror())) == 0, "and there is nothing to be said about it"
    )

    var missing = dlsym(handle, string_to_char_ptr("no_such_symbol_anywhere"))
    assert_true(Int(UInt(missing)) == 0, "and nothing for one that is not")
    assert_true(Int(UInt(dlerror())) != 0, "which is what dlerror is for")

    assert_equal(dlclose(handle), 0, "and dlclose takes the handle back")


def test_an_address_is_named_back() raises:
    """`dladdr` is `dlsym` the other way round, and the two of them
    together make a claim that can be checked without knowing anything
    about either: a name goes in one end and comes out the other.

    `getpid` is what is looked up rather than a string function, because
    the string ones are ifuncs: the address `dlsym` answers with is the
    implementation the machine chose, which is a different symbol from the
    one that was asked for and would be named differently.

    What is asserted about the answer is what the pair makes true: the
    name that comes back is the name that went in, the address of that
    symbol is the address that was handed over — exactly, since a symbol
    start is the nearest symbol to itself — and the object it is in has a
    load address that is not after it.

    The name is allowed to come back underscored as well. libc exports
    the same address under both spellings and the loader reports whichever
    its linker settled on, which is `getpid` on one build and `__getpid`
    on the next; the address is what makes them the same symbol.

    The address of a heap block is in no object, which is the other half
    of the call: zero, and no error.
    """
    var handle = _the_c_library()
    assert_true(Int(UInt(handle)) != 0, "the C library is open")

    var address = dlsym(handle, string_to_char_ptr("getpid"))
    assert_true(Int(UInt(address)) != 0, "the symbol has an address")

    var info = unsafe_alloc[dl_info](1)
    assert_true(
        dladdr(address.unsafe_bitcast[c_void](), info) != 0,
        "and that address is in a loaded object",
    )
    var named = char_ptr_to_string(info[].dli_sname)
    # The same address is exported twice, under the name and under the
    # underscored one libc uses internally, and which of the two the
    # loader reports is the linker's business: this answers `getpid` on
    # one glibc and `__getpid` on another, and on macOS as well as here.
    # Either of them is the symbol that went in.
    assert_true(
        named == String("getpid") or named == String("__getpid"),
        (
            "the name that comes back is the symbol that went in, or libc's"
            " underscored spelling of the same address"
        ),
    )
    assert_equal(
        Int(UInt(info[].dli_saddr)),
        Int(UInt(address)),
        "the symbol's address being the address that was asked about",
    )
    assert_true(
        char_ptr_to_string(info[].dli_fname).byte_length() > 0,
        "the object it is in has a name",
    )
    assert_true(
        Int(UInt(info[].dli_fbase)) <= Int(UInt(info[].dli_saddr)),
        "and is loaded at or before the symbol it holds",
    )
    info.unsafe_free()

    var outside = unsafe_alloc[UInt64](1)
    var blank = unsafe_alloc[dl_info](1)
    assert_equal(
        dladdr(outside.unsafe_bitcast[c_void](), blank),
        0,
        "an address in no object is in no object",
    )
    blank.unsafe_free()
    outside.unsafe_free()

    assert_equal(dlclose(handle), 0, "and the handle goes back")


def test_a_namespace_that_does_not_exist() raises:
    """`dlmopen` takes a namespace, a name and the flags, and answers
    with nothing when the namespace does not exist. The asking is made
    in a child and the parent waits for it: a call that loads a name
    into a namespace leaves the loader of the process that made it in
    a state the calls that follow do not expect.
    """
    comptime if not CompilationTarget.is_macos():
        var pid = fork()
        if pid == 0:
            assert_true(
                is_null(
                    dlmopen(
                        c_long(999), string_to_char_ptr("libc.so.6"), RTLD_LAZY
                    )
                ),
                "a namespace that does not exist is answered with nothing",
            )
            _ = exit(0)
        var status = unsafe_alloc[c_int](1)
        assert_true(
            waitpid(pid, status, 0) == pid,
            "the child that asked is waited for",
        )
        assert_equal(
            Int(status.unsafe_offset(0)[]),
            0,
            "and it found nothing at that namespace",
        )
        status.unsafe_free()


def test_an_address_is_named_back_with_extra() raises:
    """`dladdr1` finds the name and the object of an address, as
    `dladdr` does, and has room for more when the flags ask for
    it. With no flags the extra room is left alone. The address
    is one `dlsym` handed back, so the name that comes out is
    the name that went in.
    """
    comptime if not CompilationTarget.is_macos():
        var handle = _the_c_library()
        assert_true(Int(UInt(handle)) != 0, "the C library is open")
        var address = dlsym(handle, string_to_char_ptr("getpid"))
        assert_true(Int(UInt(address)) != 0, "the symbol has an address")
        var info = unsafe_alloc[dl_info](1)
        var extra = unsafe_alloc[c_ptr[c_void]](1)
        extra[] = null_ptr[c_void]()
        assert_true(
            dladdr1(address.unsafe_bitcast[c_void](), info, extra, 0) != 0,
            "and that address is in a loaded object",
        )
        var named = char_ptr_to_string(info[].dli_sname)
        assert_true(
            named == String("getpid") or named == String("__getpid"),
            "the name that comes back is the symbol that went in",
        )
        assert_equal(
            Int(UInt(info[].dli_saddr)),
            Int(UInt(address)),
            "the symbol's address being the one asked about",
        )
        assert_true(
            is_null(extra[]),
            "and no flags leave the extra room alone",
        )
        info.unsafe_free()
        extra.unsafe_free()
        assert_equal(dlclose(handle), 0, "and the handle goes back")


def test_namespace_of_a_loaded_object() raises:
    """`dlinfo` asks something about an object that was opened.
    `RTLD_DI_LMID` asks which namespace it is in; an object the
    program opened stands in the base namespace, which is zero.
    """
    comptime if not CompilationTarget.is_macos():
        var handle = _the_c_library()
        assert_true(Int(UInt(handle)) != 0, "the C library is open")
        var lmid = unsafe_alloc[c_long](1)
        lmid[] = -1
        assert_equal(
            dlinfo(
                handle.unsafe_bitcast[c_void](),
                RTLD_DI_LMID,
                lmid.unsafe_bitcast[c_void](),
            ),
            0,
            "the namespace of the object is answered",
        )
        assert_equal(
            Int(lmid[]),
            0,
            "and the object stands in the namespace the program runs in",
        )
        lmid.unsafe_free()
        assert_equal(dlclose(handle), 0, "and the handle goes back")


def test_a_versioned_symbol_is_named() raises:
    """`dlvsym` asks for a symbol at a particular version."""
    comptime if not CompilationTarget.is_macos():
        var handle = _the_c_library()
        assert_true(Int(UInt(handle)) != 0, "the C library is open")
        var name = string_to_char_ptr("malloc")
        var version = string_to_char_ptr(
            "GLIBC_2.2.5" if CompilationTarget.is_x86() else "GLIBC_2.17"
        )
        var by_version = dlvsym(handle, name, version)
        var by_name = dlsym(handle, name)
        assert_true(
            Int(UInt(by_version)) != 0,
            "the versioned name is found",
        )
        assert_equal(
            Int(UInt(by_version)),
            Int(UInt(by_name)),
            "and it is the address `dlsym` answers with",
        )
        var unknown = string_to_char_ptr("GLIBC_9.9.9")
        assert_true(
            is_null(dlvsym(handle, name, unknown)),
            "a version the library does not carry answers nothing",
        )
        assert_equal(dlclose(handle), 0, "and the handle goes back")


def main() raises:
    test_namespace_of_a_loaded_object()
    test_an_address_is_named_back_with_extra()
    test_a_namespace_that_does_not_exist()
    test_loading_the_c_library()
    test_an_address_is_named_back()
    test_a_versioned_symbol_is_named()
    print("test_dlfcn: ok")
