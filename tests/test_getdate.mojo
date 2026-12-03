from std.testing import assert_equal, assert_true

from libc.constant import c_char
from libc.file import FILE, fclose, fopen, fputs
from libc.stdlib import getenv, setenv
from libc.time import tm, getdate
from libc.utils import null_ptr, string_to_char_ptr


def test_what_a_person_wrote_is_read_as_a_time() raises:
    """`getdate` -- what a person wrote,
    turned into a time: the template named
    by `DATEMSK` says what a date looks
    like, and the first line of it that the
    string fits is the one that reads it.
    The time is had on the answer: the
    fields are the ones the string said,
    read through the template. A string
    that fits no line at all is read by
    nothing: the word hands back nothing
    and says why in a number of its own.
    """
    # the template says what a date looks like
    var file = fopen(
        string_to_char_ptr("/tmp/libc_getdate_test.tmpl"),
        string_to_char_ptr("w"),
    )
    assert_true(
        file != null_ptr[FILE](),
        "the template is written",
    )
    _ = fputs(string_to_char_ptr("%m/%d/%y %H:%M:%S\n"), file)
    _ = fclose(file)

    # DATEMSK names the template
    assert_equal(
        setenv(
            string_to_char_ptr("DATEMSK"),
            string_to_char_ptr("/tmp/libc_getdate_test.tmpl"),
            1,
        ),
        0,
        "the word that names the template stands",
    )
    assert_true(
        getenv(string_to_char_ptr("DATEMSK")) != null_ptr[c_char](),
        "and is had by asking",
    )

    # the first line the string fits is the one that reads it
    var t = getdate(string_to_char_ptr("12/31/26 15:04:05"))
    assert_true(
        t != null_ptr[tm](),
        "the string is read as a time",
    )
    assert_equal(
        Int(t[].tm_year),
        126,
        "and the year is the one the string said",
    )
    assert_equal(
        Int(t[].tm_mon),
        11,
        "and the month, counted from zero, is December",
    )
    assert_equal(
        Int(t[].tm_mday),
        31,
        "and the day is the last of it",
    )
    assert_equal(
        Int(t[].tm_hour),
        15,
        "and the hour is the one the string said",
    )
    assert_equal(
        Int(t[].tm_min),
        4,
        "and the minute with it",
    )
    assert_equal(
        Int(t[].tm_sec),
        5,
        "and the second",
    )

    # a string that fits no line at all is read by nothing
    var refused = getdate(string_to_char_ptr("not a date at all"))
    assert_true(
        refused == null_ptr[tm](),
        "a string that fits no line is read by nothing",
    )


def main() raises:
    test_what_a_person_wrote_is_read_as_a_time()
