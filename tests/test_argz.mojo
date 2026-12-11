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
    argz_add,
    argz_add_sep,
    argz_append,
    argz_count,
    argz_create,
    argz_create_sep,
    argz_delete,
    argz_extract,
    argz_insert,
    argz_next,
    argz_replace,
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


def test_strings_put_at_the_end_and_walked() raises:
    """`argz_add` puts strings at the end of a room, `argz_append`
    puts a whole room there, and `argz_next` walks what is in
    one. What was put in comes back in the order it went in.
    """
    comptime if not CompilationTarget.is_macos():
        var room = unsafe_alloc[c_ptr[c_char]](1)
        var length = unsafe_alloc[c_size_t](1)
        room.unsafe_offset(0)[] = null_ptr[c_char]()
        length.unsafe_offset(0)[] = 0
        assert_equal(
            argz_add(room, length, string_to_char_ptr("a")),
            0,
            "the first string is put in",
        )
        assert_equal(
            argz_add(room, length, string_to_char_ptr("b")),
            0,
            "and the second string after it",
        )
        assert_equal(
            Int(length.unsafe_offset(0)[]),
            4,
            "the room grew by the two strings",
        )
        var first = argz_next(
            room.unsafe_offset(0)[],
            length.unsafe_offset(0)[],
            null_ptr[c_char](),
        )
        assert_equal(
            char_ptr_to_string(first),
            "a",
            "and the walk starts at the first one",
        )
        var second = argz_next(
            room.unsafe_offset(0)[], length.unsafe_offset(0)[], first
        )
        assert_equal(
            char_ptr_to_string(second),
            "b",
            "then goes to the second one",
        )
        assert_true(
            is_null(
                argz_next(
                    room.unsafe_offset(0)[], length.unsafe_offset(0)[], second
                )
            ),
            "and answers with nothing after the last one",
        )
        var more = unsafe_alloc[c_ptr[c_char]](1)
        var more_len = unsafe_alloc[c_size_t](1)
        more.unsafe_offset(0)[] = null_ptr[c_char]()
        more_len.unsafe_offset(0)[] = 0
        assert_equal(
            argz_create_sep(string_to_char_ptr("c:d"), 58, more, more_len),
            0,
            "a second room is made from a string with a separator",
        )
        assert_equal(
            argz_append(
                room,
                length,
                more.unsafe_offset(0)[],
                more_len.unsafe_offset(0)[],
            ),
            0,
            "and the second room is put at the end",
        )
        assert_equal(
            Int(length.unsafe_offset(0)[]),
            8,
            "the room grew by the two strings again",
        )
        assert_equal(
            Int(argz_count(room.unsafe_offset(0)[], length.unsafe_offset(0)[])),
            4,
            "and now holds four strings",
        )
        argz_stringify(room.unsafe_offset(0)[], length.unsafe_offset(0)[], 58)
        assert_equal(
            char_ptr_to_string(room.unsafe_offset(0)[]),
            "a:b:c:d",
            "in the order they were put in",
        )
        _ = free(room.unsafe_offset(0)[])
        _ = free(more.unsafe_offset(0)[])
        room.unsafe_free()
        length.unsafe_free()
        more.unsafe_free()
        more_len.unsafe_free()


def test_strings_taken_out_put_in_and_changed() raises:
    """`argz_delete` takes a string out of a room, `argz_insert`
    puts one in at a chosen place, and `argz_replace` puts one
    string in the place of another everywhere it stands. The
    room stays a room of strings through all three.
    """
    comptime if not CompilationTarget.is_macos():
        var room = unsafe_alloc[c_ptr[c_char]](1)
        var length = unsafe_alloc[c_size_t](1)
        room.unsafe_offset(0)[] = null_ptr[c_char]()
        length.unsafe_offset(0)[] = 0
        assert_equal(
            argz_create_sep(string_to_char_ptr("a:b:c"), 58, room, length),
            0,
            "the room starts with three strings",
        )
        var second = argz_next(
            room.unsafe_offset(0)[],
            length.unsafe_offset(0)[],
            argz_next(
                room.unsafe_offset(0)[],
                length.unsafe_offset(0)[],
                null_ptr[c_char](),
            ),
        )
        assert_equal(
            char_ptr_to_string(second),
            "b",
            "and the pointer found is the second string",
        )
        assert_equal(
            argz_insert(room, length, second, string_to_char_ptr("X")),
            0,
            "a string is put in before it",
        )
        assert_equal(
            Int(length.unsafe_offset(0)[]),
            8,
            "and the room grew by that string",
        )
        assert_equal(
            Int(argz_count(room.unsafe_offset(0)[], length.unsafe_offset(0)[])),
            4,
            "which is now four strings",
        )
        var first = argz_next(
            room.unsafe_offset(0)[],
            length.unsafe_offset(0)[],
            null_ptr[c_char](),
        )
        argz_delete(room, length, first)
        assert_equal(
            Int(length.unsafe_offset(0)[]),
            6,
            "and taking the first out shrinks the room again",
        )
        assert_equal(
            Int(argz_count(room.unsafe_offset(0)[], length.unsafe_offset(0)[])),
            3,
            "back to three strings",
        )
        var changed = unsafe_alloc[UInt32](1)
        changed.unsafe_offset(0)[] = 0
        assert_equal(
            argz_replace(
                room,
                length,
                string_to_char_ptr("X"),
                string_to_char_ptr("Y"),
                changed,
            ),
            0,
            "and the string put in is changed for another",
        )
        assert_equal(
            Int(changed.unsafe_offset(0)[]),
            1,
            "one string was changed",
        )
        argz_stringify(room.unsafe_offset(0)[], length.unsafe_offset(0)[], 58)
        assert_equal(
            char_ptr_to_string(room.unsafe_offset(0)[]),
            "Y:b:c",
            "and the room reads as the strings now in it",
        )
        _ = free(room.unsafe_offset(0)[])
        room.unsafe_free()
        length.unsafe_free()
        changed.unsafe_free()


def test_strings_cut_and_put_at_the_end() raises:
    """`argz_add_sep` cuts a string at a separator and puts every
    piece at the end of a room. Two askings put five strings in
    one room, in the order they were cut out.
    """
    comptime if not CompilationTarget.is_macos():
        var room = unsafe_alloc[c_ptr[c_char]](1)
        var length = unsafe_alloc[c_size_t](1)
        room.unsafe_offset(0)[] = null_ptr[c_char]()
        length.unsafe_offset(0)[] = 0
        assert_equal(
            argz_add_sep(room, length, string_to_char_ptr("a:b:c"), 58),
            0,
            "the first string is cut and put in",
        )
        assert_equal(
            Int(length.unsafe_offset(0)[]),
            6,
            "and the room holds the three pieces",
        )
        assert_equal(
            Int(argz_count(room.unsafe_offset(0)[], length.unsafe_offset(0)[])),
            3,
            "which count as three strings",
        )
        assert_equal(
            argz_add_sep(room, length, string_to_char_ptr("d:e"), 58),
            0,
            "and a second string is cut and put in too",
        )
        assert_equal(
            Int(length.unsafe_offset(0)[]),
            10,
            "the room grew by two more strings",
        )
        assert_equal(
            Int(argz_count(room.unsafe_offset(0)[], length.unsafe_offset(0)[])),
            5,
            "and now holds five",
        )
        argz_stringify(room.unsafe_offset(0)[], length.unsafe_offset(0)[], 58)
        assert_equal(
            char_ptr_to_string(room.unsafe_offset(0)[]),
            "a:b:c:d:e",
            "in the order they were put in",
        )
        _ = free(room.unsafe_offset(0)[])
        room.unsafe_free()
        length.unsafe_free()


def main() raises:
    test_strings_cut_and_put_at_the_end()
    test_strings_taken_out_put_in_and_changed()
    test_strings_put_at_the_end_and_walked()
    test_an_array_of_strings_round_trips()
    test_strings_held_in_one_room()
    print("test_argz: ok")
