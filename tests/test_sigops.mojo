from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal

from libc.signal import (
    sigaddset,
    sigandset,
    sigemptyset,
    sigisemptyset,
    sigismember,
    sigorset,
)


def test_what_two_rooms_say_together() raises:
    """`sigorset`, `sigandset` and
    `sigisemptyset` -- the words that say what
    two rooms of signals say together: one
    makes a room of what is in either, one a
    room of what is in both, and one answers
    whether a room says nothing at all. The
    words are GNU's own, and Darwin's library
    has no calls that say them.
    """
    comptime if not CompilationTarget.is_macos():
        var first = unsafe_alloc[UInt8](128)
        var second = unsafe_alloc[UInt8](128)
        var made = unsafe_alloc[UInt8](128)
        sigemptyset(first)
        sigemptyset(second)
        sigaddset(first, 2)
        sigaddset(first, 5)
        sigaddset(second, 5)
        sigaddset(second, 9)
        assert_equal(
            sigorset(made, first, second),
            0,
            "the room of what either says is made",
        )
        assert_equal(
            sigismember(made, 2),
            1,
            "what only the first says is in it",
        )
        assert_equal(
            sigismember(made, 5),
            1,
            "what both say is in it",
        )
        assert_equal(
            sigismember(made, 9),
            1,
            "what only the second says is in it too",
        )
        assert_equal(
            sigandset(made, first, second),
            0,
            "the room of what both say is made",
        )
        assert_equal(
            sigismember(made, 5),
            1,
            "what both say is in it, and",
        )
        assert_equal(
            sigismember(made, 2),
            0,
            "what only one says is not",
        )
        assert_equal(
            sigisemptyset(made),
            0,
            "a room with a signal in it is not empty",
        )
        sigemptyset(made)
        assert_equal(
            sigisemptyset(made),
            1,
            "and a room said empty says nothing at all",
        )
        first.unsafe_free()
        second.unsafe_free()
        made.unsafe_free()


def main() raises:
    test_what_two_rooms_say_together()
