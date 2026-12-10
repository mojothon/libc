"""Tests for the `libc.envz` bindings."""

from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal, assert_true

from libc.constant import c_char
from libc.string import memcpy
from libc.utils import char_ptr_to_string, is_null, string_to_char_ptr

from libc.envz import envz_entry, envz_get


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


def main() raises:
    test_names_and_values_in_a_room()
    print("test_envz: ok")
