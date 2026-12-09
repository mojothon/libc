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
