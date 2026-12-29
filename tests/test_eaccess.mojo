from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal, assert_true

from libc.errno import get_errno, set_errno
from libc.fcntl import creat
from libc.unistd import close, eaccess, unlink


def test_what_the_asking_may_do() raises:
    """`eaccess` -- what the asking may do, asked
    again of what it may do rather than what the
    one behind it may: the permission bits are
    read the same way, but against what the
    asking runs as. A name the asking laid down
    itself is one it may read; a name that says
    nothing answers nothing, and `errno` says
    why. The word is the saying's keeping:
    Darwin's library has no call that says it.
    """
    comptime if not CompilationTarget.is_macos():
        var laid = unsafe_alloc[UInt8](24)
        # the name "/tmp/libc_eaccess_file", laid in bytes
        var bytes = [
            0x2F,
            0x74,
            0x6D,
            0x70,
            0x2F,
            0x6C,
            0x69,
            0x62,
            0x63,
            0x5F,
            0x65,
            0x61,
            0x63,
            0x63,
            0x65,
            0x73,
            0x73,
            0x5F,
            0x66,
            0x69,
            0x6C,
            0x65,
        ]
        for i in range(len(bytes)):
            laid.unsafe_offset(i)[] = UInt8(bytes[i])
        # lay the name down, then ask
        var fd = creat(laid, 0o600)
        assert_true(fd >= 0, "the name is laid down")
        assert_equal(
            eaccess(laid, 4),  # R_OK
            0,
            "what the asking laid down, it may read",
        )
        assert_equal(
            eaccess(laid, 2),  # W_OK
            0,
            "and it may write what it laid down",
        )
        assert_equal(unlink(laid), 0, "and the name is taken away")
        assert_equal(close(fd), 0, "and the descriptor is given back")
        var nothing = unsafe_alloc[UInt8](21)
        # the name "/tmp/no_such_asking_path", laid in bytes
        var gone = [
            0x2F,
            0x74,
            0x6D,
            0x70,
            0x2F,
            0x6E,
            0x6F,
            0x5F,
            0x73,
            0x75,
            0x63,
            0x68,
            0x5F,
            0x61,
            0x73,
            0x6B,
            0x69,
            0x6E,
            0x67,
            0x5F,
        ]
        for i in range(len(gone)):
            nothing.unsafe_offset(i)[] = UInt8(gone[i])
        set_errno(0)
        assert_equal(
            eaccess(nothing, 4),  # R_OK
            -1,
            "a name that says nothing answers nothing",
        )
        var why = get_errno()
        assert_true(why > 0, "and errno says why")
        set_errno(0)
        assert_equal(
            eaccess(nothing, 1),  # X_OK
            -1,
            "no mode is a way to say yes of nothing",
        )
        var why2 = get_errno()
        assert_true(why2 > 0, "and errno says so here too")
        laid.unsafe_free()
        nothing.unsafe_free()


def main() raises:
    test_what_the_asking_may_do()
