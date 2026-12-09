# -----------------------------------
# author: llango
# email: rontomai@gmail.com
# github: github.com/llango
# ----------------------------------
# C library <utmp.h>, the older login records.
#
# The file this walks is the one the machine keeps at /var/run/utmp.
# `setutent` opens it for a walk and `endutent` ends that walk; the
# records themselves are not touched here, because their shape is
# not the same on the two machines. Only the opening and the closing
# are the same, and those are what this module says.
from std.ffi import external_call
from std.sys import CompilationTarget


def setutent() -> None:
    """C library <utmp.h> function `setutent`.

    Reference:
        https://man7.org/linux/man-pages/man3/getutent.3.html

    Description:
        Opens the login record file for a walk, winding the walk back
        to its first record. A file that is not there is an empty
        database rather than an error: the opening succeeds and the
        walk finds nothing to hand back.

    Notes:
        Fn signature: `void setutent(void)`.

        What is opened is the machine's own file; this says nothing
        about what is in it, and asks for no record.

        Darwin has no such call: its login walk begins with
        `setutxent`, which is a different word in <utmpx.h>.
    """
    comptime if not CompilationTarget.is_macos():
        external_call["setutent", NoneType]()


def endutent() -> None:
    """C library <utmp.h> function `endutent`.

    Reference:
        https://man7.org/linux/man-pages/man3/getutent.3.html

    Description:
        Ends the walk that `setutent` opened and gives back what it
        held. A walk started again afterwards begins at the first
        record once more.

    Notes:
        Fn signature: `void endutent(void)`.
    """
    comptime if not CompilationTarget.is_macos():
        external_call["endutent", NoneType]()
