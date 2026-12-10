# -----------------------------------
# author: llango
# email: rontomai@gmail.com
# github: github.com/llango
# ----------------------------------
# GNU libc <sys/sysmacros.h>, the two numbers inside a device number.
#
# A device number packs the major number, which names the kind of
# device, and the minor number, which names which one, into a single
# value. These words take that value apart and put it back together.
# The C library usually spells them as macros; the GNU library also
# has a call behind each, and those calls are what this module says.
from std.ffi import external_call
from std.sys import CompilationTarget

from libc.constant import c_uint, c_ulong


def gnu_dev_major(dev: c_ulong) -> c_uint:
    """GNU libc `gnu_dev_major` function.

    Reference:
        https://man7.org/linux/man-pages/man3/makedev.3.html

    Description:
        The major number inside a device number: the part that names
        the kind of device a node stands for.

    Args:
        dev: The device number to take apart.

    Returns:
        The major number inside it.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/makedev.3.html).
        Fn signature: `unsigned int gnu_dev_major(__dev_t dev)`.

        This is a GNU word: where the C library has no symbol behind
        it, the asking is answered with nothing. The `major` macro is
        what a caller who has the header would use instead.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["gnu_dev_major", c_uint, c_ulong](dev)
    else:
        return c_uint(0)


def gnu_dev_minor(dev: c_ulong) -> c_uint:
    """GNU libc `gnu_dev_minor` function.

    Reference:
        https://man7.org/linux/man-pages/man3/makedev.3.html

    Description:
        The minor number inside a device number: the part that names
        which device of that kind a node stands for.

    Args:
        dev: The device number to take apart.

    Returns:
        The minor number inside it.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/makedev.3.html).
        Fn signature: `unsigned int gnu_dev_minor(__dev_t dev)`.

        This is a GNU word: where the C library has no symbol behind
        it, the asking is answered with nothing. The `minor` macro is
        what a caller who has the header would use instead.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["gnu_dev_minor", c_uint, c_ulong](dev)
    else:
        return c_uint(0)


def gnu_dev_makedev(major: c_uint, minor: c_uint) -> c_ulong:
    """GNU libc `gnu_dev_makedev` function.

    Reference:
        https://man7.org/linux/man-pages/man3/makedev.3.html

    Description:
        Packs a major number and a minor number into a single device
        number, the form the other two words take apart.

    Args:
        major: The kind of device.
        minor: Which device of that kind.

    Returns:
        The device number the two make.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/makedev.3.html).
        Fn signature: `__dev_t gnu_dev_makedev(unsigned int major,
        unsigned int minor)`.

        This is a GNU word: where the C library has no symbol behind
        it, the asking is answered with nothing. The `makedev` macro
        is what a caller who has the header would use instead.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["gnu_dev_makedev", c_ulong, c_uint, c_uint](
            major, minor
        )
    else:
        return c_ulong(0)
