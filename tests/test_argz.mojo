"""Tests for the `libc.argz` bindings."""

from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal, assert_true

from libc.constant import c_char, c_ptr, c_size_t
from libc.stdlib import free
from libc.utils import (
    char_ptr_to_string,
    is_null,
    null_ptr,
    string_to_char_ptr,
)

from libc.argz import (
    argz_count,
    argz_create,
    argz_create_sep,
    argz_extract,
    argz_stringify,
)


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


def test_an_array_of_strings_round_trips() raises:
    """`argz_create` lays an array of strings end to end in a
    room the library makes, and `argz_extract` writes a pointer
    to each one back into an array the caller owns, ended by a
    null pointer. The strings come back in the order they went
    in.
    """
    comptime if not CompilationTarget.is_macos():
        var words = unsafe_alloc[c_ptr[c_char]](4)
        words.unsafe_offset(0)[] = string_to_char_ptr("a")
        words.unsafe_offset(1)[] = string_to_char_ptr("b")
        words.unsafe_offset(2)[] = string_to_char_ptr("c")
        words.unsafe_offset(3)[] = null_ptr[c_char]()
        var room = unsafe_alloc[c_ptr[c_char]](1)
        var length = unsafe_alloc[c_size_t](1)
        assert_equal(
            argz_create(words, room, length),
            0,
            "the array is laid into a room",
        )
        assert_equal(
            Int(length.unsafe_offset(0)[]),
            6,
            "which holds the three strings end to end",
        )
        assert_equal(
            Int(argz_count(room.unsafe_offset(0)[], length.unsafe_offset(0)[])),
            3,
            "and they count as three",
        )
        var back = unsafe_alloc[c_ptr[c_char]](4)
        for i in range(4):
            back.unsafe_offset(i)[] = null_ptr[c_char]()
        argz_extract(room.unsafe_offset(0)[], length.unsafe_offset(0)[], back)
        assert_equal(
            char_ptr_to_string(back.unsafe_offset(0)[]),
            "a",
            "the first pointer is the first string",
        )
        assert_equal(
            char_ptr_to_string(back.unsafe_offset(1)[]),
            "b",
            "the second pointer is the second string",
        )
        assert_equal(
            char_ptr_to_string(back.unsafe_offset(2)[]),
            "c",
            "the third pointer is the third string",
        )
        assert_true(
            is_null(back.unsafe_offset(3)[]),
            "and the array ends with nothing",
        )
        _ = free(room.unsafe_offset(0)[])
        words.unsafe_free()
        room.unsafe_free()
        length.unsafe_free()
        back.unsafe_free()


def main() raises:
    test_an_array_of_strings_round_trips()
    test_strings_held_in_one_room()
    print("test_argz: ok")
