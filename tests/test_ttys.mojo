"""Tests for `libc.ttys`, the words
about the ttys database.
"""
from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal, assert_true

from libc.ttys import endttyent, getttynam, getttyent, setttyent, ttyent
from libc.utils import is_null, string_to_char_ptr


def test_the_walk_through_the_ttys_file() raises:
    """`setttyent`, `getttyent`,
    `endttyent` -- the words that
    open the ttys database, walk
    it, and end the walk. What
    the walk answers depends on
    whether the machine keeps a
    ttys file at all: a machine
    that keeps one answers the
    opening with a yes and the
    walk with rows; a machine
    that keeps none answers the
    opening with a no and the
    walk with nothing. The
    closing is said either way.
    """
    var opened = setttyent()
    comptime if CompilationTarget.is_macos():
        # the machine keeps the file, so the opening is said
        assert_equal(Int(opened), 1, "the file is opened and said so")

        # the walk has rows in it
        var row = getttyent()
        assert_true(not is_null(row), "and the walk has rows in it")

        # the first row is named
        var named = row[0].ty_name()
        assert_true(named.byte_length() > 0, "and the first row is named")

        # the name the file knows, asked by name, is the row it names
        var byname = getttynam(string_to_char_ptr(named))
        assert_true(
            not is_null(byname), "the name the file knows is its own row"
        )

        # the closing is said
        assert_equal(Int(endttyent()), 1, "and the walk is ended")

        # after the close, a read is nothing
        assert_true(
            is_null(getttyent()), "and a read after the close is nothing"
        )
    else:
        # the machine keeps no ttys file, so the opening is said no
        assert_equal(Int(opened), 0, "a file that is not there is not opened")

        # and the walk answers with nothing
        assert_true(is_null(getttyent()), "and the walk answers with nothing")

        # the closing is said even so
        assert_equal(Int(endttyent()), 1, "and the closing is said even so")

        # after the close, a read is still nothing
        assert_true(
            is_null(getttyent()), "and a read after the close is nothing"
        )


def test_the_name_the_file_says_nothing_of() raises:
    """`getttynam` -- the word
    that asks the ttys database
    for the row a name stands
    for. A name nothing in the
    file says is answered with a
    null, and this is a question
    both platforms answer the
    same way.
    """
    var missing = getttynam(string_to_char_ptr("no_such_tty_here"))
    assert_true(is_null(missing), "a name the file says nothing of is a null")


def main() raises:
    test_the_walk_through_the_ttys_file()
    test_the_name_the_file_says_nothing_of()
    print("test_ttys: ok")
