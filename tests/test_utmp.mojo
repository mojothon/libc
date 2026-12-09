from std.sys import CompilationTarget
from std.testing import assert_true

from libc.utmp import endutent, setutent


def test_the_login_walk_opens_and_closes() raises:
    """`setutent` and `endutent` -- the opening and the closing of
    the walk of the machine's login records. Neither asks for a
    record: the walk is opened and closed again, and a second walk
    opened after the first is ended begins as the first did.
    """
    comptime if not CompilationTarget.is_macos():
        setutent()
        endutent()
        setutent()
        endutent()


def main() raises:
    test_the_login_walk_opens_and_closes()
