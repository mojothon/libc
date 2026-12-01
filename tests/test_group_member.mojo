from std.sys import CompilationTarget
from std.testing import assert_equal

from libc.grp import group_member
from libc.unistd import getegid, getgid


def test_who_the_group_lets_in() raises:
    """`group_member` -- whether the asking
    counts among the ones the group lets in:
    the saying looks through the group ids the
    process was let in by, the ones the kernel
    gave it at the beginning, and answers
    whether the one asked after is among them.
    The saying is the kernel's own keeping;
    Darwin's library has no call that says it.
    """
    comptime if not CompilationTarget.is_macos():
        assert_equal(
            group_member(UInt32(getegid())),
            1,
            "the id the process works by is among the ones it was let in by",
        )
        assert_equal(
            group_member(UInt32(getgid())),
            1,
            "and so is the one it was begun with",
        )
        assert_equal(
            group_member(UInt32(99999)),
            0,
            "an id nobody was let in by is not among them",
        )


def main() raises:
    test_who_the_group_lets_in()
