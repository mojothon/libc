from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal, assert_true

from libc.fcntl import creat64
from libc.unistd import close, eaccess, unlink


def test_the_wide_word_lays_it_down() raises:
    """`creat64` -- the asking `creat` says, said
    in the wide word: the file the asking names
    is laid down for writing, and the wide word
    is what the offset is counted in. What this
    asking lays down it may read, and what is
    taken away answers nothing, and `errno` says
    why. The word is the saying's own keeping --
    Darwin's library has no call that says it,
    and `creat` is what to say.
    """
    comptime if not CompilationTarget.is_macos():
        var path = unsafe_alloc[UInt8](16)
        # the name "/tmp/libc_c64", laid in bytes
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
            0x63,
            0x36,
            0x34,
        ]
        for i in range(len(bytes)):
            path.unsafe_offset(i)[] = UInt8(bytes[i])
        var fd = creat64(path, 0o600)
        assert_true(fd >= 0, "the file is laid down in the wide word")
        assert_true(fd >= 3, "and the descriptor is one the asking holds")
        assert_equal(
            eaccess(path, 4),  # R_OK
            0,
            "what the asking laid down, it may read",
        )
        assert_equal(unlink(path), 0, "and the name is taken away")
        assert_equal(close(fd), 0, "and the descriptor is given back")
        path.unsafe_free()


def main() raises:
    test_the_wide_word_lays_it_down()
