from libc.constant import c_int
from libc.utils import null_ptr
from libc.file import FILE

# -----------------------------------
# author: llango
# email: rontomai@gmail.com
# github: github.com/llango
# ----------------------------------
from std.ffi import external_call
from std.sys import CompilationTarget

from libc.constant import c_ptr, c_size_t
from libc.utils import char_ptr_to_string, ptr_from_address


# Where each member of C's `struct passwd` sits. POSIX fixes the order of
# the seven and both platforms honour it; Darwin adds three of its own in the
# middle, after `pw_gid`, which pushes everything from `pw_gecos` on eight
# bytes further in and makes the struct 72 bytes against glibc's 48.
#
# Numbers from glibc's `pwd.h` and XNU's, and all ten are compared with C's
# `offsetof` by `scripts/check-layouts.py` — the three Darwin-only ones
# among them, which the macOS job can check and the Linux job can only count
# as checkable elsewhere.
comptime PASSWD_NAME_OFFSET: Int = 0
comptime PASSWD_PASSWD_OFFSET: Int = 8
comptime PASSWD_UID_OFFSET: Int = 16
comptime PASSWD_GID_OFFSET: Int = 20
comptime PASSWD_CHANGE_OFFSET: Int = 24
comptime PASSWD_CLASS_OFFSET: Int = 32
comptime PASSWD_GECOS_OFFSET: Int = 40 if CompilationTarget.is_macos() else 24
comptime PASSWD_DIR_OFFSET: Int = 48 if CompilationTarget.is_macos() else 32
comptime PASSWD_SHELL_OFFSET: Int = 56 if CompilationTarget.is_macos() else 40
comptime PASSWD_EXPIRE_OFFSET: Int = 64


struct passwd:
    """A C `struct passwd`: one row of the user database.

    POSIX fixes the order the seven members come in and both platforms honour
    it, but Darwin carries three more of its own — `pw_change`, `pw_expire`
    and `pw_class` — and puts them in the middle, after `pw_gid`. That makes
    the whole struct seventy-two bytes there against forty-eight here, and
    `pw_gecos` and everything after it a different distance in. So this holds
    the larger block and reads each member at the offset that fits, which is
    why the members come from methods rather than fields.

    libc owns the object this points at, and may hand every caller the same
    one: two calls overwrite each other's answer, and nothing here frees it.
    """

    var _bytes: Array[UInt64, 9]

    def __init__(out self):
        """Zeroes the block, which is the state of one nothing has filled."""
        self._bytes = Array[UInt64, 9](fill=0)

    def _member(self, offset: Int) -> UInt64:
        """The eight bytes at `offset`, where each of these members begins."""
        return self._bytes[offset // 8]

    def _text_at(self, offset: Int) raises -> String:
        """What the `char *` stored at `offset` points at."""
        var held = self._member(offset)
        if held == 0:
            return String("")
        return char_ptr_to_string(ptr_from_address[UInt8](Int(held)))

    def pw_name(self) raises -> String:
        """The user's login name, as in `root`."""
        return self._text_at(PASSWD_NAME_OFFSET)

    def pw_passwd(self) raises -> String:
        """The password field.

        The password itself has not been in here for decades, having gone to
        `shadow` on Linux and out of `/etc/passwd` on Darwin, so what is here
        is a placeholder such as `x` or `*`.
        """
        return self._text_at(PASSWD_PASSWD_OFFSET)

    def pw_uid(self) raises -> UInt32:
        """The user's id, which is what files are owned by."""
        return UInt32(self._member(PASSWD_UID_OFFSET) & 0xFFFFFFFF)

    def pw_gid(self) raises -> UInt32:
        """The user's principal group id."""
        return UInt32(self._member(PASSWD_GID_OFFSET) >> 32)

    def pw_gecos(self) raises -> String:
        """The user's real name, and whatever else follows it."""
        return self._text_at(PASSWD_GECOS_OFFSET)

    def pw_dir(self) raises -> String:
        """The user's home directory."""
        return self._text_at(PASSWD_DIR_OFFSET)

    def pw_shell(self) raises -> String:
        """The user's login shell, which is `/bin/false` for nobody."""
        return self._text_at(PASSWD_SHELL_OFFSET)

    def pw_change(self) raises -> Int64:
        """When the password was last changed. Darwin only.

        Linux's struct has no such member, so this answers 0 there rather
        than something read out of a slot holding the gecos field.
        """
        comptime if CompilationTarget.is_macos():
            return Int64(self._member(PASSWD_CHANGE_OFFSET))
        else:
            return Int64(0)

    def pw_expire(self) raises -> Int64:
        """When the account expires, in seconds. Darwin only.

        It is a `time_t` in the struct, not a `char *`, so reading it as
        text would have followed a small integer as though it were an
        address. Linux's struct has no such member and this answers 0
        there.
        """
        comptime if CompilationTarget.is_macos():
            return Int64(self._member(PASSWD_EXPIRE_OFFSET))
        else:
            return Int64(0)

    def pw_class(self) raises -> String:
        """The user's access class. Darwin only."""
        comptime if CompilationTarget.is_macos():
            return self._text_at(PASSWD_CLASS_OFFSET)
        else:
            return String("")


def setpwent() -> None:
    """C library <pwd.h> function `setpwent`.

    Reference:
        https://man7.org/linux/man-pages/man3/getpwent.3.html

    Prototype:
        void setpwent(void)

    Description:
        The setpwent() function winds the user database back to the top, so
        that a following `getpwent` starts over from the first user rather
        than carrying on from wherever it had got to.

    Return Value:
        Nothing. There is no failure this can report and no way to ask
        whether it took.
    """
    _ = external_call["setpwent", NoneType]()


def endpwent() -> None:
    """C library <pwd.h> function `endpwent`.

    Reference:
        https://man7.org/linux/man-pages/man3/getpwent.3.html

    Prototype:
        void endpwent(void)

    Description:
        The endpwent() function closes the user database, letting go of
        whatever the walk has been holding open. Calling it whether a walk
        happened or not costs nothing.

    Return Value:
        Nothing. There is no failure this can report and no way to ask
        whether it took.
    """
    _ = external_call["endpwent", NoneType]()


def getpwent() -> c_ptr[passwd]:
    """C library <pwd.h> function `getpwent`.

    Reference:
        https://man7.org/linux/man-pages/man3/getpwent.3.html

    Prototype:
        struct passwd *getpwent(void)

    Description:
        The getpwent() function hands back the next user in the database,
        which walks it a row at a time. `setpwent` starts the walk over and
        `endpwent` closes it.

        The row it points at is one libc owns and reuses, so asking for the
        next one is also what takes the last one away: copy out anything
        wanted before moving on.

    Return Value:
        A pointer to the next user, or NULL once there are no more, which is
        how the walk ends rather than a failure. Test for it with `is_null`.
    """
    return external_call["getpwent", c_ptr[passwd]]()


def getpwnam(name: c_ptr[UInt8]) -> c_ptr[passwd]:
    """C library <pwd.h> function `getpwnam`.

    Reference:
        https://man7.org/linux/man-pages/man3/getpwnam.3.html

    Prototype:
        struct passwd *getpwnam(const char *name)

    Description:
        The getpwnam() function looks a user up by login name, which is the
        direction most things want: the name came from configuration or from
        whoever is typing, and the id belonging to it is what is needed.

    Arguments:
        name: The login name being asked about, NUL terminated. Build one
            from a `String` with `string_to_char_ptr`.

    Return Value:
        A pointer to that user's row, or NULL when there is no such user,
        which is an ordinary answer rather than a failure. errno is left
        alone either way, so nothing here explains why.
    """
    return external_call["getpwnam", c_ptr[passwd], c_ptr[UInt8]](name)


def getpwuid(uid: UInt32) -> c_ptr[passwd]:
    """C library <pwd.h> function `getpwuid`.

    Reference:
        https://man7.org/linux/man-pages/man3/getpwuid.3.html

    Prototype:
        struct passwd *getpwuid(uid_t uid)

    Description:
        The getpwuid() function looks a user up by id, which is the direction
        a file's owner needs it: `stat` answers with a number, and a name is
        what goes up on the screen. `getuid` in `libc.unistd` gives the id of
        whoever is running.

    Arguments:
        uid: The id being asked about.

    Return Value:
        A pointer to that user's row, or NULL when there is no such user,
        which is an ordinary answer rather than a failure. errno is left
        alone either way, so nothing here explains why.
    """
    return external_call["getpwuid", c_ptr[passwd], UInt32](uid)


def getpwnam_r(
    name: c_ptr[UInt8],
    pwd: c_ptr[passwd],
    buffer: c_ptr[UInt8],
    buflen: c_size_t,
    result: c_ptr[c_ptr[passwd]],
) -> Int32:
    """Libc POSIX `getpwnam_r` function.

    Description:
        Looks a user up by login name in the password database, putting
        what it finds in room the caller gives it.

    Args:
        name: The login name to look for.
        pwd: The `passwd` to fill in, which is written to.
        buffer: Room for the strings the row is made of, which is
            written to and has to outlive the row.
        buflen: How much room that is.
        result: Where to put a pointer to `pwd` where the user was
            found and nothing where they were not, which is written to.

    Returns:
        0 where the user was looked for, whether or not they were
        found: what is in `result` is what says which. Anything else is
        a number that says what went wrong, and is not in `errno`.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/getpwnam.3.html).
        Fn signature: `int getpwnam_r(const char *restrict name,
            struct passwd *restrict pwd, char *restrict buffer,
            size_t buflen, struct passwd **restrict result)`.

        This is `getpwnam` that puts what it finds in the caller's room
        rather than in one of its own, which is what makes it the one
        to call where more than one user is wanted or where a thread
        other than the first is asking. `getpwnam` is the one that
        hands back the same object every caller.

        Where the room is too small this answers `ERANGE` and writes
        nothing, and it is asked again with more room.
    """
    return external_call[
        "getpwnam_r",
        Int32,
        c_ptr[UInt8],
        c_ptr[passwd],
        c_ptr[UInt8],
        c_size_t,
        c_ptr[c_ptr[passwd]],
    ](name, pwd, buffer, buflen, result)


def getpwuid_r(
    uid: UInt32,
    pwd: c_ptr[passwd],
    buffer: c_ptr[UInt8],
    buflen: c_size_t,
    result: c_ptr[c_ptr[passwd]],
) -> Int32:
    """Libc POSIX `getpwuid_r` function.

    Description:
        Looks a user up by number in the password database, putting
        what it finds in room the caller gives it.

    Args:
        uid: The number to look for.
        pwd: The `passwd` to fill in, which is written to.
        buffer: Room for the strings the row is made of, which is
            written to and has to outlive the row.
        buflen: How much room that is.
        result: Where to put a pointer to `pwd` where the user was
            found and nothing where they were not, which is written to.

    Returns:
        0 where the user was looked for, whether or not they were
        found: what is in `result` is what says which. Anything else is
        a number that says what went wrong, and is not in `errno`.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/getpwnam.3.html).
        Fn signature: `int getpwuid_r(uid_t uid,
            struct passwd *restrict pwd, char *restrict buffer,
            size_t buflen, struct passwd **restrict result)`.

        This is `getpwuid` that puts what it finds in the caller's room
        rather than in one of its own, which is what makes it the one
        to call where more than one user is wanted or where a thread
        other than the first is asking. `getpwuid` is the one that
        hands back the same object every caller.

        Where the room is too small this answers `ERANGE` and writes
        nothing, and it is asked again with more room.
    """
    return external_call[
        "getpwuid_r",
        Int32,
        UInt32,
        c_ptr[passwd],
        c_ptr[UInt8],
        c_size_t,
        c_ptr[c_ptr[passwd]],
    ](uid, pwd, buffer, buflen, result)


def getpwent_r(
    pwd: c_ptr[passwd],
    buffer: c_ptr[UInt8],
    buflen: c_size_t,
    result: c_ptr[c_ptr[passwd]],
) -> Int32:
    """Libc `getpwent_r` function.

    Description:
        The next row of the password database, put in room the caller
        gives it rather than in one of libc's own. Asking again walks
        on to the row after, and `setpwent` winds the walk back to
        the top.

    Args:
        pwd: The `passwd` to fill in, which is written to.
        buffer: Room for the strings the row is made of, which is
            written to and has to outlive the row.
        buflen: How much room that is.
        result: Where to put a pointer to `pwd` where a row was found,
            and nothing where the walk has ended, which is written to.

    Returns:
        0 where a row was read: what is in `result` says whether there
        was one. Anything else is the number that says what went wrong
        and is not in `errno`. A room too small answers `ERANGE`.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/getpwent.3.html).
        Fn signature: `int getpwent_r(struct passwd *restrict pwd,
            char *restrict buffer, size_t buflen,
            struct passwd **restrict result)`.

        This is `getpwent` that puts what it finds in the caller's room
        rather than in one of its own, so two callers can each hold a
        row and a thread other than the first can ask. This form is
        glibc's own; Darwin has no word that walks the password file
        into a caller's room.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "getpwent_r",
            Int32,
            c_ptr[passwd],
            c_ptr[UInt8],
            c_size_t,
            c_ptr[c_ptr[passwd]],
        ](pwd, buffer, buflen, result)
    else:
        return -1


def fgetpwent(p0: c_ptr[FILE]) -> c_ptr[passwd]:
    """Libc C function `fgetpwent`.

    Prototype:
        struct passwd * fgetpwent(FILE *)

    Description:
        Reads or writes a password record from a stream.

    Args:
        p0: The FILE * C takes.

    Returns:
        The record, or null on error; the _r forms answer zero on success.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with null_ptr[passwd]() and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fgetpwent", c_ptr[passwd], c_ptr[FILE]](p0)
    else:
        return null_ptr[passwd]()


def fgetpwent_r(
    p0: c_ptr[FILE],
    p1: c_ptr[passwd],
    p2: c_ptr[UInt8],
    p3: c_size_t,
    p4: c_ptr[c_ptr[passwd]],
) -> c_int:
    """Libc C function `fgetpwent_r`.

    Prototype:
        int fgetpwent_r(FILE *, struct passwd *, char *, size_t, struct passwd **)

    Description:
        Reads or writes a password record from a stream.

    Args:
        p0: The FILE * C takes.
        p1: The struct passwd * C takes.
        p2: The char * C takes.
        p3: The size_t C takes.
        p4: The struct passwd ** C takes.

    Returns:
        The record, or null on error; the _r forms answer zero on success.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "fgetpwent_r",
            c_int,
            c_ptr[FILE],
            c_ptr[passwd],
            c_ptr[UInt8],
            c_size_t,
            c_ptr[c_ptr[passwd]],
        ](p0, p1, p2, p3, p4)
    else:
        return Int32(-1)


def putpwent(p0: c_ptr[passwd], p1: c_ptr[FILE]) -> c_int:
    """Libc C function `putpwent`.

    Prototype:
        int putpwent(const struct passwd *, FILE *)

    Description:
        Reads or writes a password record from a stream.

    Args:
        p0: The const struct passwd * C takes.
        p1: The FILE * C takes.

    Returns:
        The record, or null on error; the _r forms answer zero on success.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["putpwent", c_int, c_ptr[passwd], c_ptr[FILE]](
            p0, p1
        )
    else:
        return Int32(-1)
