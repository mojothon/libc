from std.sys import CompilationTarget
from std.testing import assert_true

from libc.math import finite, finitef


def test_whether_the_number_can_be_counted() raises:
    """`finite` and `finitef` -- whether the
    number says a number: the asking answers
    whether what is held is one that can be
    counted -- not the one without end, and
    not the one that is no number at all. The
    words come before the wider one that the
    standard says, and answer only for the two
    ends of the question. Where the words are
    not had, the saying is said by the asking
    itself, in the way the kind of number
    knows.
    """
    comptime if not CompilationTarget.is_macos():
        assert_true(
            finite(1.0) != 0,
            "one can be counted",
        )
        assert_true(
            finite(0.0) != 0,
            "and so can nothing",
        )
        assert_true(
            finite(-1.5) != 0,
            "and what is said below nothing",
        )
        assert_true(
            finite(1.0 / 0.0) == 0,
            "the one without end cannot be counted",
        )
        assert_true(
            finite(0.0 / 0.0) == 0,
            "and neither can the one that is no number at all",
        )
        assert_true(
            finitef(1.0) != 0,
            "the narrower kind says the same of its own",
        )
        assert_true(
            finitef(1.0 / 0.0) == 0,
            "and refuses the one without end as well",
        )


def main() raises:
    test_whether_the_number_can_be_counted()
