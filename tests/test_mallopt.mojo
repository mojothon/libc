from std.sys import CompilationTarget
from std.testing import assert_equal

from libc.stdlib import mallopt


def test_the_word_said_to_the_keeper() raises:
    """`mallopt` -- the word that says how the
    keeping of rooms goes, said to the keeper:
    a word of what to change, said as a number
    the keeper knows -- negative three is the
    word for the size past which a room is
    asked of the machine rather than the heap --
    and a word of what the change is to be. The
    word is the keeper's own, and Darwin's
    library has no call that says it.
    """
    comptime if not CompilationTarget.is_macos():
        assert_equal(
            mallopt(-3, 131072),  # M_MMAP_THRESHOLD
            1,
            "the keeper takes the word",
        )
        assert_equal(
            mallopt(-1, 65536),  # M_TRIM_THRESHOLD
            1,
            "and another word of the keeping as well",
        )


def main() raises:
    test_the_word_said_to_the_keeper()
