from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal, assert_true

from libc.fcntl import creat, posix_fallocate
from libc.sys.stat import Stat, stat
from libc.unistd import close, unlink


def test_the_room_of_a_file_kept() raises:
    """`posix_fallocate` -- the room of a file
    kept: the bytes between the offset and the
    length are made the file's own, and a
    reading that goes past what was written is
    answered with nothing, which is what a kept
    room reads as. Unlike most of the sayings,
    this one does not say why by `errno` -- the
    number it returns is the saying itself.
    """
    comptime if not CompilationTarget.is_macos():
        var laid = unsafe_alloc[UInt8](21)
        # the name "/tmp/libc_pf_keep", laid in bytes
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
            0x70,
            0x66,
            0x5F,
            0x6B,
            0x65,
            0x65,
            0x70,
        ]
        for i in range(len(bytes)):
            laid.unsafe_offset(i)[] = UInt8(bytes[i])
        var fd = creat(laid, 0o600)
        assert_true(fd >= 0, "the name is laid down")
        assert_equal(
            posix_fallocate(fd, 0, 4096),
            0,
            "the room is kept",
        )
        var st = unsafe_alloc[Stat](1)
        assert_equal(stat(laid, st), 0, "and the file can be asked about")
        assert_true(
            Int(st.unsafe_offset(0)[].size()) == 4096,
            "the kept room is what the file reads as",
        )
        assert_equal(
            posix_fallocate(fd, 100, 1000),
            0,
            "a room kept again is kept again",
        )
        assert_equal(close(fd), 0, "and the descriptor is taken away")
        assert_equal(unlink(laid), 0, "and the name is taken away")
        laid.unsafe_free()
        var nothing = unsafe_alloc[UInt8](1)
        var said = posix_fallocate(-1, 0, 4096)
        assert_true(
            said != 0,
            "a descriptor that names nothing is refused, said in the return",
        )
        nothing.unsafe_free()


def main() raises:
    test_the_room_of_a_file_kept()
