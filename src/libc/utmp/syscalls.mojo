from libc.constant import c_int, c_ptr
from libc.utils import null_ptr
from libc.utmpx import utmpx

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


struct utmp:
    """A C `utmp`, held as bytes C fills in.

    The record is 384 bytes on x86-64 and 400 on aarch64, and eight-byte
    aligned on both; the room is sized for the larger of the two so that
    a walk on either machine never writes past the end of it.
    """

    var _slots: Array[UInt64, 50]

    def __init__(out self):
        self._slots = Array[UInt64, 50](fill=0)


def getutent() -> c_ptr[utmp]:
    """Libc C function `getutent`.

    Prototype:
        struct utmp * getutent(void)

    Description:
        Reads or writes an entry in the older login-record database.

    Returns:
        The entry written, or null on error; the _r forms answer zero on success.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with null_ptr[utmp]() and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["getutent", c_ptr[utmp]]()
    else:
        return null_ptr[utmp]()


def getutent_r(p0: c_ptr[utmp], p1: c_ptr[c_ptr[utmp]]) -> c_int:
    """Libc C function `getutent_r`.

    Prototype:
        int getutent_r(struct utmp *, struct utmp **)

    Description:
        Reads or writes an entry in the older login-record database.

    Args:
        p0: The struct utmp * C takes.
        p1: The struct utmp ** C takes.

    Returns:
        The entry written, or null on error; the _r forms answer zero on success.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "getutent_r", c_int, c_ptr[utmp], c_ptr[c_ptr[utmp]]
        ](p0, p1)
    else:
        return Int32(-1)


def getutid(p0: c_ptr[utmp]) -> c_ptr[utmp]:
    """Libc C function `getutid`.

    Prototype:
        struct utmp * getutid(const struct utmp *)

    Description:
        Reads or writes an entry in the older login-record database.

    Args:
        p0: The const struct utmp * C takes.

    Returns:
        The entry written, or null on error; the _r forms answer zero on success.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with null_ptr[utmp]() and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["getutid", c_ptr[utmp], c_ptr[utmp]](p0)
    else:
        return null_ptr[utmp]()


def getutid_r(
    p0: c_ptr[utmp], p1: c_ptr[utmp], p2: c_ptr[c_ptr[utmp]]
) -> c_int:
    """Libc C function `getutid_r`.

    Prototype:
        int getutid_r(const struct utmp *, struct utmp *, struct utmp **)

    Description:
        Reads or writes an entry in the older login-record database.

    Args:
        p0: The const struct utmp * C takes.
        p1: The struct utmp * C takes.
        p2: The struct utmp ** C takes.

    Returns:
        The entry written, or null on error; the _r forms answer zero on success.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "getutid_r", c_int, c_ptr[utmp], c_ptr[utmp], c_ptr[c_ptr[utmp]]
        ](p0, p1, p2)
    else:
        return Int32(-1)


def getutline(p0: c_ptr[utmp]) -> c_ptr[utmp]:
    """Libc C function `getutline`.

    Prototype:
        struct utmp * getutline(const struct utmp *)

    Description:
        Reads or writes an entry in the older login-record database.

    Args:
        p0: The const struct utmp * C takes.

    Returns:
        The entry written, or null on error; the _r forms answer zero on success.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with null_ptr[utmp]() and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["getutline", c_ptr[utmp], c_ptr[utmp]](p0)
    else:
        return null_ptr[utmp]()


def getutline_r(
    p0: c_ptr[utmp], p1: c_ptr[utmp], p2: c_ptr[c_ptr[utmp]]
) -> c_int:
    """Libc C function `getutline_r`.

    Prototype:
        int getutline_r(const struct utmp *, struct utmp *, struct utmp **)

    Description:
        Reads or writes an entry in the older login-record database.

    Args:
        p0: The const struct utmp * C takes.
        p1: The struct utmp * C takes.
        p2: The struct utmp ** C takes.

    Returns:
        The entry written, or null on error; the _r forms answer zero on success.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "getutline_r", c_int, c_ptr[utmp], c_ptr[utmp], c_ptr[c_ptr[utmp]]
        ](p0, p1, p2)
    else:
        return Int32(-1)


def pututline(p0: c_ptr[utmp]) -> c_ptr[utmp]:
    """Libc C function `pututline`.

    Prototype:
        struct utmp * pututline(const struct utmp *)

    Description:
        Reads or writes an entry in the older login-record database.

    Args:
        p0: The const struct utmp * C takes.

    Returns:
        The entry written, or null on error; the _r forms answer zero on success.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with null_ptr[utmp]() and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["pututline", c_ptr[utmp], c_ptr[utmp]](p0)
    else:
        return null_ptr[utmp]()


def utmpname(p0: c_ptr[UInt8]) -> c_int:
    """Libc C function `utmpname`.

    Prototype:
        int utmpname(const char *)

    Description:
        Reads or writes an entry in the older login-record database.

    Args:
        p0: The const char * C takes.

    Returns:
        The entry written, or null on error; the _r forms answer zero on success.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["utmpname", c_int, c_ptr[UInt8]](p0)
    else:
        return Int32(-1)


def login(p0: c_ptr[utmp]) -> NoneType:
    """Libc C function `login`.

    Prototype:
        void login(const struct utmp *)

    Description:
        Reads or writes an entry in the older login-record database.

    Args:
        p0: The const struct utmp * C takes.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking does nothing.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["login", NoneType, c_ptr[utmp]](p0)
    else:
        return


def logout(p0: c_ptr[UInt8]) -> c_int:
    """Libc C function `logout`.

    Prototype:
        int logout(const char *)

    Description:
        Reads or writes an entry in the older login-record database.

    Args:
        p0: The const char * C takes.

    Returns:
        The entry written, or null on error; the _r forms answer zero on success.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["logout", c_int, c_ptr[UInt8]](p0)
    else:
        return Int32(-1)


def logwtmp(p0: c_ptr[UInt8], p1: c_ptr[UInt8], p2: c_ptr[UInt8]) -> NoneType:
    """Libc C function `logwtmp`.

    Prototype:
        void logwtmp(const char *, const char *, const char *)

    Description:
        Reads or writes an entry in the older login-record database.

    Args:
        p0: The const char * C takes.
        p1: The const char * C takes.
        p2: The const char * C takes.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking does nothing.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "logwtmp", NoneType, c_ptr[UInt8], c_ptr[UInt8], c_ptr[UInt8]
        ](p0, p1, p2)
    else:
        return


def getutmp(p0: c_ptr[utmpx], p1: c_ptr[utmp]) -> NoneType:
    """Libc C function `getutmp`.

    Prototype:
        void getutmp(const struct utmpx *, struct utmp *)

    Description:
        Reads or writes an entry in the older login-record database.

    Args:
        p0: The const struct utmpx * C takes.
        p1: The struct utmp * C takes.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking does nothing.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["getutmp", NoneType, c_ptr[utmpx], c_ptr[utmp]](
            p0, p1
        )
    else:
        return


def getutmpx(p0: c_ptr[utmp], p1: c_ptr[utmpx]) -> NoneType:
    """Libc C function `getutmpx`.

    Prototype:
        void getutmpx(const struct utmp *, struct utmpx *)

    Description:
        Reads or writes an entry in the older login-record database.

    Args:
        p0: The const struct utmp * C takes.
        p1: The struct utmpx * C takes.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking does nothing.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["getutmpx", NoneType, c_ptr[utmp], c_ptr[utmpx]](
            p0, p1
        )
    else:
        return


def updwtmp(p0: c_ptr[UInt8], p1: c_ptr[utmp]) -> NoneType:
    """Libc C function `updwtmp`.

    Prototype:
        void updwtmp(const char *, const struct utmp *)

    Description:
        Reads or writes an entry in the older login-record database.

    Args:
        p0: The const char * C takes.
        p1: The const struct utmp * C takes.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking does nothing.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["updwtmp", NoneType, c_ptr[UInt8], c_ptr[utmp]](
            p0, p1
        )
    else:
        return


def updwtmpx(p0: c_ptr[UInt8], p1: c_ptr[utmpx]) -> NoneType:
    """Libc C function `updwtmpx`.

    Prototype:
        void updwtmpx(const char *, const struct utmpx *)

    Description:
        Reads or writes an entry in the older login-record database.

    Args:
        p0: The const char * C takes.
        p1: The const struct utmpx * C takes.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking does nothing.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["updwtmpx", NoneType, c_ptr[UInt8], c_ptr[utmpx]](
            p0, p1
        )
    else:
        return
