# -----------------------------------
# author: llango
# email: rontomai@gmail.com
# github: github.com/llango
# ----------------------------------
from std.memory import Pointer
from std.ffi import external_call
from std.sys import CompilationTarget
from libc.constant import AT_FDCWD, c_int, c_ptr, c_uint, c_void
from libc.sys.socket import iovec


# What `open` is given. The three access modes are the same everywhere and
# almost nothing else is: both number the flags from bit 0 and assign them
# differently, so O_CREAT is 64 here and 512 there, and O_APPEND is 1024 here
# and 8 there. The Linux values were read out of <fcntl.h> and the Darwin ones
# out of XNU's bsd/sys/fcntl.h. Three are Linux's own and have no number on
# Darwin at all.
#
# Four of the Linux numbers are the x86-64 ones alone, because the ARM ABI
# inherited its fcntl.h from 32-bit ARM and numbers those four differently:
# O_DIRECTORY is 040000 there and 0200000 on x86-64, O_NOFOLLOW is the other
# way round, O_DIRECT swaps with O_DIRECTORY's x86-64 bit, and O_TMPFILE is
# O_DIRECTORY added to its own bit, so it moves with it. `check-constants`
# reads the header on every machine in the matrix, which is where this was
# found.
comptime O_RDONLY: Int32 = 0
comptime O_WRONLY: Int32 = 1
comptime O_RDWR: Int32 = 2
comptime O_ACCMODE: Int32 = 3
comptime O_CREAT: Int32 = 512 if CompilationTarget.is_macos() else 64
comptime O_EXCL: Int32 = 2048 if CompilationTarget.is_macos() else 128
comptime O_NOCTTY: Int32 = 131072 if CompilationTarget.is_macos() else 256
comptime O_TRUNC: Int32 = 1024 if CompilationTarget.is_macos() else 512
comptime O_APPEND: Int32 = 8 if CompilationTarget.is_macos() else 1024
comptime O_NONBLOCK: Int32 = 4 if CompilationTarget.is_macos() else 2048
comptime O_DSYNC: Int32 = 4194304 if CompilationTarget.is_macos() else 4096
comptime O_DIRECTORY: Int32 = 1048576 if CompilationTarget.is_macos() else (
    Int32(16384) if (
        CompilationTarget.is_linux() and CompilationTarget.is_arm()
    ) else 65536
)
comptime O_NOFOLLOW: Int32 = 256 if CompilationTarget.is_macos() else (
    Int32(32768) if (
        CompilationTarget.is_linux() and CompilationTarget.is_arm()
    ) else 131072
)
comptime O_CLOEXEC: Int32 = 16777216 if CompilationTarget.is_macos() else 524288
comptime O_SYNC: Int32 = 128 if CompilationTarget.is_macos() else 1052672
# Linux's own: Darwin's <fcntl.h> has no number for these.
comptime O_DIRECT: Int32 = Int32(65536) if (
    CompilationTarget.is_linux() and CompilationTarget.is_arm()
) else 16384
comptime O_NOATIME: Int32 = 262144
comptime O_PATH: Int32 = 2097152

# The `fcntl` commands. The first five are the same on both platforms, and the
# rest are not: Linux numbers the lock commands 5, 6 and 7 and the ownership
# ones 8 and 9, where Darwin does it the other way round.
comptime F_DUPFD: Int32 = 0
comptime F_GETFD: Int32 = 1
comptime F_SETFD: Int32 = 2
comptime F_GETFL: Int32 = 3
comptime F_SETFL: Int32 = 4
comptime F_GETLK: Int32 = 7 if CompilationTarget.is_macos() else 5
comptime F_SETLK: Int32 = 8 if CompilationTarget.is_macos() else 6
comptime F_SETLKW: Int32 = 9 if CompilationTarget.is_macos() else 7
comptime F_GETOWN: Int32 = 5 if CompilationTarget.is_macos() else 9
comptime F_SETOWN: Int32 = 6 if CompilationTarget.is_macos() else 8

# What a descriptor's own flags can be, and what a lock is asked to be. Both
# the same on the two platforms.
comptime FD_CLOEXEC: Int32 = 1
comptime F_RDLCK: Int32 = 1 if CompilationTarget.is_macos() else 0
comptime F_UNLCK: Int32 = 2
comptime F_WRLCK: Int32 = 3 if CompilationTarget.is_macos() else 1

# What `flock` is given, also the same on both.
comptime LOCK_SH: Int32 = 1
comptime LOCK_EX: Int32 = 2
comptime LOCK_NB: Int32 = 4
comptime LOCK_UN: Int32 = 8

# What `lockf` is asked for. The same numbers on both platforms.
comptime F_ULOCK: Int32 = 0
comptime F_LOCK: Int32 = 1
comptime F_TLOCK: Int32 = 2
comptime F_TEST: Int32 = 3

# Linux's own, and glibc only says so under _GNU_SOURCE: Darwin's <fcntl.h>
# has no O_TMPFILE. The number is its own bit added to O_DIRECTORY, so it
# moves where O_DIRECTORY moves.
comptime O_TMPFILE: Int32 = Int32(4210688) if (
    CompilationTarget.is_linux() and CompilationTarget.is_arm()
) else 4259840


def creat64(path: c_ptr[UInt8], mode: UInt32) -> Int32:
    """Libc GNU `creat64` function.

    Reference:
        https://man7.org/linux/man-pages/man3/creat.3p.html

    Description:
        The asking `creat` says, said in the
        wide word: the file the asking names is
        laid down for writing, and the wide
        word is what the offset is counted in.
        On this machine the wide word says it
        in the same room, and the word is the
        saying's own keeping -- Darwin's
        library has no call that says it, and
        `creat` is what to say.

    Args:
        path: A path to a file.
        mode: A mode to open the file with.

    Returns:
        A File Descriptor. Otherwise -1 and
        `errno` is set.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["creat64", Int32, c_ptr[UInt8], UInt32](path, mode)
    else:
        return -1


def fallocate(fd: Int32, mode: Int32, offset: Int, len: Int) -> Int32:
    """Libc GNU `fallocate` function.

    Reference:
        https://man7.org/linux/man-pages/man2/fallocate.2.html

    Prototype:
        int fallocate(int fd, int mode, off_t offset, off_t len)

    Description:
        The word `posix_fallocate` says, said
        again with a word of how: what is
        between the offset and the length is
        made the file's own, and the mode says
        whether the file reads as the room it
        keeps -- zero says the file grows to
        hold it, and one
        says the room is kept without the file
        reading as a byte longer. The word is
        the kernel's own, and Darwin's library
        has no call that says it. Unlike most
        of the sayings, this one does not say
        why by `errno` -- the number it returns
        is the saying itself.

    Args:
        fd: The descriptor the room is kept
            for.
        mode: 0 to let the file read as the
            room, or 1 to keep the room without
            growing the file.
        offset: Where the kept room begins.
        len: How many bytes the room is kept
            for.

    Returns:
        0 on success, or the number of what
        went wrong, said in place of `errno`.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fallocate", Int32, Int32, Int32, Int, Int](
            fd, mode, offset, len
        )
    else:
        return -1


# The six sayings of what a file will be read as. Both platforms give the
# same numbers, so these need no reading at the offset of whoever is
# compiling.
comptime POSIX_FADV_NORMAL: Int32 = 0
comptime POSIX_FADV_RANDOM: Int32 = 1
comptime POSIX_FADV_SEQUENTIAL: Int32 = 2
comptime POSIX_FADV_WILLNEED: Int32 = 3
comptime POSIX_FADV_DONTNEED: Int32 = 4
comptime POSIX_FADV_NOREUSE: Int32 = 5


def posix_fallocate(fd: Int32, offset: Int, len: Int) -> Int32:
    """Libc POSIX `posix_fallocate` function.

    Reference:
        https://man7.org/linux/man-pages/man3/posix_fallocate.3.html

    Prototype:
        int posix_fallocate(int fd, off_t offset, off_t len)

    Description:
        The word that says the room of a file is
        kept: the bytes between the offset and
        the length are made the file's own, and
        a reading that goes past what was
        written is answered with nothing, which
        is what a kept room reads as. Unlike
        most of the sayings, this one does not
        say why by `errno` -- the number it
        returns is the saying itself.

    Args:
        fd: The descriptor the room is kept
            for.
        offset: Where the kept room begins.
        len: How many bytes the room is kept
            for.

    Returns:
        0 on success, or the number of what
        went wrong, said in place of `errno`.
    """
    return external_call["posix_fallocate", Int32, Int32, Int, Int](
        fd, offset, len
    )


def posix_fadvise(fd: Int32, offset: Int, len: Int, advice: Int32) -> Int32:
    """Libc POSIX `posix_fadvise` function.

    Reference:
        https://man7.org/linux/man-pages/man3/posix_fadvise.3.html

    Prototype:
        int posix_fadvise(int fd, off_t offset, off_t len, int advice)

    Description:
        The word that tells the system how the file at the descriptor
        will be read: one piece after another, at random, all of it
        soon, or none of it again. It is a saying, not a command: the
        file is read the same whatever is said, and the answer says
        whether the saying was taken.

    Args:
        fd: The descriptor the saying is about.
        offset: Where the saying begins.
        len: How much of the file the saying covers; zero says all of
            it from the offset.
        advice: One of the six numbers above.

    Returns:
        0 when the saying was taken. Unlike most of the sayings, this
        one does not put why in `errno` -- the number it returns is
        the saying itself, which is a wrong descriptor or an advice
        the system does not know when it is not zero.

        This saying is glibc's own: Darwin's library has no symbol
        behind it, and the answer there is -1 for every asking.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["posix_fadvise", Int32, Int32, Int, Int, Int32](
            fd, offset, len, advice
        )
    else:
        return -1


def creat(path: c_ptr[UInt8], mode: UInt32) -> Int32:
    """Libc POSIX `creat` function.

    Args:
        path: A path to a file.
        mode: A mode to open the file with.

    Returns:
        A File Descriptor. Otherwise -1 and `errno` is set.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/creat.3p.html).
        Fn signature: `int creat(const char *path, mode_t mode)`.
    """
    return external_call["creat", Int32, c_ptr[UInt8], UInt32](path, mode)


def fcntl(fildes: Int32, cmd: Int32, arg: Int32) -> Int32:
    """Libc POSIX `fcntl` function, with the argument the call always takes.

    C's is variadic and `external_call` wants each type written out, so what
    is bound is the int-argument form: it covers `F_GETFD` and `F_GETFL`,
    which are the two that ask a descriptor what is set on it, and the
    commands that set something. A command that wants a pointer, a lock or
    a descriptor to fill in has nothing here to give it one.

    There is no two-argument form, and the reason is not C's. C does not
    mind being called with two, and the commands that read nothing are
    happy that way -- but a program that makes both calls cannot be built:
    one symbol ends up declared twice with two different signatures, and
    the compiler stops with `existing function with conflicting signature`
    when the module is lowered rather than at the second call. So there is
    one form, every command is given three arguments, and the ones that
    read nothing are given 0. `F_GETFD` and `F_GETFL` are asked that way
    in the tests.

    On Apple silicon the value in that third argument does not arrive, and
    the reason is the ABI rather than the command: arm64 hands a variadic
    callee its anonymous arguments on the stack, `external_call` emits a
    call whose arguments are all in registers, and what the callee reads is
    a stack slot nobody wrote. A `F_SETFL` made that way returns 0 and the
    flag is not there afterwards -- `F_GETFL` came back without it when
    this was asked on a runner -- so a command that *sets* something
    arrives only where the slot happens to hold what was meant. The
    commands that only read are unaffected, because they never look at the
    argument at all.

    Args:
        fildes: A File Descriptor to ask about, or to set something on.
        cmd: A command to execute.
        arg: What the command works on, a flags word for `F_SETFL`, and
            ignored by the commands that take nothing -- 0 is the honest
            thing to pass to those.

    Returns:
        Whatever the command asked for, which is a different thing each
        time: duplicating answers with the new descriptor, asking for the
        flags answers with them, and the commands that only set something
        answer 0 for having done it. Only -1 is failure, with `errno` set.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/fcntl.3p.html).
        Fn signature: `int fcntl(int fildes, int cmd, ...)`.
    """
    return external_call["fcntl", Int32, Int32, Int32, Int32](fildes, cmd, arg)


def open(path: c_ptr[UInt8], oflag: Int32) -> Int32:
    """Libc POSIX `open` function.

    Args:
        path: A path to a file.
        oflag: A flag to open the file with.

    Returns:
        A File Descriptor. Otherwise -1 and `errno` is set.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/open.3p.html).
        Fn signature: `int open(const char *path, int oflag, ...)`.
    """
    return external_call["openat", Int32, Int32, c_ptr[UInt8], Int32, Int32](
        AT_FDCWD, path, oflag, 0
    )


def open(path: c_ptr[UInt8], oflag: Int32, mode: Int32) -> Int32:
    """Libc POSIX `open`, with the mode that `O_CREAT` and `O_TMPFILE` need.

    Args:
        path: A path to a file.
        oflag: A flag to open the file with.
        mode: The permissions to create the file with, such as 0o644.

    Returns:
        A File Descriptor. Otherwise -1 and `errno` is set.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/open.3p.html).
        Fn signature: `int open(const char *path, int oflag, ...)`.

        C's `open` is variadic, and it reads the mode whether a creating flag
        is set or not, so the two-argument form is unusable with `O_CREAT`.
        Two things follow, and both are why these call `openat` instead: two
        `external_call`s under the one name do not agree on a signature, and
        arm64 Darwin passes variadic arguments on the stack, which an external
        call cannot express at all.

        `openat` takes the same arguments with the directory descriptor in
        front, so `open(path, oflag, mode)` is `openat(AT_FDCWD, path, oflag,
        mode)`. That is an improvement and not a cure, `openat` being
        variadic in the same way: on macOS the mode does not arrive, and a
        file asked for with 0o644 came out as 0o150, which is no umask of
        0o644 but a different number — whatever was on the stack where the
        argument should have been. Ask with `fchmod` afterwards when the
        permissions matter, which is what the test for this does.
    """
    return external_call["openat", Int32, Int32, c_ptr[UInt8], Int32, Int32](
        AT_FDCWD, path, oflag, mode
    )


def openat(fd: Int32, path: c_ptr[UInt8], oflag: Int32) -> Int32:
    """Libc POSIX `openat` function.

    Description:
        Opens `path` relative to a directory rather than to where the
        process stands, `fd` being that directory's descriptor. `open` is
        the special case of this where nothing is given to be relative to.

    Args:
        fd: A File Descriptor to open the file with.
        path: A path to a file.
        oflag: A flag to open the file with.

    Returns:
        A File Descriptor. Otherwise -1 and `errno` is set.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/open.3p.html).
        Fn signature: `int openat(int fd, const char *path, int oflag, ...)`.
    """
    return external_call["openat", Int32, Int32, c_ptr[UInt8], Int32, Int32](
        fd, path, oflag, 0
    )


def openat(fd: Int32, path: c_ptr[UInt8], oflag: Int32, mode: Int32) -> Int32:
    """Libc POSIX `openat`, with the mode that `O_CREAT` needs.

    Args:
        fd: A File Descriptor to open the file with.
        path: A path to a file.
        oflag: A flag to open the file with.
        mode: The permissions to create the file with, such as 0o644.

    Returns:
        A File Descriptor. Otherwise -1 and `errno` is set.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/open.3p.html).
        Fn signature: `int openat(int fd, const char *path, int oflag, ...)`.

        Variadic, and so is `open`, and the mode is the argument after the
        named ones: on macOS it does not arrive, and the file comes out with
        whatever was on the stack instead. `fchmod` afterwards is the way to
        be sure of the permissions. `open` says more about this.
    """
    return external_call["openat", Int32, Int32, c_ptr[UInt8], Int32, Int32](
        fd, path, oflag, mode
    )


def lockf(fd: Int32, cmd: Int32, len: Int64) -> Int32:
    """Libc POSIX `lockf` function.

    Reference:
        https://man7.org/linux/man-pages/man3/lockf.3.html

    Description:
        lockf() takes a lock on part of an open file, gives one up, or asks
        whether one is free.

    Args:
        fd: A descriptor for the file, which has to be open for writing to
            take a lock on it.
        cmd: `F_LOCK` to take one and wait, `F_TLOCK` to take one and fail
            instead of waiting, `F_ULOCK` to give it up, or `F_TEST` to ask
            whether it is free.
        len: How many bytes from the current position, which can be
            negative to reach backwards, or 0 for the rest of the file.

    Returns:
        0 on success, -1 on error with `errno` set. `F_TEST` answers 0 when
        the range is free and -1 when somebody has it.

    Notes:
        This is `fcntl` over the same locks, with `F_LOCK` meaning wait and
        `F_TLOCK` meaning do not. The lock belongs to the file and not to
        the descriptor, so closing any descriptor for the file lets go of
        every lock this process holds on it.
    """
    return external_call["lockf", Int32, Int32, Int32, Int64](fd, cmd, len)


def flock(fd: Int32, operation: Int32) -> Int32:
    """Libc BSD `flock` function.

    Reference:
        https://man7.org/linux/man-pages/man2/flock.2.html

    Args:
        fd: A descriptor for the file to lock, which only has to be open.
        operation: `LOCK_SH` for a lock shared with other readers,
            `LOCK_EX` for one nobody else may hold, `LOCK_UN` to give it
            up, and `LOCK_NB` added to either of the first two to fail
            rather than wait.

    Returns:
        0 where the lock was taken or given up, or -1 with `errno` set —
        `EWOULDBLOCK` for `LOCK_NB` when somebody else has it.

    Notes:
        A whole-file lock, and a different thing from `lockf` even
        though both are advisory: this one is taken on the open file and
        not on a range of it, and it is given up by closing the
        descriptor or by asking for `LOCK_UN`.

        It belongs to the open file rather than to the process, which is
        where it differs from `lockf` in the other direction: two
        descriptors opened separately on the same path are two things
        that can refuse each other, while two descriptors for the same
        open file share the lock they have.
    """
    return external_call["flock", Int32, Int32, Int32](fd, operation)


# What the flags are worth. The move one is a hint the kernel has
# taken to ignoring -- pages have gone the way it asks for years --
# and the gift one is vmsplice's own: a page handed over that the
# caller promises not to touch again.
comptime SPLICE_F_MOVE: UInt32 = 1
comptime SPLICE_F_NONBLOCK: UInt32 = 2
comptime SPLICE_F_MORE: UInt32 = 4
comptime SPLICE_F_GIFT: UInt32 = 8
comptime SYNC_FILE_RANGE_WAIT_BEFORE: UInt32 = 1
comptime SYNC_FILE_RANGE_WRITE: UInt32 = 2
comptime SYNC_FILE_RANGE_WAIT_AFTER: UInt32 = 4


def splice(
    fd_in: Int32,
    off_in: c_ptr[Int64],
    fd_out: Int32,
    off_out: c_ptr[Int64],
    count: UInt64,
    flags: UInt32,
) -> Int:
    """Libc Linux `splice` function.

    Reference:
        https://man7.org/linux/man-pages/man2/splice.2.html

    Description:
        splice() moves count bytes from the file associated with fd_in to
        the file associated with fd_out, through a pipe the kernel owns:
        at least one of the two ends has to be the pipe, and the bytes
        the pipe holds are handed over rather than copied -- nothing
        comes up to the caller and nothing goes back down.

    Args:
        fd_in: The file to move bytes out of, one end of the pipe
            being moved through.
        off_in: Where the position to move from is, and where the
            position that was moved to is put back; null means the
            file's own position is used and advanced instead.
        fd_out: The file to move bytes into, the other end of the pipe
            the bytes go through.
        off_out: The same, for the file being written.
        count: Number of bytes to move.
        flags: `SPLICE_F_NONBLOCK` for the ends that would otherwise
            wait, `SPLICE_F_MORE` to tell the kernel there is more of
            this coming, `SPLICE_F_MOVE` for the hint the kernel has
            taken to ignoring, in any combination.

    Returns:
        How many bytes were moved, or -1 with `errno` set.

    Notes:
        Linux-specific, which the man page says on its first line:
        there is nothing on the other side to call.

        One end has to be the pipe. Two regular files are not
        spliced together by this call -- that is what
        `copy_file_range` is for, which needs no pipe and no pages
        in one on the way through.

        An empty pipe answers zero rather than waiting, and a zero
        from this call is not a failure: it is the pipe having
        nothing to hand over, the way a read at the end of a file
        is not one either.
    """
    return external_call[
        "splice", Int, Int32, c_ptr[Int64], Int32, c_ptr[Int64], UInt64, UInt32
    ](fd_in, off_in, fd_out, off_out, count, flags)


def vmsplice(
    fd: Int32, iov: c_ptr[iovec], nr_segs: UInt64, flags: UInt32
) -> Int:
    """Libc Linux `vmsplice` function.

    Reference:
        https://man7.org/linux/man-pages/man2/vmsplice.2.html

    Description:
        vmsplice() puts the caller's own memory into the pipe the
        descriptor fd opens: the pages the iovec names are handed to
        the kernel to be the pipe's contents, rather than copied into
        what the pipe already holds.

    Args:
        fd: A descriptor for the pipe the pages are put into.
        iov: The pieces of the caller's memory to put there, where
            each starts and how long it is.
        nr_segs: How many pieces the iovec holds.
        flags: `SPLICE_F_GIFT` to promise the pages are not touched
            again, which lets the kernel keep them rather than copy
            them; the rest of the flags say nothing here.

    Returns:
        How many bytes were put into the pipe, or -1 with `errno`
        set.

    Notes:
        Linux-specific, and the giving is the part worth having
        words for: what the kernel does with a gifted page is its
        own business from then on, and a caller who keeps writing
        through it is changing what the pipe holds behind the
        reader's back. The pages a caller means to keep are better
        handed over without the gift, and the copy that costs is
        the copy that keeps.

        A read end takes instead of gives: `vmsplice` on the read
        end of a pipe fills the caller's pages from what the pipe
        holds, which is the same moving in the other direction.
    """
    return external_call["vmsplice", Int, Int32, c_ptr[iovec], UInt64, UInt32](
        fd, iov, nr_segs, flags
    )


def tee(fd_in: Int32, fd_out: Int32, count: UInt64, flags: UInt32) -> Int:
    """Libc Linux `tee` function.

    Reference:
        https://man7.org/linux/man-pages/man2/tee.2.html

    Description:
        tee() copies count bytes from one pipe to another, and what
        it copies stays where it was: the pipe read from holds its
        bytes still, and the pipe written to holds a copy of them,
        with nothing coming up to the caller in between.

    Args:
        fd_in: The pipe to copy from, which keeps what it holds.
        fd_out: The pipe to copy into, which has to have room.
        count: Number of bytes to copy.
        flags: `SPLICE_F_NONBLOCK` for the pipes that would
            otherwise wait; the rest say nothing here.

    Returns:
        How many bytes were copied, or -1 with `errno` set.

    Notes:
        Linux-specific, and the keeping is the whole of it: `splice`
        moves what it takes and the pipe read from is emptier for
        it, where `tee` leaves the source exactly as it stood --
        which is how one pipe's contents get handed to two readers
        without the caller ever holding the bytes.

        Both ends have to be pipes. There is no file form of this
        one, and no `tee` for a regular file at either end.
    """
    return external_call["tee", Int, Int32, Int32, UInt64, UInt32](
        fd_in, fd_out, count, flags
    )


def pipe2(pipefd: c_ptr[Int32], flags: Int32) -> Int32:
    """C library <unistd.h> function `pipe2`.

    Reference:
        https://man7.org/linux/man-pages/man2/pipe.2.html

    Description:
        A pipe made with its flags set as it is made: the pair of
        descriptors written where the caller points, and the flag
        word -- close on exec, non-blocking reads -- applied by the
        making itself, before anything can read or write, rather
        than after.

    Args:
        pipefd: Where the pair is written, the reading end first
            and the writing end second.
        flags: The word of flags the making applies: `O_CLOEXEC`
            so both ends are closed when a program is exec'd, and
            `O_NONBLOCK` so a read of nothing is answered with
            `EAGAIN` rather than waiting.

    Returns:
        0 on success, -1 with `errno` saying why.

    Notes:
        The wrapper has been in the C library since 2.9. What it
        adds over `pipe` is the word: the same two descriptors
        come back either way, and the flags a caller sets with
        `pipe` and then `fcntl` are set in the gap between the
        two calls, which is a gap another thread can race a
        `fork` and an `exec` through -- the flags in `pipe2`
        are set before the descriptors exist to be raced for,
        which is the reason the word is worth having.

        The reading end lands first and the writing end second,
        whatever the caller's buffer says the order should be.
    """
    return external_call["pipe2", Int32, c_ptr[Int32], Int32](pipefd, flags)


def sync_file_range(
    fd: Int32,
    offset: Int64,
    nbytes: Int64,
    flags: UInt32,
) -> Int32:
    """C library <fcntl.h> function `sync_file_range`.

        int sync_file_range(int fd, off64_t offset, off64_t nbytes,
            unsigned int flags)

    Reference:
        https://man7.org/linux/man-pages/man2/sync_file_range.2.html

    Description:
        Asks for the bytes of `fd` between `offset` and
        `offset + nbytes` to be seen to, in the ways the flag
        word says: wait for the writing already asked for,
        ask for the writing, and wait for the writing this
        asking made -- all three together being the whole of
        what `fdatasync` does of the middle of a file, without
        the metadata a caller may not be waiting for. The word
        is Linux's own, and Darwin has no call that takes it.

    Args:
        fd: A file opened for writing.
        offset: Where the bytes start.
        nbytes: How many bytes the asking is of.
        flags: Which of the waitings and askings to do.

    Returns:
        0 on success, or -1 on error with `errno` set.
    """
    return external_call["sync_file_range", Int32, Int32, Int64, Int64, UInt32](
        fd, offset, nbytes, flags
    )


def name_to_handle_at(
    dirfd: Int32,
    pathname: c_ptr[UInt8],
    handle: c_ptr[c_void],
    mount_id: c_ptr[Int32],
    flags: Int32,
) -> Int32:
    """C library <fcntl.h> function `name_to_handle_at`.

        int name_to_handle_at(int dirfd, const char *pathname,
            struct file_handle *handle, int *mount_id, int flags)

    Reference:
        https://man7.org/linux/man-pages/man2/open_by_handle_at.2.html

    Description:
        A handle said of a file, kept by the filesystem
        itself -- not a saying the caller makes, but the
        filesystem's own name of the file, as long as the
        filesystem says. How long that is is asked with a
        room too small, which the asking refuses with
        `errno` saying so and the size said in `handle_bytes`
        where the answer will fit. Which mount the file is on
        is said beside it, for the saying back by handle is
        made on the mount the handle came from. The word is
        Linux's own, and Darwin has no call that takes it.

    Args:
        dirfd: The directory the saying is looked for in, or
            `AT_FDCWD` for the caller's own.
        pathname: The saying of the file.
        handle: The room for the handle, led by `handle_bytes`
            and `handle_type`.
        mount_id: Where the mount's own number is said.
        flags: The words the asking is said with.

    Returns:
        0 on success, or -1 on error with `errno` set.
    """
    return external_call[
        "name_to_handle_at",
        Int32,
        Int32,
        c_ptr[UInt8],
        c_ptr[c_void],
        c_ptr[Int32],
        Int32,
    ](dirfd, pathname, handle, mount_id, flags)


def open_by_handle_at(
    mount_fd: Int32, handle: c_ptr[c_void], flags: Int32
) -> Int32:
    """C library <fcntl.h> function `open_by_handle_at`.

        int open_by_handle_at(int mount_fd, struct file_handle *handle,
            int flags)

    Reference:
        https://man7.org/linux/man-pages/man2/open_by_handle_at.2.html

    Description:
        What `open` does of a path, said by way of the
        handle the filesystem itself keeps -- the file on
        the mount `mount_fd` opens that the handle is the
        name of, said without a path at all. The saying
        back is the cap the kernel keeps for the privileged,
        and a caller without it is refused. The word is
        Linux's own, and Darwin has no call that takes it.

    Args:
        mount_fd: Any file or directory on the mount the
            handle came from.
        handle: The handle the filesystem said.
        flags: The words the opening is said with.

    Returns:
        A descriptor, or -1 on error with `errno` set.
    """
    return external_call[
        "open_by_handle_at", Int32, Int32, c_ptr[c_void], Int32
    ](mount_fd, handle, flags)
