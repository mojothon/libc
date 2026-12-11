"""Tests for the `libc.gettext` bindings."""

from std.sys import CompilationTarget
from std.testing import assert_equal, assert_true

from libc.constant import c_char, c_ulong
from libc.utils import char_ptr_to_string, null_ptr, string_to_char_ptr

from libc.gettext import (
    bindtextdomain,
    dgettext,
    gettext,
    ngettext,
    textdomain,
)


def test_messages_asked_in_a_domain() raises:
    """`gettext` finds a message in the current domain, `dgettext`
    in one named by the caller, and `ngettext` chooses between a
    message for one and one for many. With no catalogue anywhere,
    the message asked for is the one handed back. `textdomain`
    sets the standing domain and `bindtextdomain` says where its
    catalogues are looked for.
    """
    comptime if not CompilationTarget.is_macos():
        assert_equal(
            char_ptr_to_string(gettext(string_to_char_ptr("hello"))),
            "hello",
            "a message with no translation is handed back",
        )
        var dir_before = char_ptr_to_string(
            bindtextdomain(string_to_char_ptr("libc-test"), null_ptr[c_char]())
        )
        assert_equal(
            char_ptr_to_string(
                dgettext(
                    string_to_char_ptr("libc-test"), string_to_char_ptr("hi")
                )
            ),
            "hi",
            "and the same asking in a named domain",
        )
        assert_equal(
            char_ptr_to_string(
                bindtextdomain(
                    string_to_char_ptr("libc-test"), null_ptr[c_char]()
                )
            ),
            dir_before,
            "and asking for a message binds no directory",
        )
        assert_equal(
            char_ptr_to_string(
                ngettext(
                    string_to_char_ptr("one"),
                    string_to_char_ptr("many"),
                    c_ulong(1),
                )
            ),
            "one",
            "one asks for the message for one",
        )
        assert_equal(
            char_ptr_to_string(
                ngettext(
                    string_to_char_ptr("one"),
                    string_to_char_ptr("many"),
                    c_ulong(2),
                )
            ),
            "many",
            "and two asks for the message for many",
        )
        var previous = textdomain(null_ptr[c_char]())
        var previous_name = char_ptr_to_string(previous)
        assert_true(
            char_ptr_to_string(previous).byte_length() > 0,
            "a standing domain is there to be asked about",
        )
        assert_equal(
            char_ptr_to_string(textdomain(string_to_char_ptr("libc-test"))),
            "libc-test",
            "and a new one is set",
        )
        assert_equal(
            char_ptr_to_string(
                bindtextdomain(
                    string_to_char_ptr("libc-test"), string_to_char_ptr("/tmp")
                )
            ),
            "/tmp",
            "the directory named for its catalogues is handed back",
        )
        assert_equal(
            char_ptr_to_string(
                bindtextdomain(
                    string_to_char_ptr("libc-test"), null_ptr[c_char]()
                )
            ),
            "/tmp",
            "and the binding stays after the naming",
        )
        assert_equal(
            char_ptr_to_string(gettext(string_to_char_ptr("hello"))),
            "hello",
            "and askings still hand back what they are given",
        )
        _ = textdomain(previous)
        assert_equal(
            char_ptr_to_string(textdomain(null_ptr[c_char]())),
            previous_name,
            "and the standing domain is put back",
        )


def main() raises:
    test_messages_asked_in_a_domain()
    print("test_gettext: ok")
