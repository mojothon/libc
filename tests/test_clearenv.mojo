from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal, assert_true

from libc.constant import c_char
from libc.stdlib import (
    clearenv,
    getenv,
    setenv,
)
from libc.string import strlen
from libc.utils import (
    null_ptr,
    string_to_char_ptr,
)


def test_the_table_the_sayings_read_names_from() raises:
    """`clearenv` -- the table the sayings read
    their names from: what the asking inherited,
    every name of it taken away, so nothing is
    said again -- and what the saying says next
    goes back in by `setenv`. The table is the
    asking's own to hold: what this suite laid in
    itself is there to read after the emptying,
    by the word that puts names back in. The
    word is the saying's own keeping: Darwin's
    library has no call that says it.
    """
    comptime if not CompilationTarget.is_macos():
        var name = string_to_char_ptr("MOJO_TABLE_VAR")
        var value = string_to_char_ptr("hello")
        assert_equal(
            Int(setenv(name, value, 1)),
            0,
            "the name is said into the table",
        )
        var said = getenv(name)
        assert_true(said != null_ptr[c_char](), "and the table says it")
        assert_equal(
            Int(strlen(said)),
            5,
            "the words are the words that were said",
        )
        assert_equal(Int(clearenv()), 0, "the table is emptied")
        assert_equal(
            getenv(name) == null_ptr[c_char](),
            True,
            "and nothing in it is said again",
        )
        var value2 = string_to_char_ptr("restored")
        assert_equal(
            Int(setenv(name, value2, 1)),
            0,
            "the saying goes back in by setenv",
        )
        var again = getenv(name)
        assert_true(again != null_ptr[c_char](), "and it is there to read")
        assert_equal(
            Int(strlen(again)),
            8,
            "the words are the words said after",
        )


def main() raises:
    test_the_table_the_sayings_read_names_from()
