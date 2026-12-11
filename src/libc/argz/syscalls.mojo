# -----------------------------------
# author: llango
# email: rontomai@gmail.com
# github: github.com/llango
# ----------------------------------
# GNU libc <argz.h>, the strings held in one room.
#
# An argz is a room of strings laid end to end, each ending where the
# next begins: what a list of words looks like when it is carried as
# one buffer and a length. The words here make such a room out of a
# string with a separator in it, count what is in one, and put the
# separators back. Darwin's library has none of them.
from std.ffi import external_call
from std.sys import CompilationTarget

from libc.constant import c_char, c_int, c_ptr, c_size_t
from libc.utils import null_ptr


def argz_create_sep(
    string: c_ptr[c_char],
    sep: c_int,
    argz: c_ptr[c_ptr[c_char]],
    argz_len: c_ptr[c_size_t],
) -> c_int:
    """GNU libc `argz_create_sep` function.

    Reference:
        https://man7.org/linux/man-pages/man3/argz_create_sep.3.html

    Description:
        Makes an argz out of a string by cutting it where the
        separator stands: the pieces are laid end to end, each
        ending where the next begins, and the whole room is handed
        back through `argz` with its length through `argz_len`.

    Args:
        string: The string to cut, ended by a null.
        sep: The byte that cuts it.
        argz: Where the room is written, or where the room already
            there is written when it grows.
        argz_len: Where the length of the room is written.

    Returns:
        0 when the room was made, or the number of the failure.

    Notes:
        The room belongs to the caller from then on and is given
        back with `free`.

        This is a GNU word: where the C library has no symbol behind
        it, the asking is answered with a failure and nothing is
        written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "argz_create_sep",
            c_int,
            c_ptr[c_char],
            c_int,
            c_ptr[c_ptr[c_char]],
            c_ptr[c_size_t],
        ](string, sep, argz, argz_len)
    else:
        return c_int(12)


def argz_count(argz: c_ptr[c_char], argz_len: c_size_t) -> c_size_t:
    """GNU libc `argz_count` function.

    Reference:
        https://man7.org/linux/man-pages/man3/argz_count.3.html

    Description:
        How many strings an argz holds, which is how many ends of a
        string are in it.

    Args:
        argz: The room of strings.
        argz_len: The length of the room.

    Returns:
        The number of strings in it.

    Notes:
        This is a GNU word: where the C library has no symbol behind
        it, the asking is answered with nothing.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["argz_count", c_size_t, c_ptr[c_char], c_size_t](
            argz, argz_len
        )
    else:
        return c_size_t(0)


def argz_stringify(argz: c_ptr[c_char], argz_len: c_size_t, sep: c_int):
    """GNU libc `argz_stringify` function.

    Reference:
        https://man7.org/linux/man-pages/man3/argz_stringify.3.html

    Description:
        Puts a separator where each string in an argz ends, so that
        the room reads as one string again.

    Args:
        argz: The room of strings, changed in place.
        argz_len: The length of the room.
        sep: The byte put where each string ended.

    Notes:
        This is a GNU word: where the C library has no symbol behind
        it, the asking does nothing.
    """
    comptime if not CompilationTarget.is_macos():
        external_call[
            "argz_stringify", NoneType, c_ptr[c_char], c_size_t, c_int
        ](argz, argz_len, sep)
    else:
        _ = null_ptr[c_char]()


def argz_create(
    argv: c_ptr[c_ptr[c_char]],
    argz: c_ptr[c_ptr[c_char]],
    argz_len: c_ptr[c_size_t],
) -> c_int:
    """GNU libc `argz_create` function.

    Reference:
        https://man7.org/linux/man-pages/man3/argz_create.3.html

    Description:
        Makes an argz out of an array of pointers to strings that
        ends with a null pointer. The strings are laid end to end in
        a room the library makes, and the room and its length are
        handed back through `argz` and `argz_len`.

    Args:
        argv: The array of pointers to strings, ended by a null
            pointer.
        argz: Where the room is written.
        argz_len: Where the length of the room is written.

    Returns:
        0 when the room was made, or the number of the failure.

    Notes:
        The room belongs to the caller from then on and is given
        back with `free`.

        This is a GNU word: where the C library has no symbol behind
        it, the asking is answered with a failure and nothing is
        written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "argz_create",
            c_int,
            c_ptr[c_ptr[c_char]],
            c_ptr[c_ptr[c_char]],
            c_ptr[c_size_t],
        ](argv, argz, argz_len)
    else:
        return c_int(12)


def argz_extract(
    argz: c_ptr[c_char], argz_len: c_size_t, argv: c_ptr[c_ptr[c_char]]
):
    """GNU libc `argz_extract` function.

    Reference:
        https://man7.org/linux/man-pages/man3/argz_extract.3.html

    Description:
        Writes a pointer to each string in an argz into an array the
        caller owns, and ends the array with a null pointer. The room
        itself is not changed.

    Args:
        argz: The room of strings.
        argz_len: The length of the room.
        argv: The array the pointers are written into, which has to
            have room for one more pointer than there are strings.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/argz_extract.3.html).
        Fn signature: `void argz_extract(const char *argz, size_t
        len, char **argv)`.

        This is a GNU word: where the C library has no symbol behind
        it, the asking writes nothing.
    """
    comptime if not CompilationTarget.is_macos():
        external_call[
            "argz_extract",
            NoneType,
            c_ptr[c_char],
            c_size_t,
            c_ptr[c_ptr[c_char]],
        ](argz, argz_len, argv)
    else:
        _ = null_ptr[c_char]()


def argz_add(
    argz: c_ptr[c_ptr[c_char]], argz_len: c_ptr[c_size_t], string: c_ptr[c_char]
) -> c_int:
    """GNU libc `argz_add` function.

    Reference:
        https://man7.org/linux/man-pages/man3/argz_add.3.html

    Description:
        Puts one string at the end of an argz room, growing the room
        where it stands. The room and its length are handed back
        through `argz` and `argz_len`.

    Args:
        argz: Where the room is, and where a grown room is written.
        argz_len: Where the length of the room is written.
        string: The string to put at the end, ended by a null.

    Returns:
        0 when the string was put in, or the number of the failure.

    Notes:
        The room belongs to the caller from then on and is given
        back with `free`.

        This is a GNU word: where the C library has no symbol behind
        it, the asking is answered with a failure and nothing is
        written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "argz_add",
            c_int,
            c_ptr[c_ptr[c_char]],
            c_ptr[c_size_t],
            c_ptr[c_char],
        ](argz, argz_len, string)
    else:
        return c_int(12)


def argz_append(
    argz: c_ptr[c_ptr[c_char]],
    argz_len: c_ptr[c_size_t],
    buf: c_ptr[c_char],
    buf_len: c_size_t,
) -> c_int:
    """GNU libc `argz_append` function.

    Reference:
        https://man7.org/linux/man-pages/man3/argz_append.3.html

    Description:
        Puts a whole argz room at the end of another, growing the
        room where it stands. The strings in the room handed over
        keep their order.

    Args:
        argz: Where the room is, and where a grown room is written.
        argz_len: Where the length of the room is written.
        buf: The room whose strings are put at the end.
        buf_len: The length of that room.

    Returns:
        0 when the strings were put in, or the number of the
        failure.

    Notes:
        The room belongs to the caller from then on and is given
        back with `free`.

        This is a GNU word: where the C library has no symbol behind
        it, the asking is answered with a failure and nothing is
        written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "argz_append",
            c_int,
            c_ptr[c_ptr[c_char]],
            c_ptr[c_size_t],
            c_ptr[c_char],
            c_size_t,
        ](argz, argz_len, buf, buf_len)
    else:
        return c_int(12)


def argz_next(
    argz: c_ptr[c_char], argz_len: c_size_t, entry: c_ptr[c_char]
) -> c_ptr[c_char]:
    """GNU libc `argz_next` function.

    Reference:
        https://man7.org/linux/man-pages/man3/argz_next.3.html

    Description:
        The string in an argz room after the one given, or the first
        string when the one given is nothing. When the one given is
        the last, the asking is answered with nothing.

    Args:
        argz: The room of strings.
        argz_len: The length of the room.
        entry: The string to start after, or nothing to start at the
            first one.

    Returns:
        A pointer into the room at the next string, or nothing when
        there is none.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/argz_next.3.html).
        Fn signature: `char *argz_next(const char *argz, size_t
        argz_len, const char *entry)`.

        This is a GNU word: where the C library has no symbol behind
        it, the asking is answered with nothing.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "argz_next",
            c_ptr[c_char],
            c_ptr[c_char],
            c_size_t,
            c_ptr[c_char],
        ](argz, argz_len, entry)
    else:
        return null_ptr[c_char]()


def argz_delete(
    argz: c_ptr[c_ptr[c_char]], argz_len: c_ptr[c_size_t], entry: c_ptr[c_char]
):
    """GNU libc `argz_delete` function.

    Reference:
        https://man7.org/linux/man-pages/man3/argz_delete.3.html

    Description:
        Takes one string out of an argz room, the one the pointer
        given stands at. The room is shrunk where it stands.

    Args:
        argz: Where the room is, and where a shrunk room is written.
        argz_len: Where the length of the room is written.
        entry: A pointer into the room at the string to take out.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/argz_delete.3.html).
        Fn signature: `void argz_delete(char **argz, size_t
        *argz_len, char *entry)`.

        This is a GNU word: where the C library has no symbol behind
        it, the asking does nothing.
    """
    comptime if not CompilationTarget.is_macos():
        external_call[
            "argz_delete",
            NoneType,
            c_ptr[c_ptr[c_char]],
            c_ptr[c_size_t],
            c_ptr[c_char],
        ](argz, argz_len, entry)
    else:
        _ = null_ptr[c_char]()


def argz_insert(
    argz: c_ptr[c_ptr[c_char]],
    argz_len: c_ptr[c_size_t],
    before: c_ptr[c_char],
    entry: c_ptr[c_char],
) -> c_int:
    """GNU libc `argz_insert` function.

    Reference:
        https://man7.org/linux/man-pages/man3/argz_insert.3.html

    Description:
        Puts one string into an argz room just before the string the
        pointer given stands at, growing the room where it stands.
        When that pointer is nothing, the string goes at the end.

    Args:
        argz: Where the room is, and where a grown room is written.
        argz_len: Where the length of the room is written.
        before: A pointer into the room at the string to go before,
            or nothing to go at the end.
        entry: The string to put in, ended by a null.

    Returns:
        0 when the string was put in, or the number of the failure.

    Notes:
        The room belongs to the caller from then on and is given
        back with `free`.

        This is a GNU word: where the C library has no symbol behind
        it, the asking is answered with a failure and nothing is
        written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "argz_insert",
            c_int,
            c_ptr[c_ptr[c_char]],
            c_ptr[c_size_t],
            c_ptr[c_char],
            c_ptr[c_char],
        ](argz, argz_len, before, entry)
    else:
        return c_int(12)


def argz_replace(
    argz: c_ptr[c_ptr[c_char]],
    argz_len: c_ptr[c_size_t],
    string: c_ptr[c_char],
    with_: c_ptr[c_char],
    replace_count: c_ptr[UInt32],
) -> c_int:
    """GNU libc `argz_replace` function.

    Reference:
        https://man7.org/linux/man-pages/man3/argz_replace.3.html

    Description:
        Puts one string in the place of another everywhere in an
        argz room, growing or shrinking the room where it stands,
        and writes how many were put in.

    Args:
        argz: Where the room is, and where a changed room is written.
        argz_len: Where the length of the room is written.
        string: The string to be put out.
        with_: The string to put in its place.
        replace_count: Where the number of changes is written.

    Returns:
        0 when the changes were made, or the number of the failure.

    Notes:
        The room belongs to the caller from then on and is given
        back with `free`.

        This is a GNU word: where the C library has no symbol behind
        it, the asking is answered with a failure and nothing is
        written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "argz_replace",
            c_int,
            c_ptr[c_ptr[c_char]],
            c_ptr[c_size_t],
            c_ptr[c_char],
            c_ptr[c_char],
            c_ptr[UInt32],
        ](argz, argz_len, string, with_, replace_count)
    else:
        return c_int(12)


def argz_add_sep(
    argz: c_ptr[c_ptr[c_char]],
    argz_len: c_ptr[c_size_t],
    string: c_ptr[c_char],
    delim: c_int,
) -> c_int:
    """GNU libc `argz_add_sep` function.

    Reference:
        https://man7.org/linux/man-pages/man3/argz_add_sep.3.html

    Description:
        Cuts a string where the separator stands and puts every
        piece at the end of an argz room, growing the room where
        it stands. The room and its length are handed back through
        `argz` and `argz_len`.

    Args:
        argz: Where the room is, and where a grown room is written.
        argz_len: Where the length of the room is written.
        string: The string to cut, ended by a null.
        delim: The byte that cuts it.

    Returns:
        0 when the pieces were put in, or the number of the
        failure.

    Notes:
        The room belongs to the caller from then on and is given
        back with `free`.

        This is a GNU word: where the C library has no symbol behind
        it, the asking is answered with a failure and nothing is
        written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "argz_add_sep",
            c_int,
            c_ptr[c_ptr[c_char]],
            c_ptr[c_size_t],
            c_ptr[c_char],
            c_int,
        ](argz, argz_len, string, delim)
    else:
        return c_int(12)
