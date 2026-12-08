from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal, assert_true

from libc.fcntl import (
    POSIX_FADV_NORMAL,
    POSIX_FADV_SEQUENTIAL,
    POSIX_FADV_WILLNEED,
    creat,
    posix_fadvise,
    posix_fallocate,
)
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


def test_what_a_file_will_be_read_as() raises:
    """`posix_fadvise` -- the
    word that tells the system
    how a file will be read:
    one piece after another,
    all of it soon, or in the
    ordinary way. It is a
    saying, not a command: the
    file reads the same whatever
    is said, and the answer is
    zero when the saying was
    taken. Darwin has no symbol
    behind the word.
    """
    # glibc says how a file will be read; Darwin has no word for it
    comptime if not CompilationTarget.is_macos():
        var laid = unsafe_alloc[UInt8](21)
        # the name "/tmp/libc_pf_advise", laid in bytes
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
            0x61,
            0x64,
            0x76,
            0x69,
            0x73,
            0x65,
        ]
        for i in range(len(bytes)):
            laid.unsafe_offset(i)[] = UInt8(bytes[i])
        var fd = creat(laid, 0o600)
        assert_true(fd >= 0, "the file is made")
        assert_equal(
            posix_fadvise(fd, 0, 0, POSIX_FADV_NORMAL),
            0,
            "the ordinary saying is taken",
        )
        assert_equal(
            posix_fadvise(fd, 0, 0, POSIX_FADV_SEQUENTIAL),
            0,
            "and so is one piece after another",
        )
        assert_equal(
            posix_fadvise(fd, 0, 0, POSIX_FADV_WILLNEED),
            0,
            "and so is all of it soon",
        )
        assert_equal(close(fd), 0, "and the descriptor is taken away")
        assert_equal(unlink(laid), 0, "and the name is taken away")
        laid.unsafe_free()


def main() raises:
    test_what_a_file_will_be_read_as()
    test_the_room_of_a_file_kept()
