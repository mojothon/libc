# -----------------------------------
# author: llango
# email: rontomai@gmail.com
# github: github.com/llango
# ----------------------------------
# GNU libc <envz.h>, the names and values held in an argz room.
#
# An environment room is an argz whose strings are name=value
# entries. The two words here find an entry by its name, and the
# value inside that entry. Neither changes the room. Darwin's
# library has none of them.
from std.ffi import external_call
from std.sys import CompilationTarget

from libc.constant import c_char, c_int, c_ptr, c_size_t
from libc.utils import null_ptr


def envz_entry(
    envz: c_ptr[c_char], envz_len: c_size_t, name: c_ptr[c_char]
) -> c_ptr[c_char]:
    """GNU libc `envz_entry` function.

    Reference:
        https://man7.org/linux/man-pages/man3/envz.3.html

    Description:
        The whole entry in an environment room whose name is the
        one asked for, including the name and the equals sign.

    Args:
        envz: The room of name=value strings.
        envz_len: The length of the room.
        name: The name to look for.

    Returns:
        A pointer into the room at the entry, or nothing when the
        name is not there.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/envz.3.html).
        Fn signature: `char *envz_entry(const char *envz, size_t
        envz_len, const char *name)`.

        This is a GNU word: where the C library has no symbol behind
        it, the asking is answered with nothing.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "envz_entry", c_ptr[c_char], c_ptr[c_char], c_size_t, c_ptr[c_char]
        ](envz, envz_len, name)
    else:
        return null_ptr[c_char]()


def envz_get(
    envz: c_ptr[c_char], envz_len: c_size_t, name: c_ptr[c_char]
) -> c_ptr[c_char]:
    """GNU libc `envz_get` function.

    Reference:
        https://man7.org/linux/man-pages/man3/envz.3.html

    Description:
        The value inside the entry in an environment room whose name
        is the one asked for: what stands after the equals sign.

    Args:
        envz: The room of name=value strings.
        envz_len: The length of the room.
        name: The name to look for.

    Returns:
        A pointer into the room at the value, or nothing when the
        name is not there.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/envz.3.html).
        Fn signature: `char *envz_get(const char *envz, size_t
        envz_len, const char *name)`.

        This is a GNU word: where the C library has no symbol behind
        it, the asking is answered with nothing.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "envz_get", c_ptr[c_char], c_ptr[c_char], c_size_t, c_ptr[c_char]
        ](envz, envz_len, name)
    else:
        return null_ptr[c_char]()


def envz_add(
    envz: c_ptr[c_ptr[c_char]],
    envz_len: c_ptr[c_size_t],
    name: c_ptr[c_char],
    value: c_ptr[c_char],
) -> c_int:
    """GNU libc `envz_add` function.

    Reference:
        https://man7.org/linux/man-pages/man3/envz.3.html

    Description:
        Puts a name and its value into an environment room, taking
        out any entry that already has that name first. The room may
        grow, so it is handed back through `envz` with its new length
        through `envz_len`.

    Args:
        envz: Where the room is, and where a grown room is written.
        envz_len: Where the length of the room is written.
        name: The name to put in.
        value: The value to put with it.

    Returns:
        0 when the entry was put in, or the number of the failure.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/envz.3.html).
        Fn signature: `error_t envz_add(char **envz, size_t
        *envz_len, const char *name, const char *value)`.

        The room belongs to the caller from then on and is given
        back with `free`. This is a GNU word: where the C library has
        no symbol behind it, the asking is answered with a failure
        and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "envz_add",
            c_int,
            c_ptr[c_ptr[c_char]],
            c_ptr[c_size_t],
            c_ptr[c_char],
            c_ptr[c_char],
        ](envz, envz_len, name, value)
    else:
        return c_int(12)


def envz_remove(
    envz: c_ptr[c_ptr[c_char]],
    envz_len: c_ptr[c_size_t],
    name: c_ptr[c_char],
):
    """GNU libc `envz_remove` function.

    Reference:
        https://man7.org/linux/man-pages/man3/envz.3.html

    Description:
        Takes the entry with a name out of an environment room,
        shrinking the room where it stood.

    Args:
        envz: Where the room is, and where a shrunk room is written.
        envz_len: Where the length of the room is written.
        name: The name whose entry is taken out.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/envz.3.html).
        Fn signature: `void envz_remove(char **envz, size_t
        *envz_len, const char *name)`.

        This is a GNU word: where the C library has no symbol behind
        it, the asking does nothing.
    """
    comptime if not CompilationTarget.is_macos():
        external_call[
            "envz_remove",
            NoneType,
            c_ptr[c_ptr[c_char]],
            c_ptr[c_size_t],
            c_ptr[c_char],
        ](envz, envz_len, name)
    else:
        _ = null_ptr[c_char]()


def envz_merge(
    envz: c_ptr[c_ptr[c_char]],
    envz_len: c_ptr[c_size_t],
    envz2: c_ptr[c_char],
    envz2_len: c_size_t,
    override: c_int,
) -> c_int:
    """GNU libc `envz_merge` function.

    Reference:
        https://man7.org/linux/man-pages/man3/envz.3.html

    Description:
        Puts every entry of another environment room into this one.
        When `override` is not zero, an entry already here of the
        same name is taken out first, so the other room's value
        wins.

    Args:
        envz: Where the room is, and where a grown room is written.
        envz_len: Where the length of the room is written.
        envz2: The room whose entries are put in.
        envz2_len: The length of that room.
        override: Whether an entry of the same name here gives way.

    Returns:
        0 when the entries were put in, or the number of the
        failure.

    Notes:
        The room belongs to the caller from then on and is given
        back with `free`.

        [Reference](https://man7.org/linux/man-pages/man3/envz.3.html).
        Fn signature: `error_t envz_merge(char **envz, size_t
        *envz_len, const char *envz2, size_t envz2_len, int
        override)`.

        This is a GNU word: where the C library has no symbol behind
        it, the asking is answered with a failure and nothing is
        written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "envz_merge",
            c_int,
            c_ptr[c_ptr[c_char]],
            c_ptr[c_size_t],
            c_ptr[c_char],
            c_size_t,
            c_int,
        ](envz, envz_len, envz2, envz2_len, override)
    else:
        return c_int(12)


def envz_strip(envz: c_ptr[c_ptr[c_char]], envz_len: c_ptr[c_size_t]):
    """GNU libc `envz_strip` function.

    Reference:
        https://man7.org/linux/man-pages/man3/envz.3.html

    Description:
        Takes out the entries of an environment room that hold a
        name but no value. Those entries stay findable until this
        asking, though the value is nothing; after it they are gone.

    Args:
        envz: Where the room is, and where a shrunk room is written.
        envz_len: Where the length of the room is written.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/envz.3.html).
        Fn signature: `void envz_strip(char **envz, size_t
        *envz_len)`.

        This is a GNU word: where the C library has no symbol behind
        it, the asking does nothing.
    """
    comptime if not CompilationTarget.is_macos():
        external_call[
            "envz_strip", NoneType, c_ptr[c_ptr[c_char]], c_ptr[c_size_t]
        ](envz, envz_len)
    else:
        _ = null_ptr[c_char]()
