"""Tests for the `libc.argz` bindings."""

from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal

from libc.constant import c_char, c_ptr, c_size_t
from libc.stdlib import free
from libc.utils import char_ptr_to_string, null_ptr, string_to_char_ptr

from libc.argz import argz_count, argz_create_sep, argz_stringify


def test_strings_held_in_one_room() raises:
    """`argz_create_sep`, `argz_count` and `argz_stringify` -- one room
    holding three strings laid end to end. Cutting `a:b:c` at the colon
    makes three strings of it, and putting the colons back where the
    strings ended makes the one string again.
    """
    comptime if not CompilationTarget.is_macos():
        var room = unsafe_alloc[c_ptr[c_char]](1)
        var length = unsafe_alloc[c_size_t](1)
        room.unsafe_offset(0)[] = null_ptr[c_char]()
        length.unsafe_offset(0)[] = 0
        assert_equal(
            argz_create_sep(string_to_char_ptr("a:b:c"), 58, room, length),
            0,
            "the string is cut where the colon stands",
        )
        assert_equal(
            Int(length.unsafe_offset(0)[]),
            6,
            "and the room is the three pieces end to end",
        )
        assert_equal(
            Int(argz_count(room.unsafe_offset(0)[], length.unsafe_offset(0)[])),
            3,
            "which is three strings",
        )
        argz_stringify(room.unsafe_offset(0)[], length.unsafe_offset(0)[], 58)
        assert_equal(
            char_ptr_to_string(room.unsafe_offset(0)[]),
            "a:b:c",
            "and the separator put back reads as one string",
        )
        _ = free(room.unsafe_offset(0)[])
        room.unsafe_free()
        length.unsafe_free()


def main() raises:
    test_strings_held_in_one_room()
    print("test_argz: ok")
