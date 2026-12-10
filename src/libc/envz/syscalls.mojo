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

from libc.constant import c_char, c_ptr, c_size_t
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
