# -----------------------------------
# author: llango
# email: rontomai@gmail.com
# github: github.com/llango
# ----------------------------------
# C library <gnu/libc-version.h>, the GNU library naming itself.
#
# The two words here say which version of the GNU C library the
# running program was linked against, and whether that version is a
# released one or one between releases. Neither takes an argument:
# the library knows its own name.
from std.ffi import external_call
from std.sys import CompilationTarget

from libc.constant import c_ptr
from libc.utils import null_ptr


def gnu_get_libc_version() -> c_ptr[UInt8]:
    """GNU libc `gnu_get_libc_version` function.

    Reference:
        https://man7.org/linux/man-pages/man3/gnu_get_libc_version.3.html

    Description:
        The version of the GNU C library the program is linked
        against, spelled the way a package names it, such as `2.35`.
        The words live in static storage and are not overwritten.

    Returns:
        A pointer to the version name.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/gnu_get_libc_version.3.html).
        Fn signature: `const char *gnu_get_libc_version(void)`.

        This is a GNU word: where the C library has no symbol behind
        it, the asking is answered with nothing.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["gnu_get_libc_version", c_ptr[UInt8]]()
    else:
        return null_ptr[UInt8]()


def gnu_get_libc_release() -> c_ptr[UInt8]:
    """GNU libc `gnu_get_libc_release` function.

    Reference:
        https://man7.org/linux/man-pages/man3/gnu_get_libc_release.3.html

    Description:
        Whether the GNU C library the program is linked against is a
        released version or one between releases, such as `stable`.
        The words live in static storage and are not overwritten.

    Returns:
        A pointer to the release name.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/gnu_get_libc_release.3.html).
        Fn signature: `const char *gnu_get_libc_release(void)`.

        This is a GNU word: where the C library has no symbol behind
        it, the asking is answered with nothing.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["gnu_get_libc_release", c_ptr[UInt8]]()
    else:
        return null_ptr[UInt8]()
