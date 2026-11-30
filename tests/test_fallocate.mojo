from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal, assert_true

from libc.fcntl import (
    creat,
    fallocate,
)
from libc.sys.stat import Stat, stat
from libc.unistd import close, unlink


def test_the_room_kept_with_a_word_of_how() raises:
    """`fallocate` -- the word
    `posix_fallocate` says, said again with a
    word of how: what is between the offset and
    the length is made the file's own, and the
    mode says whether the file reads as the room
    it keeps. Zero says the file grows to hold
    it; one says the room is kept without the
    file reading as a byte longer. The word is
    the kernel's own, and Darwin's library has
    no call that says it.
    """
    comptime if not CompilationTarget.is_macos():
        var laid = unsafe_alloc[UInt8](21)
        # the name "/tmp/libc_fa_room", laid in bytes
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
            0x66,
            0x61,
            0x5F,
            0x72,
            0x6F,
            0x6F,
            0x6D,
        ]
        for i in range(len(bytes)):
            laid.unsafe_offset(i)[] = UInt8(bytes[i])
        var fd = creat(laid, 0o600)
        assert_true(fd >= 0, "the name is laid down")
        assert_equal(
            fallocate(fd, 0, 0, 4096),
            0,
            "the room is kept, and the file reads as it",
        )
        var st = unsafe_alloc[Stat](1)
        assert_equal(stat(laid, st), 0, "and the file can be asked about")
        assert_equal(
            Int(st.unsafe_offset(0)[].size()),
            4096,
            "the file reads as the room it keeps",
        )
        assert_equal(
            fallocate(fd, 1, 8192, 4096),  # FALLOC_FL_KEEP_SIZE
            0,
            "the room is kept without the file growing",
        )
        var st2 = unsafe_alloc[Stat](1)
        assert_equal(stat(laid, st2), 0, "and the file can be asked again")
        assert_equal(
            Int(st2.unsafe_offset(0)[].size()),
            4096,
            "the file reads no longer than the first room",
        )
        assert_equal(close(fd), 0, "and the descriptor is taken away")
        assert_equal(unlink(laid), 0, "and the name is taken away")
        laid.unsafe_free()
        st.unsafe_free()
        st2.unsafe_free()


def main() raises:
    test_the_room_kept_with_a_word_of_how()
