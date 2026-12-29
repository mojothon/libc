from libc.utils import null_ptr
from libc.file import FILE

# -----------------------------------
# author: llango
# email: rontomai@gmail.com
# github: github.com/llango
# ----------------------------------
from std.sys import CompilationTarget
from std.ffi import external_call

from libc.constant import c_int, c_ptr, c_size_t
from libc.utils import char_ptr_to_string, ptr_from_address


# Where each member of C's `struct group` sits. Both platforms agree on
# every one of them, which is worth checking rather than asserting: four
# eight-byte members at 0, 8, 16 and 24, with `gr_gid` — a `gid_t` here, an
# `int` there, four bytes either way — in the low half of the third and
# padding above it.
#
# Numbers from glibc's `grp.h` and XNU's, and all four are compared with C's
# `offsetof` on both platforms by `scripts/check-layouts.py`.
comptime GROUP_NAME_OFFSET: Int = 0
comptime GROUP_PASSWD_OFFSET: Int = 8
comptime GROUP_GID_OFFSET: Int = 16
comptime GROUP_MEM_OFFSET: Int = 24


struct group:
    """A C `struct group`: one row of the group database.

    Four members and nothing to disagree about: `gr_name`, `gr_passwd`,
    `gr_gid` and `gr_mem` sit at 0, 8, 16 and 24 on glibc and on Darwin
    both, thirty-two bytes and eight-aligned either way. `gr_gid` is a
    `gid_t` here and an `int` there, and both are four bytes in the same
    place. This is the one struct in the package that needs no reading at
    the offset of whoever is compiling, which is a claim the offsets above
    let a script check rather than repeat.

    libc owns the object this points at, and may hand every caller the
    same one: two calls overwrite each other's answer, and nothing here
    frees it. `gr_mem` is a `char **` the same allocator owns, a list of
    login names ended by a null, and it comes with the row.
    """

    var _bytes: Array[UInt64, 4]

    def __init__(out self):
        """Zeroes the block, which is the state of one nothing has filled."""
        self._bytes = Array[UInt64, 4](fill=0)

    def _member(self, offset: Int) -> UInt64:
        """The eight bytes at `offset`, where each of these members begins."""
        return self._bytes[offset // 8]

    def _text_at(self, offset: Int) raises -> String:
        """What the `char *` stored at `offset` points at."""
        var held = self._member(offset)
        if held == 0:
            return String("")
        return char_ptr_to_string(ptr_from_address[UInt8](Int(held)))

    def gr_name(self) raises -> String:
        """The group's name, as in `wheel` or `staff`."""
        return self._text_at(GROUP_NAME_OFFSET)

    def gr_passwd(self) raises -> String:
        """The password field, which has held nothing but a placeholder
        for decades — `x` on Linux, `*` on Darwin.
        """
        return self._text_at(GROUP_PASSWD_OFFSET)

    def gr_gid(self) raises -> UInt32:
        """The group's id, which is what files are owned by and what
        `getgrgid` looks one up by. Zero is `root` on Linux and `wheel`
        on Darwin.
        """
        return UInt32(self._member(GROUP_GID_OFFSET) & 0xFFFFFFFF)

    def gr_mem(self) -> c_ptr[c_ptr[UInt8]]:
        """The group's members: a vector of login names, ended by a null
        pointer, each one readable with `char_ptr_to_string`. An empty
        group is one null and nothing before it.
        """
        return c_ptr[c_ptr[UInt8]](
            unsafe_from_address=Int(self._member(GROUP_MEM_OFFSET))
        )


def setgrent() -> None:
    """C library <grp.h> function `setgrent`.

    Reference:
        https://man7.org/linux/man-pages/man3/getgrent.3.html

    Description:
        Winds the group database back to the top, so the next `getgrent`
        is the first row again.

    Notes:
        Fn signature:
        `void setgrent(void)`.
    """
    external_call["setgrent", NoneType]()


def endgrent() -> None:
    """C library <grp.h> function `endgrent`.

    Reference:
        https://man7.org/linux/man-pages/man3/getgrent.3.html

    Description:
        Ends the walk through the group database and releases whatever it
        was holding open. Not asking is not a leak of anything permanent,
        but this is what tells libc the walk is over.

    Notes:
        Fn signature:
        `void endgrent(void)`.
    """
    external_call["endgrent", NoneType]()


def getgrent() -> c_ptr[group]:
    """C library <grp.h> function `getgrent`.

    Reference:
        https://man7.org/linux/man-pages/man3/getgrent.3.html

    Description:
        The next row of the group database, from the top if `setgrent`
        just rewound it and from wherever the last call left off
        otherwise.

    Returns:
        The row, or null when the database is at its end. `is_null` from
        `libc.utils` is how to ask, and the two questions — end or
        failure — are not answered apart here.

    Notes:
        Fn signature:
        `struct group *getgrent(void)`.

        What it points at belongs to libc and the next call overwrites
        it, so take what is wanted out of it before asking again.
    """
    return external_call["getgrent", c_ptr[group]]()


def getgrnam(name: c_ptr[UInt8]) -> c_ptr[group]:
    """C library <grp.h> function `getgrnam`.

    Reference:
        https://man7.org/linux/man-pages/man3/getgrnam.3.html

    Description:
        The row of the group database for one name, which is what a
        username in `/etc/group` is looked up by.

    Args:
        name: The group name to look for, NUL terminated. Build one from
            a `String` with `string_to_char_ptr`.

    Returns:
        The row, or null when no group of that name is there — a name
        that does not exist is not an error. `is_null` from `libc.utils`
        is how to ask. The same warning as `getgrent`: what it points at
        belongs to libc and the next call overwrites it.

    Notes:
        Fn signature:
        `struct group *getgrnam(const char *name)`.
    """
    return external_call["getgrnam", c_ptr[group], c_ptr[UInt8]](name)


def group_member(gid: UInt32) -> Int32:
    """C library <grp.h> function `group_member`.

    Reference:
        https://man7.org/linux/man-pages/man3/group_member.3.html

    Description:
        Whether the asking counts among the
        ones the group lets in: the saying
        looks through the group ids the
        process was let in by, the ones the
        kernel gave it at the beginning, and
        answers whether the one asked after
        is among them.

    Args:
        gid: The group id asked after, four
            bytes of it.

    Returns:
        1 when the id is among the ones the
        process was let in by, and 0 when it
        is not.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["group_member", Int32, UInt32](gid)
    else:
        return 0


def getgrgid(gid: UInt32) -> c_ptr[group]:
    """C library <grp.h> function `getgrgid`.

    Reference:
        https://man7.org/linux/man-pages/man3/getgrgid.3.html

    Description:
        The row of the group database for one id, which is what the
        number a file is owned by is looked up by.

    Args:
        gid: The group id to look for. It is a `gid_t`, four bytes of it,
            and the same number is what `group.gr_gid` answers.

    Returns:
        The row, or null when no group of that id is there. `is_null`
        from `libc.utils` is how to ask, and what it points at is
        libc's, as with `getgrnam`.

    Notes:
        Fn signature:
        `struct group *getgrgid(gid_t gid)`.
    """
    return external_call["getgrgid", c_ptr[group], UInt32](gid)


def getgrgid_r(
    gid: UInt32,
    resultbuf: c_ptr[group],
    buffer: c_ptr[UInt8],
    buflen: c_size_t,
    result: c_ptr[c_ptr[group]],
) -> Int32:
    """Libc POSIX `getgrgid_r` function.

    Description:
        Looks a group up by its number in the group database, putting
        what it finds in room the caller gives it.

    Args:
        gid: The number to look for.
        resultbuf: The `group` to fill in, which is written to.
        buffer: Room for the strings the row is made of, which is
            written to and has to outlive the row.
        buflen: How much room that is.
        result: Where to put a pointer to `resultbuf` where the group
            was found and nothing where it was not, which is written
            to.

    Returns:
        0 where the group was looked for, whether or not it was found:
        what is in `result` is what says which. Anything else is a
        number that says what went wrong, and is not in `errno`.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/getgrgid_r.3.html).
        Fn signature: `int getgrgid_r(gid_t gid,
            struct group *restrict resultbuf, char *restrict buffer,
            size_t buflen, struct group **restrict result)`.

        This is `getgrgid` that puts what it finds in the caller's
        room rather than in one of its own, which is what makes it the
        one to call where more than one group is wanted or where a
        thread other than the first is asking. `getgrgid` is the one
        that hands back the same object every caller.

        Where the room is too small this answers `ERANGE` and writes
        nothing, and it is asked again with more room.
    """
    return external_call[
        "getgrgid_r",
        Int32,
        UInt32,
        c_ptr[group],
        c_ptr[UInt8],
        c_size_t,
        c_ptr[c_ptr[group]],
    ](gid, resultbuf, buffer, buflen, result)


def getgrnam_r(
    name: c_ptr[UInt8],
    resultbuf: c_ptr[group],
    buffer: c_ptr[UInt8],
    buflen: c_size_t,
    result: c_ptr[c_ptr[group]],
) -> Int32:
    """Libc POSIX `getgrnam_r` function.

    Description:
        Looks a group up by its name in the group database, putting
        what it finds in room the caller gives it.

    Args:
        name: The name to look for.
        resultbuf: The `group` to fill in, which is written to.
        buffer: Room for the strings the row is made of, which is
            written to and has to outlive the row.
        buflen: How much room that is.
        result: Where to put a pointer to `resultbuf` where the group
            was found and nothing where it was not, which is written
            to.

    Returns:
        0 where the group was looked for, whether or not it was found:
        what is in `result` is what says which. Anything else is a
        number that says what went wrong, and is not in `errno`.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/getgrnam_r.3.html).
        Fn signature: `int getgrnam_r(const char *restrict name,
            struct group *restrict resultbuf, char *restrict buffer,
            size_t buflen, struct group **restrict result)`.

        This is `getgrnam` that puts what it finds in the caller's
        room rather than in one of its own, which is what makes it the
        one to call where more than one group is wanted or where a
        thread other than the first is asking. `getgrnam` is the one
        that hands back the same object every caller.

        Where the room is too small this answers `ERANGE` and writes
        nothing, and it is asked again with more room.
    """
    return external_call[
        "getgrnam_r",
        Int32,
        c_ptr[UInt8],
        c_ptr[group],
        c_ptr[UInt8],
        c_size_t,
        c_ptr[c_ptr[group]],
    ](name, resultbuf, buffer, buflen, result)


def getgrouplist(
    user: c_ptr[UInt8],
    gid: UInt32,
    groups: c_ptr[UInt32],
    ngroups: c_ptr[Int32],
) -> c_int:
    """C library `getgrouplist` function.

    Reference:
        https://man7.org/linux/man-pages/man3/getgrouplist.3.html

    Description:
        The word that reads the
        list of the groups a user
        is one of, and puts them
        where the asking points:
        the one the asking names
        comes first, whether the
        file said so or not. The
        room the asking gives is
        said by what it points to,
        and when the room is not
        enough the list is not
        put anywhere -- what it
        points to says how much
        room the whole list
        wants.

    Args:
        user: The name of the
            user whose groups are
            read.
        gid: The group the user
            is put in first, with
            the file saying so or
            not.
        groups: Where the list is
            to be put.
        ngroups: Said how much
            room the asking gives,
            and answered how much
            the whole list wants.

    Returns:
        How many the list holds,
        or -1 when the room was
        not enough and nothing
        was put anywhere.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/getgrouplist.3p.html).
        Fn signature: `int getgrouplist(const char *user, gid_t gid,
        gid_t *groups, int *ngroups)`.
    """
    return external_call[
        "getgrouplist", c_int, c_ptr[UInt8], UInt32, c_ptr[UInt32], c_ptr[Int32]
    ](user, gid, groups, ngroups)


def initgroups(user: c_ptr[UInt8], gid: UInt32) -> c_int:
    """C library `initgroups` function.

    Reference:
        https://man7.org/linux/man-pages/man3/initgroups.3.html

    Description:
        Sets the groups the process answers to: the group the asking
        names, together with every group the named user belongs to in
        the group database. It is a privilege to set the groups of a
        process, so an asking without that privilege is refused --
        and one that names a user nothing knows is refused too.

    Args:
        user: The login name whose groups are to be taken.
        gid: The group the process is to answer to first, whether or
            not the user belongs to it.

    Returns:
        0 when the groups were set, or -1 when they were not.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/initgroups.3.html).
        Fn signature: `int initgroups(const char *user, gid_t group)`.

        This changes the groups of the whole process, so what is asked
        here is a name nothing knows: the asking is refused and the
        groups of the runner are left as they were.
    """
    return external_call["initgroups", c_int, c_ptr[UInt8], UInt32](user, gid)


def fgetgrent(p0: c_ptr[FILE]) -> c_ptr[group]:
    """Libc C function `fgetgrent`.

    Prototype:
        struct group * fgetgrent(FILE *)

    Description:
        Reads or writes a group record from a stream.

    Args:
        p0: The FILE * C takes.

    Returns:
        The record, or null on error; the _r forms answer zero on success.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with null_ptr[group]() and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fgetgrent", c_ptr[group], c_ptr[FILE]](p0)
    else:
        return null_ptr[group]()


def fgetgrent_r(
    p0: c_ptr[FILE],
    p1: c_ptr[group],
    p2: c_ptr[UInt8],
    p3: c_size_t,
    p4: c_ptr[c_ptr[group]],
) -> c_int:
    """Libc C function `fgetgrent_r`.

    Prototype:
        int fgetgrent_r(FILE *, struct group *, char *, size_t, struct group **)

    Description:
        Reads or writes a group record from a stream.

    Args:
        p0: The FILE * C takes.
        p1: The struct group * C takes.
        p2: The char * C takes.
        p3: The size_t C takes.
        p4: The struct group ** C takes.

    Returns:
        The record, or null on error; the _r forms answer zero on success.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "fgetgrent_r",
            c_int,
            c_ptr[FILE],
            c_ptr[group],
            c_ptr[UInt8],
            c_size_t,
            c_ptr[c_ptr[group]],
        ](p0, p1, p2, p3, p4)
    else:
        return Int32(-1)


def getgrent_r(
    p0: c_ptr[group], p1: c_ptr[UInt8], p2: c_size_t, p3: c_ptr[c_ptr[group]]
) -> c_int:
    """Libc C function `getgrent_r`.

    Prototype:
        int getgrent_r(struct group *, char *, size_t, struct group **)

    Description:
        Reads or writes a group record from a stream.

    Args:
        p0: The struct group * C takes.
        p1: The char * C takes.
        p2: The size_t C takes.
        p3: The struct group ** C takes.

    Returns:
        The record, or null on error; the _r forms answer zero on success.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "getgrent_r",
            c_int,
            c_ptr[group],
            c_ptr[UInt8],
            c_size_t,
            c_ptr[c_ptr[group]],
        ](p0, p1, p2, p3)
    else:
        return Int32(-1)


def putgrent(p0: c_ptr[group], p1: c_ptr[FILE]) -> c_int:
    """Libc C function `putgrent`.

    Prototype:
        int putgrent(const struct group *, FILE *)

    Description:
        Reads or writes a group record from a stream.

    Args:
        p0: The const struct group * C takes.
        p1: The FILE * C takes.

    Returns:
        The record, or null on error; the _r forms answer zero on success.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["putgrent", c_int, c_ptr[group], c_ptr[FILE]](
            p0, p1
        )
    else:
        return Int32(-1)
