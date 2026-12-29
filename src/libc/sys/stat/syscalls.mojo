# -----------------------------------
# author: llango
# email: rontomai@gmail.com
# github: github.com/llango
# ----------------------------------
from std.ffi import external_call
from std.memory import Pointer
from std.sys import CompilationTarget
from libc.constant import c_int, c_ptr
from libc.time import timespec


def chmod(path: c_ptr[UInt8], mode: Int32) -> Int32:
    """Libc POSIX `chmod` function.

    Args:
        path: A path to a file.
        mode: A mode to open the file with.

    Returns: 0 on success, or -1 with `errno` set.
    """
    return external_call[
        "chmod", Int32, c_ptr[UInt8], Int32  # FnName, RetType  # Args
    ](
        path, mode
    )  # Args


def fchmod(fd: Int32, mode: Int32) -> Int32:
    """Libc POSIX `fchmod` function.

    Args:
        fd: A file descriptor.
        mode: A mode to open the file with.

    Returns: 0 on success, or -1 with `errno` set.
    """
    return external_call["fchmod", Int32, Int32, Int32](fd, mode)


def fchmodat(fd: Int32, path: c_ptr[UInt8], mode: Int32, flags: Int32) -> Int32:
    """Libc POSIX `fchmodat` function.

    Args:
        fd: A directory descriptor the path is relative to, or `AT_FDCWD`.
        path: A path to a file.
        mode: The permission bits to set.
        flags: 0, or `AT_SYMLINK_NOFOLLOW` to act on the link itself.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["fchmodat", Int32, Int32, c_ptr[UInt8], Int32, Int32](
        fd, path, mode, flags
    )


def fstat(fd: Int32, stat: c_ptr[Stat]) -> Int32:
    """Libc POSIX `fstat` function.

    Args:
        fd: A file descriptor.
        stat: A pointer to a `stat` struct.

    Returns: 0 on success, or -1 with `errno` set.
    """
    return external_call["fstat", Int32, Int32, c_ptr[Stat]](fd, stat)


def lstat(path: c_ptr[UInt8], stat: c_ptr[Stat]) -> Int32:
    """Libc POSIX `lstat` function.

    Args:
        path: A path to a file.
        stat: A pointer to a `stat` struct.

    Returns: 0 on success, or -1 with `errno` set.
    """
    return external_call["lstat", Int32, c_ptr[UInt8], c_ptr[Stat]](path, stat)


def mkdir(path: c_ptr[UInt8], mode: Int32) -> Int32:
    """Libc POSIX `mkdir` function.

    Args:
        path: A path to a directory.
        mode: A mode to create the directory with.

    Returns: 0 on success, or -1 with `errno` set.
    """
    return external_call["mkdir", Int32, c_ptr[UInt8], Int32](path, mode)


def mkdirat(fd: Int32, path: c_ptr[UInt8], mode: Int32) -> Int32:
    """Libc POSIX `mkdirat` function.

    Args:
        fd: A file descriptor.
        path: A path to a directory.
        mode: A mode to create the directory with.

    Returns: 0 on success, or -1 with `errno` set.
    """
    return external_call["mkdirat", Int32, Int32, c_ptr[UInt8], Int32](
        fd, path, mode
    )


def mknod(path: c_ptr[UInt8], mode: Int32, dev: UInt64) -> Int32:
    """Libc POSIX `mknod` function.

    Args:
        path: A path to a file.
        mode: A mode to create the file with.
        dev: A device number.

    Returns: 0 on success, or -1 with `errno` set.
    """
    return external_call["mknod", Int32, c_ptr[UInt8], Int32, UInt64](
        path, mode, dev
    )


def mknodat(fd: Int32, path: c_ptr[UInt8], mode: Int32, dev: UInt64) -> Int32:
    """Libc POSIX `mknodat` function.

    Args:
        fd: A file descriptor.
        path: A path to a file.
        mode: A mode to create the file with.
        dev: A device number.

    Returns: 0 on success, or -1 with `errno` set.
    """
    return external_call["mknodat", Int32, Int32, c_ptr[UInt8], Int32, UInt64](
        fd, path, mode, dev
    )


# Where each member of C's `struct stat` sits on this platform. Both are
# 144 bytes and neither is the other's prefix: XNU packs `st_dev`,
# `st_mode` and `st_nlink` into the first eight bytes and puts the 64-bit
# `st_ino` after them, where glibc spends those bytes on `st_dev` alone
# and leads with `st_ino` next. The four `timespec` Darwin carries —
# access, modify, status change and birth — are what put `st_size` at 96
# there and 48 on glibc, and what swaps `st_blocks` past `st_blksize`.
#
# Numbers from XNU `bsd/sys/stat.h` and glibc's `bits/struct_stat.h`, and
# every one of them is compared with C's `offsetof` on both platforms by
# `scripts/check-layouts.py`: a member placed by hand is a member placed
# from memory unless something asks the compiler that laid it out.
comptime STAT_SLOTS: Int = 19
comptime STAT_DEV_OFFSET: Int = 0
comptime STAT_INO_OFFSET: Int = 8
# Five members sit differently on aarch64 than on x86-64: glibc's ARM ABI
# puts `st_mode` at 16 with `st_nlink`, `st_uid` and `st_gid` stacked beside
# it and `st_rdev` at 32, where x86-64 keeps the word-wide `st_nlink` first.
# From `st_size` on the two agree. The third machine is what read the
# headers, and `check-layouts` asks C for every one of these by name.
comptime STAT_MODE_OFFSET: Int = 4 if CompilationTarget.is_macos() else (
    16 if (CompilationTarget.is_linux() and CompilationTarget.is_arm()) else 24
)
comptime STAT_NLINK_OFFSET: Int = 6 if CompilationTarget.is_macos() else (
    20 if (CompilationTarget.is_linux() and CompilationTarget.is_arm()) else 16
)
comptime STAT_UID_OFFSET: Int = 16 if CompilationTarget.is_macos() else (
    24 if (CompilationTarget.is_linux() and CompilationTarget.is_arm()) else 28
)
comptime STAT_GID_OFFSET: Int = 20 if CompilationTarget.is_macos() else (
    28 if (CompilationTarget.is_linux() and CompilationTarget.is_arm()) else 32
)
comptime STAT_RDEV_OFFSET: Int = 24 if CompilationTarget.is_macos() else (
    32 if (CompilationTarget.is_linux() and CompilationTarget.is_arm()) else 40
)
comptime STAT_ATIME_OFFSET: Int = 32 if CompilationTarget.is_macos() else 72
comptime STAT_MTIME_OFFSET: Int = 48 if CompilationTarget.is_macos() else 88
comptime STAT_CTIME_OFFSET: Int = 64 if CompilationTarget.is_macos() else 104
comptime STAT_SIZE_OFFSET: Int = 96 if CompilationTarget.is_macos() else 48
comptime STAT_BLOCKS_OFFSET: Int = 104 if CompilationTarget.is_macos() else 64
comptime STAT_BLKSIZE_OFFSET: Int = 112 if CompilationTarget.is_macos() else 56


struct Stat:
    """A C `struct stat`, which `stat`, `fstat` and friends fill in.

    Linux's is 144 bytes and Darwin's is 144 too, but the order differs:
    glibc leads with `st_dev`, `st_ino`, `st_nlink`, `st_mode`, while Darwin
    packs `st_dev`, `st_mode` and `st_nlink` into the first eight bytes and
    puts the 64-bit `st_ino` after them. So the bytes are held as slots and
    every member is read at the offset that fits the platform, the way
    `struct dirent` does it — the offsets are named above rather than in
    the methods, so that they can be read as a layout instead of assembled
    from slot numbers, and so that a script can check them.

    The width is the platform's too: `dev_t` and `blksize_t` are four bytes
    on Darwin and eight on glibc, `mode_t` and `nlink_t` two and eight, and
    a member read at the wrong width is as wrong as one read at the wrong
    place.

    Darwin's `struct stat` (the `_DARWIN_FEATURE_64_BIT_INODE` one that
    `stat` fills) carries **four** `timespec` — access, modify, status
    change, and birth — where Linux has three, and that fourth one is what
    pushes `st_size` down to offset 96 instead of 48.
    """

    var _slots: Array[Int64, STAT_SLOTS]

    def __init__(out self):
        """Zeroes all 152 bytes, which is what `memset` would leave behind.
        Darwin's `struct stat` is 144 bytes; the extra eight are margin
        the buffer holds without being read, so that a `stat` writing
        the C struct never runs past the end of it.
        """
        self._slots = Array[Int64, STAT_SLOTS](fill=0)

    def _u16(self, off: Int) -> Int:
        """The two bytes at a two-aligned `off`, little-endian.

        Little-endian is what both platforms are; this is a reading of the
        bytes C wrote, not a portable decode.
        """
        return Int((self._slots[off // 8] >> Int64((off % 8) * 8)) & 0xFFFF)

    def _u32(self, off: Int) -> Int64:
        """The four bytes at a four-aligned `off`, little-endian."""
        return (self._slots[off // 8] >> Int64((off % 8) * 8)) & 0xFFFFFFFF

    def _u64(self, off: Int) -> Int64:
        """The eight bytes at an eight-aligned `off`, which is all of a slot."""
        return self._slots[off // 8]

    def dev(self) -> Int64:
        """The ID of the device holding the file."""
        # `dev_t` is four bytes on Darwin, eight on glibc.
        comptime if CompilationTarget.is_macos():
            return self._u32(STAT_DEV_OFFSET)
        else:
            return self._u64(STAT_DEV_OFFSET)

    def ino(self) -> Int64:
        """The file serial number, its inode."""
        # A full eight bytes on both: Darwin's `ino_t` is 64-bit under
        # `_DARWIN_FEATURE_64_BIT_INODE`, unlike the 32-bit one in the
        # struct that came before it.
        return self._u64(STAT_INO_OFFSET)

    def nlink(self) -> Int64:
        """How many hard links point at the file."""
        # Sixteen bits on Darwin, in the same word as `st_dev` and
        # `st_mode`; a full word on x86-64, four bytes on aarch64, where
        # `st_mode` sits beside it in the one `st_nlink` would have taken.
        comptime if CompilationTarget.is_macos():
            return Int64(self._u16(STAT_NLINK_OFFSET))
        comptime if CompilationTarget.is_arm() and not CompilationTarget.is_macos():
            return Int64(self._u32(STAT_NLINK_OFFSET))
        return self._u64(STAT_NLINK_OFFSET)

    def mode(self) -> Int:
        """The file type and permission bits."""
        # Sixteen bits on Darwin, four bytes on glibc.
        comptime if CompilationTarget.is_macos():
            return self._u16(STAT_MODE_OFFSET)
        else:
            return Int(self._u32(STAT_MODE_OFFSET))

    def uid(self) -> Int:
        """The user ID of the owner."""
        return Int(self._u32(STAT_UID_OFFSET))

    def gid(self) -> Int:
        """The group ID of the owner."""
        return Int(self._u32(STAT_GID_OFFSET))

    def rdev(self) -> Int64:
        """The device ID, for files that are devices."""
        # Four bytes on Darwin, where the next four are padding before the
        # first `timespec`; eight on glibc.
        comptime if CompilationTarget.is_macos():
            return self._u32(STAT_RDEV_OFFSET)
        else:
            return self._u64(STAT_RDEV_OFFSET)

    def size(self) -> Int64:
        """The file size in bytes."""
        # Behind the `timespec` — four of them on Darwin, three on glibc,
        # which is the whole of the difference between the two offsets.
        return self._u64(STAT_SIZE_OFFSET)

    def blksize(self) -> Int64:
        """The preferred block size for I/O on this file."""
        # Four bytes on Darwin, where `st_flags` sits above it in the same
        # word; eight on x86-64, four on aarch64, whose `st_blksize` is an
        # int with the word's other half beside it.
        comptime if CompilationTarget.is_macos():
            return self._u32(STAT_BLKSIZE_OFFSET)
        comptime if CompilationTarget.is_arm() and not CompilationTarget.is_macos():
            return Int64(self._u32(STAT_BLKSIZE_OFFSET))
        return self._u64(STAT_BLKSIZE_OFFSET)

    def blocks(self) -> Int64:
        """How many 512-byte blocks the file occupies."""
        return self._u64(STAT_BLOCKS_OFFSET)

    def atime(self) -> Int64:
        """The seconds of the last access time."""
        # The `tv_sec` of `st_atimespec` on Darwin, of `st_atim` on glibc;
        # `tv_nsec` is the four bytes after it and is not read here.
        return self._u64(STAT_ATIME_OFFSET)

    def mtime(self) -> Int64:
        """The seconds of the last modification time."""
        return self._u64(STAT_MTIME_OFFSET)

    def ctime(self) -> Int64:
        """The seconds of the last status change."""
        # `st_birthtimespec` follows this one on Darwin, at offset 80, and
        # is read by no method here.
        return self._u64(STAT_CTIME_OFFSET)


def stat(pathname: c_ptr[UInt8], statbuf: c_ptr[Stat]) -> Int32:
    """Libc POSIX `stat` function.

    Args:
        pathname: A pathname to a file.
        statbuf: A pointer to a `stat` struct.

    Returns: 0 on success, or -1 with `errno` set.
    """
    return external_call["stat", Int32, c_ptr[UInt8], c_ptr[Stat]](
        pathname, statbuf
    )


def umask(mask: Int32) -> Int32:
    """Libc POSIX `umask` function.

    Args:
        mask: A mask to apply to file creation modes.

    Returns: The previous umask.
    """
    return external_call["umask", Int32, Int32](mask)


def utime(path: c_ptr[UInt8], times: c_ptr[utimbuf]) -> Int32:
    """Libc POSIX `utime` function.

    Args:
        path: A path to a file.
        times: A pointer to a `utimbuf` struct, that is to two times in
            seconds, the access time first. Not a `timeval`: that is what
            `utimes` takes, and the two are the same size, which is how a
            `timeval` came to be handed here and its microseconds read as
            the modified time.

    Returns: 0 on success, or -1 with `errno` set.
    """
    return external_call["utime", Int32, c_ptr[UInt8], c_ptr[utimbuf]](
        path, times
    )


struct timeval(TrivialRegisterPassable):
    """A C `struct timeval`: seconds plus microseconds.

    `tv_usec` is a 32-bit `suseconds_t` on Darwin and a 64-bit `long` on Linux,
    so it is stored in a full slot; zero the struct and it reads correctly on
    either platform.
    """

    var tv_sec: Int64
    var tv_usec: Int64


struct utimbuf(TrivialRegisterPassable):
    """A C `struct utimbuf`: the two times `utime` sets, both in seconds.

    It is not a `timeval`, though it is exactly as wide: `utime` takes
    this and `utimes` is the one that takes a `timeval`. Both are two
    8-byte fields, so handing one over where the other is meant is a
    call that compiles and that reads the second field as microseconds
    instead of as the modified time, which leaves `mtime` at whatever
    that came to.
    """

    var actime: Int64
    var modtime: Int64


def utimensat(
    fd: Int32, path: c_ptr[UInt8], times: c_ptr[timespec], flag: Int32
) -> Int32:
    """Libc POSIX `utimensat` function.

    Args:
        fd: A file descriptor.
        path: A path to a file.
        times: A pointer to a `timespec` struct.
        flag: A flag to modify the behavior of the function.

    Returns: 0 on success, or -1 with `errno` set.
    """
    return external_call[
        "utimensat", Int32, Int32, c_ptr[UInt8], c_ptr[timespec], Int32
    ](fd, path, times, flag)


def futimens(fd: Int32, times: c_ptr[timespec]) -> Int32:
    """Libc POSIX `futimens` function.

    Args:
        fd: A file descriptor.
        times: A pointer to a `timespec` struct.

    Returns: 0 on success, or -1 with `errno` set.
    """
    return external_call["futimens", Int32, Int32, c_ptr[timespec]](fd, times)


def mkfifo(path: c_ptr[UInt8], mode: c_int) -> c_int:
    """Libc POSIX `mkfifo` function.

    Args:
        path: Where to make it.
        mode: The permissions to give it, such as 0o644, before `umask`.

    Returns:
        0 on success. Otherwise -1 and `errno` is set.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/mkfifo.3.html).
        Fn signature: `int mkfifo(const char *path, mode_t mode)`.

        The mode is the one argument `open` cannot be trusted with on macOS
        — see `open` for why — but `mkfifo` is not variadic and takes it
        like any other argument, so it arrives on both platforms.
    """
    return external_call["mkfifo", c_int, c_ptr[UInt8], c_int](path, mode)


def mkfifoat(dirfd: c_int, path: c_ptr[UInt8], mode: c_int) -> c_int:
    """Libc POSIX `mkfifoat` function.

    Reference:
        https://man7.org/linux/man-pages/man3/mkfifo.3.html

    Description:
        The word that makes a pipe,
        named the way `openat` names:
        relative to the directory the
        number says, or, when the
        number says nowhere in
        particular, relative to where
        the asking stands. A bad
        directory number refuses the
        name.

    Args:
        dirfd: The directory the name
            is read from, or the
            number that says nowhere in
            particular.
        path: Where to make it, read
            as the number says.
        mode: The permissions to
            give it, before `umask`.

    Returns:
        0 on success, or -1 with
        `errno` set.
    """
    return external_call["mkfifoat", c_int, c_int, c_ptr[UInt8], c_int](
        dirfd, path, mode
    )


def utimes(path: c_ptr[UInt8], times: c_ptr[timeval]) -> Int32:
    """Libc POSIX `utimes` function.

    Description:
        Sets the two times on a file: when it was last read and when
        it was last written.

    Args:
        path: The file to set them on.
        times: Two `timeval`s, the first for reading and the second
            for writing, or a null pointer for both to be now.

    Returns:
        0 where they were set, and -1 where they were not, with
        `errno` saying why.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/utimes.3.html).
        Fn signature: `int utimes(const char *path,
            const struct timeval times[2])`.

        This is `utime` with microseconds on the end, which is what
        the `s` at the end of the name is for. Unlike `utime` it takes
        two of what it is given, and unlike `lutimes` it follows a
        link at the end of the path rather than setting the times on
        the link itself.

        `timeval` is bound in this module, and its `tv_usec` is kept
        in a full slot because the two platforms do not agree on how
        wide that is.
    """
    return external_call["utimes", Int32, c_ptr[UInt8], c_ptr[timeval]](
        path, times
    )


def lutimes(path: c_ptr[UInt8], times: c_ptr[timeval]) -> Int32:
    """Libc BSD `lutimes` function.

    Description:
        Sets the two times on a file, and on a link itself rather than
        on what it points at.

    Args:
        path: The file to set them on.
        times: Two `timeval`s, the first for reading and the second
            for writing, or a null pointer for both to be now.

    Returns:
        0 where they were set, and -1 where they were not, with
        `errno` saying why.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/lutimes.3.html).
        Fn signature: `int lutimes(const char *path,
            const struct timeval times[2])`.

        This is `utimes` that does not follow a link, which is the one
        way it is not that, and is what makes it the one for a path
        whose last step may be one: `utimes` would set the times on
        what the link points at, and this sets them on the link.
    """
    return external_call["lutimes", Int32, c_ptr[UInt8], c_ptr[timeval]](
        path, times
    )


def futimes(fd: Int32, times: c_ptr[timeval]) -> Int32:
    """Libc BSD `futimes` function.

    Description:
        Sets the two times on a file already open, by its descriptor.

    Args:
        fd: The descriptor of the file to set them on.
        times: Two `timeval`s, the first for reading and the second
            for writing, or a null pointer for both to be now.

    Returns:
        0 where they were set, and -1 where they were not, with
        `errno` saying why.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/futimes.3.html).
        Fn signature: `int futimes(int fd,
            const struct timeval times[2])`.

        This is `utimes` taking a descriptor rather than a path, which
        is what makes it the one where the file is already open: there
        is no name to be changed out from under it between the looking
        and the setting. `futimens` is the same thing in nanoseconds.
    """
    return external_call["futimes", Int32, Int32, c_ptr[timeval]](fd, times)


def fstatat(
    dirfd: Int32, pathname: c_ptr[UInt8], statbuf: c_ptr[Stat], flags: Int32
) -> Int32:
    """Libc POSIX `fstatat` function.

    Description:
        Asks after a file the way `stat` does, but takes the file
        relative to a directory that is open, rather than to this
        process's own working directory.

    Args:
        dirfd: The open directory the path is relative to, which is
            `AT_FDCWD` where it is relative to the working directory
            instead.
        pathname: The path to ask after.
        statbuf: The `Stat` to fill in, which is written to.
        flags: Which of the `AT_` names to ask by, or 0 for none.

    Returns:
        0 where the file was asked after, or -1 with `errno` saying
        why.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man2/fstatat.2.html).
        Fn signature: `int fstatat(int dirfd,
            const char *restrict pathname, struct stat *restrict buf,
            int flags)`.

        With `AT_FDCWD` in `dirfd` this is `stat` itself, and the two
        answer with the same row for the same file. Where a directory
        is given instead, the path is read from that directory even
        where the working directory is somewhere else, which is what
        makes this the one to call in a process that walks trees:
        `open` a directory once and ask after everything in it without
        building a path to each.

        `fstat` is the same question about a descriptor rather than
        about a path, and `lstat` is the one that asks after a link
        rather than after what it points at.
    """
    return external_call[
        "fstatat", Int32, Int32, c_ptr[UInt8], c_ptr[Stat], Int32
    ](dirfd, pathname, statbuf, flags)


# The asking for a `statx` row is by a mask of what is wanted, and
# the answer carries a mask of what it gave: the caller that wants
# the size and the birth time asks for those two and the row says
# which of what it holds is real. The bits are the kernel's, and
# Linux only -- there is no `statx` on Darwin to ask, and the
# struct's layout is the kernel's ABI, which is the same on the
# architectures this package is built for.
comptime STATX_TYPE: Int32 = 0x00000001
comptime STATX_MODE: Int32 = 0x00000002
comptime STATX_NLINK: Int32 = 0x00000004
comptime STATX_UID: Int32 = 0x00000008
comptime STATX_GID: Int32 = 0x00000010
comptime STATX_ATIME: Int32 = 0x00000020
comptime STATX_MTIME: Int32 = 0x00000040
comptime STATX_CTIME: Int32 = 0x00000080
comptime STATX_INO: Int32 = 0x00000100
comptime STATX_SIZE: Int32 = 0x00000200
comptime STATX_BLOCKS: Int32 = 0x00000400
comptime STATX_BTIME: Int32 = 0x00000800
comptime STATX_ALL: Int32 = 0x00000FFF


# The kernel's own layout, which no platform here is free to move:
# every member sits at the offset the kernel's table gives it, on
# both of the machines that ask, and `check-layouts` asks C for the
# ones that can be named.
comptime STATX_SLOTS: Int = 32
comptime STATX_MASK_OFFSET: Int = 0
comptime STATX_BLKSIZE_OFFSET: Int = 4
comptime STATX_ATTRIBUTES_OFFSET: Int = 8
comptime STATX_NLINK_OFFSET: Int = 16
comptime STATX_UID_OFFSET: Int = 20
comptime STATX_GID_OFFSET: Int = 24
comptime STATX_MODE_OFFSET: Int = 28
comptime STATX_INO_OFFSET: Int = 32
comptime STATX_SIZE_OFFSET: Int = 40
comptime STATX_BLOCKS_OFFSET: Int = 48
comptime STATX_ATTRIBUTES_MASK_OFFSET: Int = 56
comptime STATX_RDEV_MAJOR_OFFSET: Int = 128
comptime STATX_RDEV_MINOR_OFFSET: Int = 132
comptime STATX_DEV_MAJOR_OFFSET: Int = 136
comptime STATX_DEV_MINOR_OFFSET: Int = 140
comptime STATX_ATIME_OFFSET: Int = 64
comptime STATX_BTIME_OFFSET: Int = 80
comptime STATX_CTIME_OFFSET: Int = 96
comptime STATX_MTIME_OFFSET: Int = 112
comptime STATX_BYTES: Int = 256


struct Statx:
    """A C `struct statx`, which `statx` fills in, and the row that
    has what `struct stat` does not: the birth time of the file,
    which is the one clock of the four that starts when the file
    comes into being and does not move when it is written or
    renamed or told its permissions again.

    The layout is the kernel's and is one layout everywhere the
    kernel answers, so the offsets carry no platform branch: every
    member is read at the offset the table names. The bytes are
    held as slots, and a timestamp is eight bytes of seconds and
    four of nanoseconds with four the alignment leaves, sixteen
    in all. The width is the kernel's own 256, which is more than
    its fields fill: the device numbers come after the four
    timestamps, and what the tail holds is the kernel's to name
    in a version to come.
    """

    var _slots: Array[UInt64, STATX_SLOTS]

    def __init__(out self):
        """Zeroes all 256 bytes, which is what `memset` would leave
        behind: a row whose mask reads zero, which is the honest
        answer for nothing asked. The row is wider than its fields
        -- the last members sit at 140 and the width is 256 -- and
        the room in between is margin the kernel holds for fields
        it has not named yet, which a future answer may carry.
        """
        self._slots = Array[UInt64, STATX_SLOTS](fill=0)

    def _u16(self, off: Int) -> Int:
        """The two bytes at a two-aligned `off`, little-endian."""
        return Int((self._slots[off // 8] >> UInt64((off % 8) * 8)) & 0xFFFF)

    def _u32(self, off: Int) -> Int64:
        """The four bytes at a four-aligned `off`, little-endian."""
        return Int64(
            (self._slots[off // 8] >> UInt64((off % 8) * 8)) & 0xFFFFFFFF
        )

    def _u64(self, off: Int) -> Int64:
        """The eight bytes at an eight-aligned `off`, which is all of a slot."""
        return Int64(self._slots[off // 8])

    def mask(self) -> Int64:
        """The mask of what this row holds as truth."""
        return self._u32(STATX_MASK_OFFSET)

    def blksize(self) -> Int64:
        """The block size the file is read in."""
        return self._u32(STATX_BLKSIZE_OFFSET)

    def nlink(self) -> Int64:
        """How many hard links point at the file."""
        return self._u32(STATX_NLINK_OFFSET)

    def uid(self) -> Int:
        """The user ID of the owner."""
        return Int(self._u32(STATX_UID_OFFSET))

    def gid(self) -> Int:
        """The group ID of the owner."""
        return Int(self._u32(STATX_GID_OFFSET))

    def mode(self) -> Int:
        """The file type and permission bits."""
        return self._u16(STATX_MODE_OFFSET)

    def ino(self) -> Int64:
        """The file serial number, its inode."""
        return self._u64(STATX_INO_OFFSET)

    def size(self) -> Int64:
        """How many bytes the file holds."""
        return self._u64(STATX_SIZE_OFFSET)

    def blocks(self) -> Int64:
        """How many 512-byte blocks the file occupies."""
        return self._u64(STATX_BLOCKS_OFFSET)

    def atime(self) -> Int64:
        """The seconds of the last access time."""
        return self._u64(STATX_ATIME_OFFSET)

    def atime_nsec(self) -> Int:
        """The nanoseconds beside the last access time."""
        return Int(self._u32(STATX_ATIME_OFFSET + 8))

    def btime(self) -> Int64:
        """The seconds of the birth time, which no `struct stat` on
        Linux carries and which is the reason the wider row exists.
        """
        return self._u64(STATX_BTIME_OFFSET)

    def btime_nsec(self) -> Int:
        """The nanoseconds beside the birth time."""
        return Int(self._u32(STATX_BTIME_OFFSET + 8))

    def mtime(self) -> Int64:
        """The seconds of the last modification time."""
        return self._u64(STATX_MTIME_OFFSET)

    def mtime_nsec(self) -> Int:
        """The nanoseconds beside the last modification time."""
        return Int(self._u32(STATX_MTIME_OFFSET + 8))

    def ctime(self) -> Int64:
        """The seconds of the last status change."""
        return self._u64(STATX_CTIME_OFFSET)


def statx(
    dirfd: Int32,
    pathname: c_ptr[UInt8],
    flags: Int32,
    mask: Int32,
    statxbuf: c_ptr[Statx],
) -> Int32:
    """C library <sys/stat.h> function `statx`.

    Reference:
        https://man7.org/linux/man-pages/man2/statx.2.html

    Description:
        statx() asks after a file the way `fstatat` does -- a path
        relative to a directory, or `AT_FDCWD` -- and fills a wider
        row than `struct stat`: the birth time is in it, and every
        field beside it is 64 bits wide rather than the widths the
        two platforms split over.

    Args:
        dirfd: The open directory the path is relative to, which is
            `AT_FDCWD` where it is relative to the working directory
            instead.
        pathname: The path to ask after.
        flags: Which of the `AT_` names to ask by, or 0 for none:
            `AT_SYMLINK_NOFOLLOW` to ask after the link itself,
            `AT_EMPTY_PATH` to ask after the file `dirfd` is.
        mask: The mask of what is wanted, the `STATX_` bits or'd
            together, or `STATX_ALL` for the lot.
        statxbuf: The `Statx` to fill in, which is written to.

    Returns:
        0 where the file was asked after, or -1 with `errno` saying
        why.

    Notes:
        Linux-specific, and the mask is the part worth words for:
        the row that comes back carries its own mask, which says
        which fields the kernel filled and stands behind. Asking
        for the birth time does not promise the kernel knows it
        on the filesystem it sits in -- the answer's mask says
        whether the field is real, and a caller that reads a
        field the mask does not stand behind is reading whatever
        the buffer happened to hold.

        What is asked for is also what the kernel is told to
        fetch, and on a filesystem that answers only in part,
        asking for less is cheaper than asking for all of it --
        the mask is not just a filter on the answer but a limit
        on the work.
    """
    return external_call[
        "statx",
        Int32,
        Int32,
        c_ptr[UInt8],
        Int32,
        Int32,
        c_ptr[Statx],
    ](dirfd, pathname, flags, mask, statxbuf)


def futimesat(p0: c_int, p1: c_ptr[UInt8], p2: c_ptr[timeval]) -> c_int:
    """Libc C function `futimesat`.

    Prototype:
        int futimesat(int, const char *, const struct timeval *)

    Description:
        Changes the access and modification times of a path relative to a directory.

    Args:
        p0: The int C takes.
        p1: The const char * C takes.
        p2: The const struct timeval * C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "futimesat", c_int, c_int, c_ptr[UInt8], c_ptr[timeval]
        ](p0, p1, p2)
    else:
        return Int32(-1)
