# -----------------------------------
# author: llango
# email: rontomai@gmail.com
# github: github.com/llango
# ----------------------------------
from std.ffi import external_call
from libc.constant import *
from libc.locale import locale_t
from std.sys import CompilationTarget
from libc.constant import c_int


@inline(.nodebug)
def islower(c: Int32) -> Int32:
    """Libc POSIX `islower` function.

    Args:
        c: The character to ask about. It has to be either what an `unsigned
            char` holds or `EOF`: anything else, a negative number in
            particular, is not something C promises to answer for.

    Returns:
        Not 0 when it is a lower-case letter in the locale this thread is using,
            and 0 when it is not. It is 1 on some systems and other numbers on
            others, so ask whether it is 0 and not whether it is 1.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/islower.3.html).
        Fn signature: `int islower(int c)`.
    """
    return external_call["islower", Int32, Int32](c)


@inline(.nodebug)
def islower_l(c: Int32, loc: locale_t) -> Int32:
    """Libc POSIX `islower_l` function.

    Args:
        c: The character to ask about. It has to be either what an `unsigned
            char` holds or `EOF`: anything else, a negative number in
            particular, is not something C promises to answer for.
        loc: The locale to answer for, rather than the one the thread is in. It
            is a `locale_t` from `newlocale`; `uselocale` is how the thread's
            own is changed.

    Returns:
        Not 0 when it is a lower-case letter in `loc`, and 0 when it is not. It
            is 1 on some systems and other numbers on others, so ask whether it
            is 0 and not whether it is 1.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/islower_l.3.html).
        Fn signature: `int islower_l(int c, locale_t loc)`.
    """
    return external_call["islower_l", Int32, Int32, locale_t](c, loc)


@inline(.nodebug)
def isupper(c: Int32) -> Int32:
    """Libc POSIX `isupper` function.

    Args:
        c: The character to ask about. It has to be either what an `unsigned
            char` holds or `EOF`: anything else, a negative number in
            particular, is not something C promises to answer for.

    Returns:
        Not 0 when it is an upper-case letter in the locale this thread is
            using, and 0 when it is not. It is 1 on some systems and other
            numbers on others, so ask whether it is 0 and not whether it is 1.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/isupper.3.html).
        Fn signature: `int isupper(int c)`.
    """
    return external_call["isupper", Int32, Int32](c)


@inline(.nodebug)
def isupper_l(c: Int32, loc: locale_t) -> Int32:
    """Libc POSIX `isupper_l` function.

    Args:
        c: The character to ask about. It has to be either what an `unsigned
            char` holds or `EOF`: anything else, a negative number in
            particular, is not something C promises to answer for.
        loc: The locale to answer for, rather than the one the thread is in. It
            is a `locale_t` from `newlocale`; `uselocale` is how the thread's
            own is changed.

    Returns:
        Not 0 when it is an upper-case letter in `loc`, and 0 when it is not. It
            is 1 on some systems and other numbers on others, so ask whether it
            is 0 and not whether it is 1.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/isupper_l.3.html).
        Fn signature: `int isupper_l(int c, locale_t loc)`.
    """
    return external_call["isupper_l", Int32, Int32, locale_t](c, loc)


@inline(.nodebug)
def isalpha(c: Int32) -> Int32:
    """Libc POSIX `isalpha` function.

    Args:
        c: The character to ask about. It has to be either what an `unsigned
            char` holds or `EOF`: anything else, a negative number in
            particular, is not something C promises to answer for.

    Returns:
        Not 0 when it is a letter in the locale this thread is using, and 0 when
            it is not. It is 1 on some systems and other numbers on others, so
            ask whether it is 0 and not whether it is 1.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/isalpha.3.html).
        Fn signature: `int isalpha(int c)`.
    """
    return external_call["isalpha", Int32, Int32](c)


def isalpha_l(c: Int32, loc: locale_t) -> Int32:
    """Libc POSIX `isalpha_l` function.

    Args:
        c: The character to ask about. It has to be either what an `unsigned
            char` holds or `EOF`: anything else, a negative number in
            particular, is not something C promises to answer for.
        loc: The locale to answer for, rather than the one the thread is in. It
            is a `locale_t` from `newlocale`; `uselocale` is how the thread's
            own is changed.

    Returns:
        Not 0 when it is a letter in `loc`, and 0 when it is not. It is 1 on
            some systems and other numbers on others, so ask whether it is 0
            and not whether it is 1.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/isalpha.3.html).
        Fn signature: `int isalpha_l(int c, locale_t loc)`.
    """
    return external_call["isalpha_l", Int32, Int32, locale_t](c, loc)


@inline(.nodebug)
def isdigit(c: Int32) -> Int32:
    """Libc POSIX `isdigit` function.

    Args:
        c: The character to ask about. It has to be either what an `unsigned
            char` holds or `EOF`: anything else, a negative number in
            particular, is not something C promises to answer for.

    Returns:
        Not 0 when it is a decimal digit, which is to say one of 0 to 9 and not
            the other digits other locales write in the locale this thread is
            using, and 0 when it is not. It is 1 on some systems and other
            numbers on others, so ask whether it is 0 and not whether it is 1.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/isdigit.3.html).
        Fn signature: `int isdigit(int c)`.
    """
    return external_call["isdigit", Int32, Int32](c)


@inline(.nodebug)
def isdigit_l(c: Int32, loc: locale_t) -> Int32:
    """Libc POSIX `isdigit_l` function.

    Args:
        c: The character to ask about. It has to be either what an `unsigned
            char` holds or `EOF`: anything else, a negative number in
            particular, is not something C promises to answer for.
        loc: The locale to answer for, rather than the one the thread is in. It
            is a `locale_t` from `newlocale`; `uselocale` is how the thread's
            own is changed.

    Returns:
        Not 0 when it is a decimal digit, which is to say one of 0 to 9 and not
            the other digits other locales write in `loc`, and 0 when it is not.
            It is 1 on some systems and other numbers on others, so ask whether
            it is 0 and not whether it is 1.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/isdigit_l.3.html).
        Fn signature: `int isdigit_l(int c, locale_t loc)`.
    """
    return external_call["isdigit_l", Int32, Int32, locale_t](c, loc)


@inline(.nodebug)
def isalnum(c: Int32) -> Int32:
    """Libc POSIX `isalnum` function.

    Args:
        c: The character to ask about. It has to be either what an `unsigned
            char` holds or `EOF`: anything else, a negative number in
            particular, is not something C promises to answer for.

    Returns:
        Not 0 when it is a letter or a digit in the locale this thread is using,
            and 0 when it is not. It is 1 on some systems and other numbers on
            others, so ask whether it is 0 and not whether it is 1.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/isalnum.3.html).
        Fn signature: `int isalnum(int c)`.
    """
    return external_call["isalnum", Int32, Int32](c)


@inline(.nodebug)
def isalnum_l(c: Int32, loc: locale_t) -> Int32:
    """Libc POSIX `isalnum_l` function.

    Args:
        c: The character to ask about. It has to be either what an `unsigned
            char` holds or `EOF`: anything else, a negative number in
            particular, is not something C promises to answer for.
        loc: The locale to answer for, rather than the one the thread is in. It
            is a `locale_t` from `newlocale`; `uselocale` is how the thread's
            own is changed.

    Returns:
        Not 0 when it is a letter or a digit in `loc`, and 0 when it is not. It
            is 1 on some systems and other numbers on others, so ask whether it
            is 0 and not whether it is 1.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/isalnum_l.3.html).
        Fn signature: `int isalnum_l(int c, locale_t loc)`.
    """
    return external_call["isalnum_l", Int32, Int32, locale_t](c, loc)


@inline(.nodebug)
def isxdigit(c: Int32) -> Int32:
    """Libc POSIX `isxdigit` function.

    Args:
        c: The character to ask about. It has to be either what an `unsigned
            char` holds or `EOF`: anything else, a negative number in
            particular, is not something C promises to answer for.

    Returns:
        Not 0 when it is a digit of hexadecimal, so 0 to 9, a to f or A to F in
            the locale this thread is using, and 0 when it is not. It is 1 on
            some systems and other numbers on others, so ask whether it is 0 and
            not whether it is 1.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/isxdigit.3.html).
        Fn signature: `int isxdigit(int c)`.
    """
    return external_call["isxdigit", Int32, Int32](c)


@inline(.nodebug)
def isxdigit_l(c: Int32, loc: locale_t) -> Int32:
    """Libc POSIX `isxdigit_l` function.

    Args:
        c: The character to ask about. It has to be either what an `unsigned
            char` holds or `EOF`: anything else, a negative number in
            particular, is not something C promises to answer for.
        loc: The locale to answer for, rather than the one the thread is in. It
            is a `locale_t` from `newlocale`; `uselocale` is how the thread's
            own is changed.

    Returns:
        Not 0 when it is a digit of hexadecimal, so 0 to 9, a to f or A to F in
            `loc`, and 0 when it is not. It is 1 on some systems and other
            numbers on others, so ask whether it is 0 and not whether it is 1.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/isxdigit_l.3.html).
        Fn signature: `int isxdigit_l(int c, locale_t loc)`.
    """
    return external_call["isxdigit_l", Int32, Int32, locale_t](c, loc)


@inline(.nodebug)
def isspace(c: Int32) -> Int32:
    """Libc POSIX `isspace` function.

    Args:
        c: The character to ask about. It has to be either what an `unsigned
            char` holds or `EOF`: anything else, a negative number in
            particular, is not something C promises to answer for.

    Returns:
        Not 0 when it is white space: a space, a tab, a newline, a carriage
            return, a form feed or a vertical tab in the locale this thread is
            using, and 0 when it is not. It is 1 on some systems and other
            numbers on others, so ask whether it is 0 and not whether it is 1.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/isspace.3.html).
        Fn signature: `int isspace(int c)`.
    """
    return external_call["isspace", Int32, Int32](c)


def isspace_l(c: Int32, loc: locale_t) -> Int32:
    """Libc POSIX `isspace_l` function.

    Args:
        c: The character to ask about. It has to be either what an `unsigned
            char` holds or `EOF`: anything else, a negative number in
            particular, is not something C promises to answer for.
        loc: The locale to answer for, rather than the one the thread is in. It
            is a `locale_t` from `newlocale`; `uselocale` is how the thread's
            own is changed.

    Returns:
        Not 0 when it is white space in `loc`: a space, a tab, a newline, a
            carriage return, a form feed or a vertical tab; and 0 when it is
            not. It is 1 on some systems and other numbers on others, so ask
            whether it is 0 and not whether it is 1.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/isspace.3.html).
        Fn signature: `int isspace_l(int c, locale_t loc)`.
    """
    return external_call["isspace_l", Int32, Int32, locale_t](c, loc)


@inline(.nodebug)
def isblank(c: Int32) -> Int32:
    """Libc POSIX `isblank` function.

    Args:
        c: The character to ask about. It has to be either what an `unsigned
            char` holds or `EOF`: anything else, a negative number in
            particular, is not something C promises to answer for.

    Returns:
        Not 0 when it is a blank, which is a space or a tab and nothing else in
            the locale this thread is using, and 0 when it is not. It is 1 on
            some systems and other numbers on others, so ask whether it is 0 and
            not whether it is 1.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/isblank.3.html).
        Fn signature: `int isblank(int c)`.
    """
    return external_call["isblank", Int32, Int32](c)


@inline(.nodebug)
def isblank_l(c: Int32, loc: locale_t) -> Int32:
    """Libc POSIX `isblank_l` function.

    Args:
        c: The character to ask about. It has to be either what an `unsigned
            char` holds or `EOF`: anything else, a negative number in
            particular, is not something C promises to answer for.
        loc: The locale to answer for, rather than the one the thread is in. It
            is a `locale_t` from `newlocale`; `uselocale` is how the thread's
            own is changed.

    Returns:
        Not 0 when it is a blank, which is a space or a tab and nothing else in
            `loc`, and 0 when it is not. It is 1 on some systems and other
            numbers on others, so ask whether it is 0 and not whether it is 1.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/isblank_l.3.html).
        Fn signature: `int isblank_l(int c, locale_t loc)`.
    """
    return external_call["isblank_l", Int32, Int32, locale_t](c, loc)


@inline(.nodebug)
def iscntrl(c: Int32) -> Int32:
    """Libc POSIX `iscntrl` function.

    Args:
        c: The character to ask about. It has to be either what an `unsigned
            char` holds or `EOF`: anything else, a negative number in
            particular, is not something C promises to answer for.

    Returns:
        Not 0 when it is a control character in the locale this thread is using,
            and 0 when it is not. It is 1 on some systems and other numbers on
            others, so ask whether it is 0 and not whether it is 1.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/iscntrl.3.html).
        Fn signature: `int iscntrl(int c)`.
    """
    return external_call["iscntrl", Int32, Int32](c)


@inline(.nodebug)
def iscntrl_l(c: Int32, loc: locale_t) -> Int32:
    """Libc POSIX `iscntrl_l` function.

    Args:
        c: The character to ask about. It has to be either what an `unsigned
            char` holds or `EOF`: anything else, a negative number in
            particular, is not something C promises to answer for.
        loc: The locale to answer for, rather than the one the thread is in. It
            is a `locale_t` from `newlocale`; `uselocale` is how the thread's
            own is changed.

    Returns:
        Not 0 when it is a control character in `loc`, and 0 when it is not. It
            is 1 on some systems and other numbers on others, so ask whether it
            is 0 and not whether it is 1.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/iscntrl_l.3.html).
        Fn signature: `int iscntrl_l(int c, locale_t loc)`.
    """
    return external_call["iscntrl_l", Int32, Int32, locale_t](c, loc)


@inline(.nodebug)
def isgraph(c: Int32) -> Int32:
    """Libc POSIX `isgraph` function.

    Args:
        c: The character to ask about. It has to be either what an `unsigned
            char` holds or `EOF`: anything else, a negative number in
            particular, is not something C promises to answer for.

    Returns:
        Not 0 when it is a character that prints and is not a space in the
            locale this thread is using, and 0 when it is not. It is 1 on some
            systems and other numbers on others, so ask whether it is 0 and not
            whether it is 1.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/isgraph.3.html).
        Fn signature: `int isgraph(int c)`.
    """
    return external_call["isgraph", Int32, Int32](c)


@inline(.nodebug)
def isgraph_l(c: Int32, loc: locale_t) -> Int32:
    """Libc POSIX `isgraph_l` function.

    Args:
        c: The character to ask about. It has to be either what an `unsigned
            char` holds or `EOF`: anything else, a negative number in
            particular, is not something C promises to answer for.
        loc: The locale to answer for, rather than the one the thread is in. It
            is a `locale_t` from `newlocale`; `uselocale` is how the thread's
            own is changed.

    Returns:
        Not 0 when it is a character that prints and is not a space in `loc`,
            and 0 when it is not. It is 1 on some systems and other numbers on
            others, so ask whether it is 0 and not whether it is 1.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/isgraph_l.3.html).
        Fn signature: `int isgraph_l(int c, locale_t loc)`.
    """
    return external_call["isgraph_l", Int32, Int32, locale_t](c, loc)


@inline(.nodebug)
def isascii(c: Int32) -> Int32:
    """Libc POSIX `isascii` function.

    Args:
        c: The character to ask about. It has to be either what an `unsigned
            char` holds or `EOF`: anything else, a negative number in
            particular, is not something C promises to answer for.

    Returns:
        Not 0 when it is an ASCII character, which is one below 128 in the
            locale this thread is using, and 0 when it is not. It is 1 on some
            systems and other numbers on others, so ask whether it is 0 and not
            whether it is 1.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/isascii.3.html).
        Fn signature: `int isascii(int c)`.
    """
    return external_call["isascii", Int32, Int32](c)


# `isascii_l` is not here, and it is not the usual platform difference: glibc
# spells it as a macro over `__isascii_l`, which is itself a macro over
# `__isascii`, so there is no symbol to call, and Darwin's `xlocale/_ctype.h`
# does not have the name at all. A binding compiled on both and linked on
# neither. `isascii` is the one that is there on both, and it is above.


@inline(.nodebug)
def isprint(c: Int32) -> Int32:
    """Libc POSIX `isprint` function.

    Args:
        c: The character to ask about. It has to be either what an `unsigned
            char` holds or `EOF`: anything else, a negative number in
            particular, is not something C promises to answer for.

    Returns:
        Not 0 when it is a character that prints, the space included in the
            locale this thread is using, and 0 when it is not. It is 1 on some
            systems and other numbers on others, so ask whether it is 0 and not
            whether it is 1.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/isprint.3.html).
        Fn signature: `int isprint(int c)`.
    """
    return external_call["isprint", Int32, Int32](c)


@inline(.nodebug)
def isprint_l(c: Int32, loc: locale_t) -> Int32:
    """Libc POSIX `isprint_l` function.

    Args:
        c: The character to ask about. It has to be either what an `unsigned
            char` holds or `EOF`: anything else, a negative number in
            particular, is not something C promises to answer for.
        loc: The locale to answer for, rather than the one the thread is in. It
            is a `locale_t` from `newlocale`; `uselocale` is how the thread's
            own is changed.

    Returns:
        Not 0 when it is a character that prints, the space included in `loc`,
            and 0 when it is not. It is 1 on some systems and other numbers on
            others, so ask whether it is 0 and not whether it is 1.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/isprint_l.3.html).
        Fn signature: `int isprint_l(int c, locale_t loc)`.
    """
    return external_call["isprint_l", Int32, Int32, locale_t](c, loc)


@inline(.nodebug)
def ispunct(c: Int32) -> Int32:
    """Libc POSIX `ispunct` function.

    Args:
        c: The character to ask about. It has to be either what an `unsigned
            char` holds or `EOF`: anything else, a negative number in
            particular, is not something C promises to answer for.

    Returns:
        Not 0 when it is punctuation: it prints, is not a space, and is neither
            a letter nor a digit in the locale this thread is using, and 0 when
            it is not. It is 1 on some systems and other numbers on others, so
            ask whether it is 0 and not whether it is 1.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/ispunct.3.html).
        Fn signature: `int ispunct(int c)`.
    """
    return external_call["ispunct", Int32, Int32](c)


@inline(.nodebug)
def ispunct_l(c: Int32, loc: locale_t) -> Int32:
    """Libc POSIX `ispunct_l` function.

    Args:
        c: The character to ask about. It has to be either what an `unsigned
            char` holds or `EOF`: anything else, a negative number in
            particular, is not something C promises to answer for.
        loc: The locale to answer for, rather than the one the thread is in. It
            is a `locale_t` from `newlocale`; `uselocale` is how the thread's
            own is changed.

    Returns:
        Not 0 when it is punctuation: it prints, is not a space, and is neither
            a letter nor a digit in `loc`, and 0 when it is not. It is 1 on some
            systems and other numbers on others, so ask whether it is 0 and not
            whether it is 1.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/ispunct_l.3.html).
        Fn signature: `int ispunct_l(int c, locale_t loc)`.
    """
    return external_call["ispunct_l", Int32, Int32, locale_t](c, loc)


@inline(.nodebug)
def tolower(c: Int32) -> Int32:
    """Libc POSIX `tolower` function.

    Args:
        c: The character to convert, which has to be either what an `unsigned
            char` holds or `EOF`, for the reason the ones that only ask have.

    Returns:
        The lower case of it, or the same character back when there is no lower
            case of it, which is anything that is not an upper-case letter, in
            the locale this thread is using.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/tolower.3.html).
        Fn signature: `int tolower(int c)`.
    """
    return external_call["tolower", Int32, Int32](c)


@inline(.nodebug)
def tolower_l(c: Int32, loc: locale_t) -> Int32:
    """Libc POSIX `tolower_l` function.

    Args:
        c: The character to convert, which has to be either what an `unsigned
            char` holds or `EOF`, for the reason the ones that only ask have.
        loc: The locale to answer for, rather than the one the thread is in. It
            is a `locale_t` from `newlocale`; `uselocale` is how the thread's
            own is changed.

    Returns:
        The lower case of it, or the same character back when there is no lower
            case of it, which is anything that is not an upper-case letter, in
            `loc`.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/tolower_l.3.html).
        Fn signature: `int tolower_l(int c, locale_t loc)`.
    """
    return external_call["tolower_l", Int32, Int32, locale_t](c, loc)


@inline(.nodebug)
def toupper(c: Int32) -> Int32:
    """Libc POSIX `toupper` function.

    Args:
        c: The character to convert, which has to be either what an `unsigned
            char` holds or `EOF`, for the reason the ones that only ask have.

    Returns:
        The upper case of it, or the same character back when there is no upper
            case of it, which is anything that is not a lower-case letter, in
            the locale this thread is using.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/toupper.3.html).
        Fn signature: `int toupper(int c)`.
    """
    return external_call["toupper", Int32, Int32](c)


@inline(.nodebug)
def toupper_l(c: Int32, loc: locale_t) -> Int32:
    """Libc POSIX `toupper_l` function.

    Args:
        c: The character to convert, which has to be either what an `unsigned
            char` holds or `EOF`, for the reason the ones that only ask have.
        loc: The locale to answer for, rather than the one the thread is in. It
            is a `locale_t` from `newlocale`; `uselocale` is how the thread's
            own is changed.

    Returns:
        The upper case of it, or the same character back when there is no upper
            case of it, which is anything that is not a lower-case letter, in
            `loc`.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/toupper_l.3.html).
        Fn signature: `int toupper_l(int c, locale_t loc)`.
    """
    return external_call["toupper_l", Int32, Int32, locale_t](c, loc)


@inline(.nodebug)
def toascii(c: Int32) -> Int32:
    """Libc POSIX `toascii` function.

    Args:
        c: The value to take the low seven bits of, which wants to be
            either what an `unsigned char` holds or `EOF`, for the reason
            the ones that only ask have.

    Returns:
        `c` with everything above the seventh bit dropped, which is all
        it does: it does not ask whether the result is printable, or a
        control character, or anything at all, so 0 comes back as 0 and
        255 as 127, and a value that was already in the ASCII range comes
        back unchanged.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/toascii.3.html).
        Fn signature: `int toascii(int c)`.
    """
    return external_call["toascii", Int32, Int32](c)


def fast_tolower(p0: c_int) -> c_int:
    """Libc C function `_tolower`.

    Prototype:
        int _tolower(int)

    Description:
        Lowercases a byte with the C locale's fast conversion.

    Args:
        p0: The int C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["_tolower", c_int, c_int](p0)
    else:
        return Int32(-1)


def fast_toupper(p0: c_int) -> c_int:
    """Libc C function `_toupper`.

    Prototype:
        int _toupper(int)

    Description:
        Uppercases a byte with the C locale's fast conversion.

    Args:
        p0: The int C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["_toupper", c_int, c_int](p0)
    else:
        return Int32(-1)


def isctype(p0: c_int, p1: c_int) -> c_int:
    """Libc C function `isctype`.

    Prototype:
        int isctype(int, int)

    Description:
        Tests a character against the bit mask of a character class.

    Args:
        p0: The int C takes.
        p1: The int C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["isctype", c_int, c_int, c_int](p0, p1)
    else:
        return Int32(-1)
