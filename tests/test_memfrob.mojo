from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal, assert_true

from libc.string import memfrob


def test_the_room_said_to_its_other() raises:
    """`memfrob` -- a room of bytes said to its
    other: every byte is answered with what
    forty-two says the other of it is, and the
    word said again answers what it was. What
    is frobbed twice is what was laid down, and
    nothing is kept but the saying. The word is
    GNU's own, and Darwin's library has no call
    that says it.
    """
    comptime if not CompilationTarget.is_macos():
        var room = unsafe_alloc[UInt8](16)
        for i in range(16):
            room.unsafe_offset(i)[] = UInt8(0xAB)
        memfrob(room, 16)
        var every = True
        for i in range(16):
            if room.unsafe_offset(i)[] != UInt8(0xAB ^ 42):
                every = False
        assert_true(
            every,
            "every byte is what forty-two says the other of it is",
        )
        memfrob(room, 16)
        var laid = True
        for i in range(16):
            if room.unsafe_offset(i)[] != UInt8(0xAB):
                laid = False
        assert_true(
            laid,
            "what is frobbed twice is what was laid down",
        )
        var same = memfrob(room, 16)
        assert_equal(
            Int(same) == Int(room),
            True,
            "the saying is laid in place",
        )
        room.unsafe_free()


def main() raises:
    test_the_room_said_to_its_other()
