# -----------------------------------
# author: llango
# email: rontomai@gmail.com
# github: github.com/llango
# ----------------------------------
# GNU libc <libintl.h>, the messages a program shows in the
# language of its locale. Where no translation is found, the
# word asked for is the word handed back: that is what makes
# these calls easy to ask without changing the machine's
# language. Darwin's library has none of them.
from std.ffi import external_call
from std.sys import CompilationTarget

from libc.constant import c_char, c_int, c_ptr, c_ulong
from libc.utils import null_ptr


def gettext(msgid: c_ptr[c_char]) -> c_ptr[c_char]:
    """GNU libc `gettext` function.

    Reference:
        https://man7.org/linux/man-pages/man3/gettext.3.html

    Description:
        The message in the current domain that corresponds to the
        one asked for, or the one asked for when there is no
        translation.

    Args:
        msgid: The message to look for.

    Returns:
        The translated message, or the one asked for.

    Notes:
        This is a GNU word: where the C library has no symbol behind
        it, the word asked for is the one handed back.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["gettext", c_ptr[c_char], c_ptr[c_char]](msgid)
    else:
        return msgid


def dgettext(domainname: c_ptr[c_char], msgid: c_ptr[c_char]) -> c_ptr[c_char]:
    """GNU libc `dgettext` function.

    Reference:
        https://man7.org/linux/man-pages/man3/dgettext.3.html

    Description:
        The same asking as `gettext`, in a domain named by the
        caller rather than the current one.

    Args:
        domainname: The domain to ask in.
        msgid: The message to look for.

    Returns:
        The translated message, or the one asked for.

    Notes:
        This is a GNU word: where the C library has no symbol behind
        it, the word asked for is the one handed back.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "dgettext", c_ptr[c_char], c_ptr[c_char], c_ptr[c_char]
        ](domainname, msgid)
    else:
        return msgid


def ngettext(
    msgid: c_ptr[c_char], msgid_plural: c_ptr[c_char], n: c_ulong
) -> c_ptr[c_char]:
    """GNU libc `ngettext` function.

    Reference:
        https://man7.org/linux/man-pages/man3/ngettext.3.html

    Description:
        Chooses between a message for one and a message for many by
        the number given, then looks for that one in the current
        domain. Without a translation the chosen message is handed
        back: one when the number is one, many otherwise.

    Args:
        msgid: The message for one.
        msgid_plural: The message for more than one.
        n: The number that chooses.

    Returns:
        The translated message, or the one chosen by `n`.

    Notes:
        This is a GNU word: where the C library has no symbol behind
        it, the message chosen by `n` is the one handed back.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "ngettext", c_ptr[c_char], c_ptr[c_char], c_ptr[c_char], c_ulong
        ](msgid, msgid_plural, n)
    else:
        return msgid if n == 1 else msgid_plural


def textdomain(domainname: c_ptr[c_char]) -> c_ptr[c_char]:
    """GNU libc `textdomain` function.

    Reference:
        https://man7.org/linux/man-pages/man3/textdomain.3.html

    Description:
        Sets the domain `gettext` asks in, and hands back the one
        that stood there before. A null name asks without setting.

    Args:
        domainname: The domain to stand in future askings, or null
            to leave the standing one alone.

    Returns:
        The domain that stood before the asking.

    Notes:
        This is a GNU word: where the C library has no symbol behind
        it, nothing is handed back.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["textdomain", c_ptr[c_char], c_ptr[c_char]](
            domainname
        )
    else:
        return null_ptr[c_char]()


def bindtextdomain(
    domainname: c_ptr[c_char], dirname: c_ptr[c_char]
) -> c_ptr[c_char]:
    """GNU libc `bindtextdomain` function.

    Reference:
        https://man7.org/linux/man-pages/man3/bindtextdomain.3.html

    Description:
        Says where the translations of a domain are to be looked
        for, and hands back the directory just named. The naming
        lasts for the rest of the program.

    Args:
        domainname: The domain whose translations are looked for.
        dirname: The directory they are looked for in.

    Returns:
        The directory that was named, or null on error.

    Notes:
        This is a GNU word: where the C library has no symbol behind
        it, nothing is handed back.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "bindtextdomain", c_ptr[c_char], c_ptr[c_char], c_ptr[c_char]
        ](domainname, dirname)
    else:
        return null_ptr[c_char]()


def dcgettext(
    domainname: c_ptr[c_char], msgid: c_ptr[c_char], category: c_int
) -> c_ptr[c_char]:
    """GNU libc `dcgettext` function.

    Reference:
        https://man7.org/linux/man-pages/man3/dcgettext.3.html

    Description:
        The same asking as `dgettext`, with the category the message
        belongs to named as well.

    Args:
        domainname: The domain to ask in.
        msgid: The message to look for.
        category: The category of the message, such as `LC_MESSAGES`.

    Returns:
        The translated message, or the one asked for.

    Notes:
        This is a GNU word: where the C library has no symbol behind
        it, the word asked for is the one handed back.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "dcgettext", c_ptr[c_char], c_ptr[c_char], c_ptr[c_char], c_int
        ](domainname, msgid, category)
    else:
        return msgid


def dngettext(
    domainname: c_ptr[c_char],
    msgid: c_ptr[c_char],
    msgid_plural: c_ptr[c_char],
    n: c_ulong,
) -> c_ptr[c_char]:
    """GNU libc `dngettext` function.

    Reference:
        https://man7.org/linux/man-pages/man3/dngettext.3.html

    Description:
        Chooses between a message for one and a message for many by
        the number given, and looks for that one in a domain named
        by the caller.

    Args:
        domainname: The domain to ask in.
        msgid: The message for one.
        msgid_plural: The message for more than one.
        n: The number that chooses.

    Returns:
        The translated message, or the one chosen by `n`.

    Notes:
        This is a GNU word: where the C library has no symbol behind
        it, the message chosen by `n` is the one handed back.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "dngettext",
            c_ptr[c_char],
            c_ptr[c_char],
            c_ptr[c_char],
            c_ptr[c_char],
            c_ulong,
        ](domainname, msgid, msgid_plural, n)
    else:
        return msgid if n == 1 else msgid_plural


def dcngettext(
    domainname: c_ptr[c_char],
    msgid: c_ptr[c_char],
    msgid_plural: c_ptr[c_char],
    n: c_ulong,
    category: c_int,
) -> c_ptr[c_char]:
    """GNU libc `dcngettext` function.

    Reference:
        https://man7.org/linux/man-pages/man3/dcngettext.3.html

    Description:
        Chooses between a message for one and a message for many by
        the number given, and looks for that one in a named domain
        and category.

    Args:
        domainname: The domain to ask in.
        msgid: The message for one.
        msgid_plural: The message for more than one.
        n: The number that chooses.
        category: The category of the message, such as `LC_MESSAGES`.

    Returns:
        The translated message, or the one chosen by `n`.

    Notes:
        This is a GNU word: where the C library has no symbol behind
        it, the message chosen by `n` is the one handed back.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "dcngettext",
            c_ptr[c_char],
            c_ptr[c_char],
            c_ptr[c_char],
            c_ptr[c_char],
            c_ulong,
            c_int,
        ](domainname, msgid, msgid_plural, n, category)
    else:
        return msgid if n == 1 else msgid_plural


def bind_textdomain_codeset(
    domainname: c_ptr[c_char], codeset: c_ptr[c_char]
) -> c_ptr[c_char]:
    """GNU libc `bind_textdomain_codeset` function.

    Reference:
        https://man7.org/linux/man-pages/man3/bind_textdomain_codeset.3.html

    Description:
        Says which character encoding the messages of a domain are
        handed back in, and hands back the encoding just named. A
        null encoding asks without setting.

    Args:
        domainname: The domain whose messages are encoded.
        codeset: The encoding they are handed back in, or null to
            ask what the standing one is.

    Returns:
        The encoding that was named, or the standing one when the
        asking named none, or null when there is none.

    Notes:
        This is a GNU word: where the C library has no symbol behind
        it, nothing is handed back.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "bind_textdomain_codeset",
            c_ptr[c_char],
            c_ptr[c_char],
            c_ptr[c_char],
        ](domainname, codeset)
    else:
        return null_ptr[c_char]()
