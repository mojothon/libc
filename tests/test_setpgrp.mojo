"""Tests for `libc.unistd`, the words
about what this one holds and
where it stands.
"""
from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal, assert_true

from libc.stdlib import exit
from libc.sys.wait import WEXITSTATUS, WIFEXITED, waitpid
from libc.unistd import fork, getpgrp, getpid, setpgrp


def test_the_one_who_leads_the_group_it_makes() raises:
    """`setpgrp` -- the word that
    makes this one its own: the
    asking leaves the group it was
    put in and leads the one that
    carries its number, which is
    what `setpgid` says with both
    numbers being this one's. The
    one that was put in with the
    others goes and makes its own,
    and the one it came from keeps
    the group it had.
    """
    # The word is answered differently on Darwin, where the library keeps
    # what the older saying of it was and the asking of it does not lead
    # the group it should: the making of the group is not a question both
    # platforms answer the same way.
    comptime if not CompilationTarget.is_macos():
        var parent_grp = getpgrp()
        var child = fork()
        assert_true(child >= 0, "the word is said by one of its own")
        if child == 0:
            var self = getpid()
            var r = setpgrp()
            if r != 0:
                _ = exit(9)
            # the group it now leads is the one that carries its number
            if getpgrp() != self:
                _ = exit(8)
            _ = exit(0)
        var status = unsafe_alloc[Int32](1)
        status.unsafe_offset(0)[] = 0
        assert_equal(
            waitpid(child, status, 0),
            child,
            "the one that made its own is waited for",
        )
        assert_true(
            WIFEXITED(status.unsafe_load()), "and it went of its own accord"
        )
        assert_equal(
            Int(WEXITSTATUS(status.unsafe_load())), 0, "and the group was made"
        )
        status.unsafe_free()
        # the one it came from keeps the group it had
        assert_equal(
            getpgrp(), parent_grp, "and the asking's group is where it was"
        )


def main() raises:
    test_the_one_who_leads_the_group_it_makes()
    print("test_setpgrp: ok")
