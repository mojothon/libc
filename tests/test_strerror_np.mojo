from std.sys import CompilationTarget
from std.testing import assert_equal, assert_true

from libc.constant import EINVAL, EDOM, c_int
from libc.string import strerrorname_np, strerrordesc_np
from libc.utils import char_ptr_to_string, null_ptr


def test_what_an_errno_value_is_called_and_means() raises:
    """`strerrorname_np` and `strerrordesc_np`
    -- what an `errno` value is called, and
    what it means: the first says the name the
    way the headers spell it, the second says
    the words a person reads, without the
    number and the bracketing words
    `strerror` writes around it. A number that
    is no `errno` value at all is called and
    described by nothing: both words hand back
    nothing for it, where `strerror` always
    has something to say.
    """
    comptime if not CompilationTarget.is_macos():
        # the name is the name the headers spell
        assert_equal(
            char_ptr_to_string(strerrorname_np(Int32(EINVAL))),
            "EINVAL",
            "the name is spelled the way the header spells it",
        )
        # the description is the words a person reads
        var desc = char_ptr_to_string(strerrordesc_np(Int32(EDOM)))
        assert_true(
            desc.byte_length() > 0,
            "the description says what it means",
        )
        # zero is named and described like any other
        assert_equal(
            char_ptr_to_string(strerrorname_np(Int32(0))),
            "0",
            "and zero is named like any other number",
        )
        # a number that is no errno value at all is called
        # by nothing: both words hand back nothing for it
        assert_true(
            strerrorname_np(Int32(-999)) == null_ptr[UInt8](),
            "a number that is not one is named by nothing",
        )
        assert_true(
            strerrordesc_np(Int32(-999)) == null_ptr[UInt8](),
            "and described by nothing",
        )


def main() raises:
    test_what_an_errno_value_is_called_and_means()
