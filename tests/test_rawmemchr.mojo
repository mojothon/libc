from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_true

from libc.constant import c_ptr
from libc.string import rawmemchr


def test_the_word_of_how_far_spared() raises:
    """`rawmemchr` -- the word `memchr` says,
    said without the word of how far: the
    saying looks for the byte from where the
    room begins and does not stop to ask where
    the room ends -- the byte is trusted to be
    there, and the looking goes until it is
    found. What the asking saves is the word of
    the length, and the saying is the quicker
    for it. The word is GNU's own, and Darwin's
    library has no call that says it.
    """
    comptime if not CompilationTarget.is_macos():
        var room = unsafe_alloc[UInt8](16)
        for i in range(16):
            room.unsafe_offset(i)[] = UInt8(0xAB)
        var first = rawmemchr(room, 0xAB)
        assert_true(
            Int(first) == Int(room),
            "the byte looked for is found where the room begins",
        )
        room.unsafe_offset(7)[] = UInt8(0x5A)
        var found = rawmemchr(room, 0x5A)
        assert_true(
            Int(found) == Int(room) + 7,
            "and the one looked for after is found where it is laid",
        )
        room.unsafe_offset(12)[] = UInt8(0x5A)
        var again = rawmemchr(room, 0x5A)
        assert_true(
            Int(again) == Int(room) + 7,
            "and the first of two is what the saying answers",
        )
        room.unsafe_free()


def main() raises:
    test_the_word_of_how_far_spared()
