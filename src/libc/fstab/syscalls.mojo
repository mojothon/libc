# -----------------------------------
# author: llango
# email: rontomai@gmail.com
# github: github.com/llango
# ----------------------------------
# C library <fstab.h>, the file system table.
#
# The file these walk is the machine's own at /etc/fstab, the list of
# what is mounted where at boot. `setfsent` opens it for a walk and
# `endfsent` ends that walk; the records themselves are not read here,
# because their shape is not the same on the two machines. Only the
# opening and the closing are the same, and those are what this module
# says.
from std.ffi import external_call
from std.sys import CompilationTarget
from libc.constant import c_ptr
from libc.utils import null_ptr


def setfsent() -> Int32:
    """C library <fstab.h> function `setfsent`.

    Reference:
        https://man7.org/linux/man-pages/man3/getfsent.3.html

    Description:
        Opens the file system table for a walk, winding the walk back
        to its first record. A table that is not there, or that cannot
        be read, answers nothing rather than an error.

    Returns:
        1 when the table was opened, or 0 when it was not.

    Notes:
        Fn signature: `int setfsent(void)`.

        What is opened is the machine's own file; this says nothing
        about what is in it, and asks for no record.
    """
    return external_call["setfsent", Int32]()


def endfsent() -> None:
    """C library <fstab.h> function `endfsent`.

    Reference:
        https://man7.org/linux/man-pages/man3/getfsent.3.html

    Description:
        Ends the walk that `setfsent` opened and gives back what it
        held. A walk started again afterwards begins at the first
        record once more.

    Notes:
        Fn signature: `void endfsent(void)`.
    """
    external_call["endfsent", NoneType]()


struct fstab:
    """A C `struct fstab`: one record of the filesystem table."""

    var _slots: Array[UInt64, 6]

    def __init__(out self):
        self._slots = Array[UInt64, 6](fill=0)


def getfsent() -> c_ptr[fstab]:
    """Libc C function `getfsent`.

    Prototype:
        struct fstab * getfsent(void)

    Description:
        Reads the next entry from the filesystem table.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with null_ptr[fstab]() and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["getfsent", c_ptr[fstab]]()
    else:
        return null_ptr[fstab]()


def getfsfile(p0: c_ptr[UInt8]) -> c_ptr[fstab]:
    """Libc C function `getfsfile`.

    Prototype:
        struct fstab * getfsfile(const char *)

    Description:
        Looks up a mount point in the filesystem table.

    Args:
        p0: The const char * C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with null_ptr[fstab]() and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["getfsfile", c_ptr[fstab], c_ptr[UInt8]](p0)
    else:
        return null_ptr[fstab]()


def getfsspec(p0: c_ptr[UInt8]) -> c_ptr[fstab]:
    """Libc C function `getfsspec`.

    Prototype:
        struct fstab * getfsspec(const char *)

    Description:
        Looks up a special device in the filesystem table.

    Args:
        p0: The const char * C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with null_ptr[fstab]() and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["getfsspec", c_ptr[fstab], c_ptr[UInt8]](p0)
    else:
        return null_ptr[fstab]()
