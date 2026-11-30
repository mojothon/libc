from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal, assert_true

from libc.string import strlen
from libc.unistd import cuserid
from libc.utils import null_ptr


def test_who_is_at_the_line() raises:
    """`cuserid` -- who is at the line: the name
    of the one the asking runs as, said into the
    room the asking brings, or said from the
    word's own room when no room is brought.
    The word the saying keeps that Darwin's
    library has no call to say, and one the old
    sayings have laid down -- `getlogin` is what
    to say.
    """
    comptime if not CompilationTarget.is_macos():
        var room = unsafe_alloc[UInt8](64)
        var said = cuserid(room)
        assert_equal(
            said == room,
            True,
            "the name is said into the room the asking brings",
        )
        assert_true(Int(strlen(said)) > 0, "and a name is what is said")
        var from_own_room = cuserid(null_ptr[UInt8]())
        assert_true(
            from_own_room != null_ptr[UInt8](),
            "the word says the name from its own room too",
        )
        assert_true(
            Int(strlen(from_own_room)) > 0,
            "and a name is what is said from there as well",
        )
        room.unsafe_free()


def main() raises:
    test_who_is_at_the_line()
