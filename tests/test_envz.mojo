"""Tests for the `libc.envz` bindings."""

from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal, assert_true

from libc.constant import c_char, c_ptr, c_size_t
from libc.string import memcpy
from libc.stdlib import free
from libc.utils import (
    char_ptr_to_string,
    is_null,
    null_ptr,
    string_to_char_ptr,
)

from libc.envz import envz_add, envz_entry, envz_get, envz_remove


def test_names_and_values_in_a_room() raises:
    """`envz_entry` and `envz_get` -- a name found in a room of
    `NAME=value` strings, and the value inside that entry. A name
    that is not there is answered with nothing.
    """
    comptime if not CompilationTarget.is_macos():
        var room = unsafe_alloc[UInt8](32)
        for i in range(32):
            room.unsafe_store(i, 0)
        _ = memcpy(
            room.unsafe_bitcast[NoneType](),
            string_to_char_ptr("FOO=bar").unsafe_bitcast[NoneType](),
            7,
        )
        _ = memcpy(
            room.unsafe_offset(8).unsafe_bitcast[NoneType](),
            string_to_char_ptr("BAZ=qux").unsafe_bitcast[NoneType](),
            7,
        )
        var source = room.unsafe_bitcast[c_char]()
        assert_equal(
            char_ptr_to_string(
                envz_entry(source, 16, string_to_char_ptr("FOO"))
            ),
            "FOO=bar",
            "the entry holds the name and the value",
        )
        assert_equal(
            char_ptr_to_string(envz_get(source, 16, string_to_char_ptr("BAZ"))),
            "qux",
            "and the value is what stands after the equals",
        )
        assert_true(
            is_null(envz_get(source, 16, string_to_char_ptr("NOPE"))),
            "and a name that is not there is answered with nothing",
        )
        room.unsafe_free()


def test_names_put_in_and_taken_away() raises:
    """`envz_add` and `envz_remove` -- a name put into an empty
    room, put again with another value, and taken out again.
    Putting a name that is already there takes the old entry
    out first, so the room stays the same size.
    """
    comptime if not CompilationTarget.is_macos():
        var room = unsafe_alloc[c_ptr[c_char]](1)
        var length = unsafe_alloc[c_size_t](1)
        room.unsafe_offset(0)[] = null_ptr[c_char]()
        length.unsafe_offset(0)[] = 0
        assert_equal(
            envz_add(
                room,
                length,
                string_to_char_ptr("FOO"),
                string_to_char_ptr("bar"),
            ),
            0,
            "the name is put into the room",
        )
        assert_equal(
            Int(length.unsafe_offset(0)[]),
            8,
            "and the room grows by the entry",
        )
        assert_equal(
            char_ptr_to_string(
                envz_get(
                    room.unsafe_offset(0)[],
                    length.unsafe_offset(0)[],
                    string_to_char_ptr("FOO"),
                )
            ),
            "bar",
            "and the value read back is the one put in",
        )
        assert_equal(
            envz_add(
                room,
                length,
                string_to_char_ptr("FOO"),
                string_to_char_ptr("baz"),
            ),
            0,
            "and putting the same name again answers the same",
        )
        assert_equal(
            Int(length.unsafe_offset(0)[]),
            8,
            "the old entry was taken out first",
        )
        assert_equal(
            char_ptr_to_string(
                envz_get(
                    room.unsafe_offset(0)[],
                    length.unsafe_offset(0)[],
                    string_to_char_ptr("FOO"),
                )
            ),
            "baz",
            "and the new value is the one read back",
        )
        envz_remove(room, length, string_to_char_ptr("FOO"))
        assert_equal(
            Int(length.unsafe_offset(0)[]),
            0,
            "and taking the name out leaves the room empty",
        )
        assert_true(
            is_null(
                envz_get(
                    room.unsafe_offset(0)[],
                    length.unsafe_offset(0)[],
                    string_to_char_ptr("FOO"),
                )
            ),
            "so the name is no longer there",
        )
        _ = free(room.unsafe_offset(0)[])
        room.unsafe_free()
        length.unsafe_free()


def main() raises:
    test_names_put_in_and_taken_away()
    test_names_and_values_in_a_room()
    print("test_envz: ok")
