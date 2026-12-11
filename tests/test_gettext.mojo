"""Tests for the `libc.gettext` bindings."""

from std.sys import CompilationTarget
from std.testing import assert_equal, assert_true

from libc.constant import c_char, c_ulong
from libc.locale import LC_MESSAGES
from libc.utils import char_ptr_to_string, is_null, null_ptr, string_to_char_ptr

from libc.gettext import (
    bind_textdomain_codeset,
    bindtextdomain,
    dcgettext,
    dcngettext,
    dgettext,
    dngettext,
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
        assert_equal(
            char_ptr_to_string(
                dcgettext(
                    string_to_char_ptr("libc-test"),
                    string_to_char_ptr("hi"),
                    LC_MESSAGES,
                )
            ),
            "hi",
            "a message in a named domain and category is handed back",
        )
        assert_equal(
            char_ptr_to_string(
                dngettext(
                    string_to_char_ptr("libc-test"),
                    string_to_char_ptr("one"),
                    string_to_char_ptr("many"),
                    c_ulong(1),
                )
            ),
            "one",
            "and a named domain chooses the message for one",
        )
        assert_equal(
            char_ptr_to_string(
                dngettext(
                    string_to_char_ptr("libc-test"),
                    string_to_char_ptr("one"),
                    string_to_char_ptr("many"),
                    c_ulong(2),
                )
            ),
            "many",
            "and the message for many",
        )
        assert_equal(
            char_ptr_to_string(
                dcngettext(
                    string_to_char_ptr("libc-test"),
                    string_to_char_ptr("one"),
                    string_to_char_ptr("many"),
                    c_ulong(1),
                    LC_MESSAGES,
                )
            ),
            "one",
            "and the same choosing with a category named",
        )
        assert_equal(
            char_ptr_to_string(
                dcngettext(
                    string_to_char_ptr("libc-test"),
                    string_to_char_ptr("one"),
                    string_to_char_ptr("many"),
                    c_ulong(2),
                    LC_MESSAGES,
                )
            ),
            "many",
            "chooses the message for many",
        )
        assert_true(
            is_null(
                bind_textdomain_codeset(
                    string_to_char_ptr("libc-test"), null_ptr[c_char]()
                )
            ),
            "no encoding is bound before one is named",
        )
        assert_equal(
            char_ptr_to_string(
                bind_textdomain_codeset(
                    string_to_char_ptr("libc-test"), string_to_char_ptr("UTF-8")
                )
            ),
            "UTF-8",
            "an encoding named for the domain is handed back",
        )
        assert_equal(
            char_ptr_to_string(
                bind_textdomain_codeset(
                    string_to_char_ptr("libc-test"), null_ptr[c_char]()
                )
            ),
            "UTF-8",
            "and the binding stays after the naming",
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
