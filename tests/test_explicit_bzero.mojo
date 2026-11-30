from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_true

from libc.string import explicit_bzero


def test_the_saying_not_taken_back() raises:
    """`explicit_bzero` -- the word `bzero` says,
    said again where the saying will not be
    taken back: the room is said to nothing, and
    the saying stands even when nothing reads
    the room again. A word the saying keeps that
    Darwin's library has no call to say.
    """
    comptime if not CompilationTarget.is_macos():
        var room = unsafe_alloc[UInt8](32)
        for i in range(32):
            room.unsafe_offset(i)[] = UInt8(0x41)
        explicit_bzero(room, 32)
        var every_byte = True
        for i in range(32):
            if room.unsafe_offset(i)[] != 0:
                every_byte = False
        assert_true(
            every_byte,
            "the room is said to nothing",
        )
        room.unsafe_free()


def main() raises:
    test_the_saying_not_taken_back()
