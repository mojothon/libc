"""Tests for `libc.grp`, the words
about the group database.
"""
from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal, assert_true

from libc.grp import getgrouplist, initgroups
from libc.utils import string_to_char_ptr


def test_the_list_of_the_groups_the_user_is_one_of() raises:
    """`getgrouplist` -- the word
    that reads the list of the
    groups a user is one of, and
    puts them where the asking
    points: the one the asking
    names comes first, whether
    the file said so or not.
    The room the asking gives
    is said by what it points
    to, and when the room is
    not enough the list is not
    put anywhere -- what it
    points to says how much
    room the whole list wants.
    """
    # What a room that is not enough is answered with is said differently on
    # Darwin: the refusing is not a question both platforms answer the same
    # way.
    comptime if not CompilationTarget.is_macos():
        var room = unsafe_alloc[UInt32](32)
        var howmany = unsafe_alloc[Int32](1)
        howmany.unsafe_offset(0)[] = 32
        # the base group comes first, and it is the one named
        var said = getgrouplist(
            string_to_char_ptr("root"), UInt32(0), room, howmany
        )
        assert_true(Int(said) >= 0, "the list is read and how many is said")
        assert_equal(
            Int(room.unsafe_offset(0)[]), 0, "the group named comes first"
        )
        # a room that is not enough: the list is not put anywhere, and
        # what was pointed to says how much the whole list wants
        var one = unsafe_alloc[UInt32](1)
        var none = unsafe_alloc[Int32](1)
        none.unsafe_offset(0)[] = 0
        var refused = getgrouplist(
            string_to_char_ptr("root"), UInt32(0), one, none
        )
        assert_equal(Int(refused), -1, "a room that is not enough is refused")
        assert_true(
            Int(none.unsafe_offset(0)[]) >= 1,
            "and what is wanted is said where the room was",
        )
        one.unsafe_free()
        none.unsafe_free()
        room.unsafe_free()
        howmany.unsafe_free()


def test_a_name_nothing_knows_cannot_set_the_groups() raises:
    """`initgroups` -- the word that
    sets the groups a process answers
    to: the group the asking names,
    and all the groups a named user
    belongs to. Setting the groups of
    a process is a privilege, and
    naming a user nothing knows is
    refused as well, so the asking
    leaves the groups of the runner
    as they were.
    """
    var refused = initgroups(string_to_char_ptr("no_such_user_here_xyz"), 0)
    assert_equal(Int(refused), -1, "a name nothing knows is refused")


def main() raises:
    test_a_name_nothing_knows_cannot_set_the_groups()
    test_the_list_of_the_groups_the_user_is_one_of()
    print("test_getgrouplist: ok")
