from libc.sys.stat import timeval

# -----------------------------------
# author: llango
# email: rontomai@gmail.com
# github: github.com/llango
# ----------------------------------
from std.ffi import external_call
from libc.utils import null_ptr
from std.sys import CompilationTarget
from std.memory import Pointer
from libc.constant import (
    c_int,
    c_long,
    c_ptr,
    c_size_t,
    c_uint,
    c_ulong,
    c_void,
)
from libc.constant import (
    c_int,
    c_uint,
    c_ulong,
    c_ushort,
    c_size_t,
    c_ptr,
    c_void,
)


# The number `syscall` takes for `getpid`. Linux numbers it 39 and
# Darwin 20.
# The number is the machine's own table's: 39 on x86-64, 172 on aarch64
# (whose syscall table is the asm-generic numbering), 20 on Darwin. The
# third machine is what read the header.
comptime SYS_getpid: Int64 = 20 if CompilationTarget.is_macos() else (
    Int64(172) if (
        CompilationTarget.is_linux() and CompilationTarget.is_arm()
    ) else 39
)


# Which knob `sysconf` is asked about. Every one of the eighty both
# platforms have is numbered differently on each: glibc counts them from
# 0 in the order POSIX lists them, XNU from 1 in an order of its own, so
# `_SC_ARG_MAX` is 0 here and 1 there, `_SC_PAGESIZE` 30 and 29, and
# `_SC_NPROCESSORS_ONLN` 84 and 58. Nothing agrees, which is why a
# caller asking `sysconf` about anything has to be given the name.
#
# C spells these with a leading underscore, which makes a name private to
# a Mojo module, so it is `SC_ARG_MAX` here.
#
# `_SC_AVPHYS_PAGES` is left out: glibc has it and XNU does not, and a
# knob that only one side answers is a knob this package would be
# claiming to bind.
comptime SC_2_CHAR_TERM: Int32 = 20 if CompilationTarget.is_macos() else 95
comptime SC_2_C_BIND: Int32 = 18 if CompilationTarget.is_macos() else 47
comptime SC_2_C_DEV: Int32 = 19 if CompilationTarget.is_macos() else 48
comptime SC_2_FORT_DEV: Int32 = 21 if CompilationTarget.is_macos() else 49
comptime SC_2_FORT_RUN: Int32 = 22 if CompilationTarget.is_macos() else 50
comptime SC_2_LOCALEDEF: Int32 = 23 if CompilationTarget.is_macos() else 52
comptime SC_2_SW_DEV: Int32 = 24 if CompilationTarget.is_macos() else 51
comptime SC_2_UPE: Int32 = 25 if CompilationTarget.is_macos() else 97
comptime SC_2_VERSION: Int32 = 17 if CompilationTarget.is_macos() else 46
comptime SC_AIO_LISTIO_MAX: Int32 = 42 if CompilationTarget.is_macos() else 23
comptime SC_AIO_MAX: Int32 = 43 if CompilationTarget.is_macos() else 24
comptime SC_AIO_PRIO_DELTA_MAX: Int32 = 44 if CompilationTarget.is_macos() else 25
comptime SC_ARG_MAX: Int32 = 1 if CompilationTarget.is_macos() else 0
comptime SC_ASYNCHRONOUS_IO: Int32 = 28 if CompilationTarget.is_macos() else 12
comptime SC_ATEXIT_MAX: Int32 = 107 if CompilationTarget.is_macos() else 87
comptime SC_BC_BASE_MAX: Int32 = 9 if CompilationTarget.is_macos() else 36
comptime SC_BC_DIM_MAX: Int32 = 10 if CompilationTarget.is_macos() else 37
comptime SC_BC_SCALE_MAX: Int32 = 11 if CompilationTarget.is_macos() else 38
comptime SC_BC_STRING_MAX: Int32 = 12 if CompilationTarget.is_macos() else 39
comptime SC_CHILD_MAX: Int32 = 2 if CompilationTarget.is_macos() else 1
comptime SC_CLK_TCK: Int32 = 3 if CompilationTarget.is_macos() else 2
comptime SC_COLL_WEIGHTS_MAX: Int32 = 13 if CompilationTarget.is_macos() else 40
comptime SC_DELAYTIMER_MAX: Int32 = 45 if CompilationTarget.is_macos() else 26
comptime SC_EXPR_NEST_MAX: Int32 = 14 if CompilationTarget.is_macos() else 42
comptime SC_FSYNC: Int32 = 38 if CompilationTarget.is_macos() else 15
comptime SC_GETGR_R_SIZE_MAX: Int32 = 70 if CompilationTarget.is_macos() else 69
comptime SC_GETPW_R_SIZE_MAX: Int32 = 71 if CompilationTarget.is_macos() else 70
comptime SC_HOST_NAME_MAX: Int32 = 72 if CompilationTarget.is_macos() else 180
comptime SC_IOV_MAX: Int32 = 56 if CompilationTarget.is_macos() else 60
comptime SC_JOB_CONTROL: Int32 = 6 if CompilationTarget.is_macos() else 7
comptime SC_LINE_MAX: Int32 = 15 if CompilationTarget.is_macos() else 43
comptime SC_LOGIN_NAME_MAX: Int32 = 73 if CompilationTarget.is_macos() else 71
comptime SC_MAPPED_FILES: Int32 = 47 if CompilationTarget.is_macos() else 16
comptime SC_MEMLOCK: Int32 = 30 if CompilationTarget.is_macos() else 17
comptime SC_MEMLOCK_RANGE: Int32 = 31 if CompilationTarget.is_macos() else 18
comptime SC_MEMORY_PROTECTION: Int32 = 32 if CompilationTarget.is_macos() else 19
comptime SC_MESSAGE_PASSING: Int32 = 33 if CompilationTarget.is_macos() else 20
comptime SC_MQ_OPEN_MAX: Int32 = 46 if CompilationTarget.is_macos() else 27
comptime SC_MQ_PRIO_MAX: Int32 = 75 if CompilationTarget.is_macos() else 28
comptime SC_NGROUPS_MAX: Int32 = 4 if CompilationTarget.is_macos() else 3
comptime SC_NPROCESSORS_CONF: Int32 = 57 if CompilationTarget.is_macos() else 83
comptime SC_NPROCESSORS_ONLN: Int32 = 58 if CompilationTarget.is_macos() else 84
comptime SC_OPEN_MAX: Int32 = 5 if CompilationTarget.is_macos() else 4
comptime SC_PAGESIZE: Int32 = 29 if CompilationTarget.is_macos() else 30
comptime SC_PHYS_PAGES: Int32 = 200 if CompilationTarget.is_macos() else 85
comptime SC_PRIORITIZED_IO: Int32 = 34 if CompilationTarget.is_macos() else 13
comptime SC_PRIORITY_SCHEDULING: Int32 = 35 if CompilationTarget.is_macos() else 10
comptime SC_REALTIME_SIGNALS: Int32 = 36 if CompilationTarget.is_macos() else 9
comptime SC_RE_DUP_MAX: Int32 = 16 if CompilationTarget.is_macos() else 44
comptime SC_RTSIG_MAX: Int32 = 48 if CompilationTarget.is_macos() else 31
comptime SC_SAVED_IDS: Int32 = 7 if CompilationTarget.is_macos() else 8
comptime SC_SEMAPHORES: Int32 = 37 if CompilationTarget.is_macos() else 21
comptime SC_SEM_NSEMS_MAX: Int32 = 49 if CompilationTarget.is_macos() else 32
comptime SC_SEM_VALUE_MAX: Int32 = 50 if CompilationTarget.is_macos() else 33
comptime SC_SHARED_MEMORY_OBJECTS: Int32 = 39 if CompilationTarget.is_macos() else 22
comptime SC_SIGQUEUE_MAX: Int32 = 51 if CompilationTarget.is_macos() else 34
comptime SC_STREAM_MAX: Int32 = 26 if CompilationTarget.is_macos() else 5
comptime SC_SYMLOOP_MAX: Int32 = 120 if CompilationTarget.is_macos() else 173
comptime SC_SYNCHRONIZED_IO: Int32 = 40 if CompilationTarget.is_macos() else 14
comptime SC_THREAD_ATTR_STACKADDR: Int32 = 82 if CompilationTarget.is_macos() else 77
comptime SC_THREAD_ATTR_STACKSIZE: Int32 = 83 if CompilationTarget.is_macos() else 78
comptime SC_THREAD_DESTRUCTOR_ITERATIONS: Int32 = 85 if CompilationTarget.is_macos() else 73
comptime SC_THREAD_KEYS_MAX: Int32 = 86 if CompilationTarget.is_macos() else 74
comptime SC_THREAD_PRIORITY_SCHEDULING: Int32 = 89 if CompilationTarget.is_macos() else 79
comptime SC_THREAD_PRIO_INHERIT: Int32 = 87 if CompilationTarget.is_macos() else 80
comptime SC_THREAD_PRIO_PROTECT: Int32 = 88 if CompilationTarget.is_macos() else 81
comptime SC_THREAD_PROCESS_SHARED: Int32 = 90 if CompilationTarget.is_macos() else 82
comptime SC_THREAD_SAFE_FUNCTIONS: Int32 = 91 if CompilationTarget.is_macos() else 68
comptime SC_THREAD_STACK_MIN: Int32 = 93 if CompilationTarget.is_macos() else 75
comptime SC_THREAD_THREADS_MAX: Int32 = 94 if CompilationTarget.is_macos() else 76
comptime SC_TIMERS: Int32 = 41 if CompilationTarget.is_macos() else 11
comptime SC_TIMER_MAX: Int32 = 52 if CompilationTarget.is_macos() else 35
comptime SC_TTY_NAME_MAX: Int32 = 101 if CompilationTarget.is_macos() else 72
comptime SC_TZNAME_MAX: Int32 = 27 if CompilationTarget.is_macos() else 6
comptime SC_VERSION: Int32 = 8 if CompilationTarget.is_macos() else 29
comptime SC_XOPEN_CRYPT: Int32 = 108 if CompilationTarget.is_macos() else 92
comptime SC_XOPEN_ENH_I18N: Int32 = 109 if CompilationTarget.is_macos() else 93
comptime SC_XOPEN_SHM: Int32 = 113 if CompilationTarget.is_macos() else 94
comptime SC_XOPEN_VERSION: Int32 = 116 if CompilationTarget.is_macos() else 89
comptime SC_XOPEN_XCU_VERSION: Int32 = 121 if CompilationTarget.is_macos() else 90


# Which knob `pathconf` and `fpathconf` are asked about. The numbers are
# not the same on the two sides: glibc starts the list at 0 and XNU at 1,
# so the first nine are shifted one along and the rest are scattered. C
# spells these with a leading underscore, which makes a name private to a
# Mojo module, so it is `PC_LINK_MAX` here.
#
# `_PC_LINK_MAX` and `_PC_MAX_CANON` through `_PC_VDISABLE` are the POSIX
# ones and exist on both; `_PC_SYNC_IO` onwards are the optional ones,
# and are here because a caller asking `pathconf` about anything has to
# name it somehow.
comptime PC_LINK_MAX: Int32 = 1 if CompilationTarget.is_macos() else 0
comptime PC_MAX_CANON: Int32 = 2 if CompilationTarget.is_macos() else 1
comptime PC_MAX_INPUT: Int32 = 3 if CompilationTarget.is_macos() else 2
comptime PC_NAME_MAX: Int32 = 4 if CompilationTarget.is_macos() else 3
comptime PC_PATH_MAX: Int32 = 5 if CompilationTarget.is_macos() else 4
comptime PC_PIPE_BUF: Int32 = 6 if CompilationTarget.is_macos() else 5
comptime PC_CHOWN_RESTRICTED: Int32 = 7 if CompilationTarget.is_macos() else 6
comptime PC_NO_TRUNC: Int32 = 8 if CompilationTarget.is_macos() else 7
comptime PC_VDISABLE: Int32 = 9 if CompilationTarget.is_macos() else 8
comptime PC_SYNC_IO: Int32 = 25 if CompilationTarget.is_macos() else 9
comptime PC_ASYNC_IO: Int32 = 17 if CompilationTarget.is_macos() else 10
comptime PC_PRIO_IO: Int32 = 19 if CompilationTarget.is_macos() else 11
comptime PC_FILESIZEBITS: Int32 = 18 if CompilationTarget.is_macos() else 13
comptime PC_SYMLINK_MAX: Int32 = 24 if CompilationTarget.is_macos() else 19


def access(path: c_ptr[UInt8], mode: Int32) -> Int32:
    """Libc POSIX `access` function.

    Reference:
        https://man7.org/linux/man-pages/man2/access.2.html

    Description:
        access() checks whether the calling process can access the file specified by path.

    Args:
        path: Path to the file.
        mode: Mode to check access.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["access", Int32, c_ptr[UInt8], Int32](path, mode)


def chdir(path: c_ptr[UInt8]) -> Int32:
    """Libc POSIX `chdir` function.

    Reference:
        https://man7.org/linux/man-pages/man2/chdir.2.html

    Description:
        chdir() changes the current working directory of the calling process to the directory
        referenced by path.

    Args:
        path: Path to the directory.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["chdir", Int32, c_ptr[UInt8]](path)


def close(fd: Int32) -> Int32:
    """Libc POSIX `close` function.

    Reference:
        https://man7.org/linux/man-pages/man2/close.2.html

    Description:
        close() closes a file descriptor.

    Args:
        fd: File descriptor to close.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["close", Int32, Int32](fd)


def dup(oldfd: Int32) -> Int32:
    """Libc POSIX `dup` function.

    Reference:
        https://man7.org/linux/man-pages/man2/dup.2.html

    Description:
        dup() duplicates a file descriptor.

    Args:
        oldfd: File descriptor to duplicate.

    Returns:
        The new descriptor, or -1 on failure with `errno` set. Success is a
        number here and not a yes, and zero is one of the numbers: it is
        stdin's, and it is what this hands back when stdin was closed
        before `oldfd` was made. Only -1 went wrong.
    """
    return external_call["dup", Int32, Int32](oldfd)


def dup2(oldfd: Int32, newfd: Int32) -> Int32:
    """Libc POSIX `dup2` function.

    Reference:
        https://man7.org/linux/man-pages/man2/dup2.2.html

    Description:
        dup2() duplicates a file descriptor, closing the original file descriptor.

    Args:
        oldfd: File descriptor to duplicate.
        newfd: File descriptor to duplicate to.

    Returns:
        The new descriptor, which is `newfd`, or -1 on failure with `errno`
        set. Zero is a descriptor here rather than a yes, so whether this
        failed is asked for by asking for -1.
    """
    return external_call["dup2", Int32, Int32, Int32](oldfd, newfd)


def dup3(oldfd: Int32, newfd: Int32, flags: Int32) -> Int32:
    """Libc POSIX `dup3` function.

    Reference:
        https://man7.org/linux/man-pages/man2/dup3.2.html

    Description:
        dup3() duplicates a file descriptor, closing the original file descriptor.

    Args:
        oldfd: File descriptor to duplicate.
        newfd: File descriptor to duplicate to.
        flags: Flags to set on the new file descriptor.

    Returns:
        The new descriptor, which is `newfd`, or -1 on failure with `errno`
        set. As with `dup`, zero is a descriptor and not a success code.
    """
    comptime if CompilationTarget.is_macos():
        return -1
    else:
        return external_call["dup3", Int32, Int32, Int32, Int32](
            oldfd, newfd, flags
        )


def execve(
    path: c_ptr[UInt8], argv: c_ptr[c_ptr[UInt8]], envp: c_ptr[c_ptr[UInt8]]
) -> Int32:
    """Libc POSIX `execve` function.

    Reference:
        https://man7.org/linux/man-pages/man2/execve.2.html

    Description:
        execve() replaces the calling process with a new process image.

    Args:
        path: Path to the file.
        argv: Array of arguments.
        envp: Array of environment variables.

    Returns:
        0 on success, -1 on error.
    """
    return external_call[
        "execve", Int32, c_ptr[UInt8], c_ptr[c_ptr[UInt8]], c_ptr[c_ptr[UInt8]]
    ](path, argv, envp)


def execveat(
    fd: Int32,
    path: c_ptr[UInt8],
    argv: c_ptr[c_ptr[UInt8]],
    envp: c_ptr[c_ptr[UInt8]],
    flags: Int32,
) -> Int32:
    """C library <unistd.h> function `execveat`.

        int execveat(int fd, const char *path, char *const argv[],
            char *const envp[], int flags)

    Reference:
        https://man7.org/linux/man-pages/man2/execveat.2.html

    Description:
        What `execve` does of a path, said by way of a directory
        descriptor: the saying is looked for in the directory `fd`
        opens, or, with `AT_EMPTY_PATH` and an empty saying, in the
        very file `fd` itself opens. The word is Linux's own, and
        Darwin has no call that takes it.

    Args:
        fd: The directory the saying is looked for in, or the file
            itself with `AT_EMPTY_PATH`.
        path: The saying of the program, relative to `fd`.
        argv: Array of arguments.
        envp: Array of environment variables.
        flags: The words the asking is said with.

    Returns:
        Only on error, -1 with `errno` set; the asking that works
        does not come back.
    """
    return external_call[
        "execveat",
        Int32,
        Int32,
        c_ptr[UInt8],
        c_ptr[c_ptr[UInt8]],
        c_ptr[c_ptr[UInt8]],
        Int32,
    ](fd, path, argv, envp, flags)


def fexecve(
    fd: Int32, argv: c_ptr[c_ptr[UInt8]], envp: c_ptr[c_ptr[UInt8]]
) -> Int32:
    """Libc POSIX `fexecve` function.

        int fexecve(int fd, char *const argv[], char *const envp[])

    Reference:
        https://man7.org/linux/man-pages/man3/fexecve.3.html

    Description:
        What `execve` does of a path, said by way of the
        very file itself: the program is the file `fd`
        opens, said with no path at all -- which is the
        way a program that cannot trust the directories
        on the way says itself. What the asking of one
        that works says is the same as `execveat` with
        `AT_EMPTY_PATH` and an empty saying, spelled
        without the word that carries it.

    Args:
        fd: The file the program is.
        argv: Array of arguments.
        envp: Array of environment variables.

    Returns:
        Only on error, -1 with `errno` set; the asking
        that works does not come back.
    """
    return external_call[
        "fexecve", Int32, Int32, c_ptr[c_ptr[UInt8]], c_ptr[c_ptr[UInt8]]
    ](fd, argv, envp)


def execv(path: c_ptr[UInt8], argv: c_ptr[c_ptr[UInt8]]) -> Int32:
    """Libc POSIX `execv` function.

    Reference:
        https://man7.org/linux/man-pages/man2/execv.2.html

    Description:
        execv() replaces the calling process with a new process image.

    Args:
        path: Path to the file.
        argv: Array of arguments.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["execv", Int32, c_ptr[UInt8], c_ptr[c_ptr[UInt8]]](
        path, argv
    )


def execvp(file: c_ptr[UInt8], argv: c_ptr[c_ptr[UInt8]]) -> Int32:
    """Libc POSIX `execvp` function.

    Reference:
        https://man7.org/linux/man-pages/man2/execvp.2.html

    Description:
        execvp() searches for the file specified by path in the directories specified by the PATH
        environment variable, and executes the program with the specified arguments.

    Args:
        file: Path to the file.
        argv: Array of arguments.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["execvp", Int32, c_ptr[UInt8], c_ptr[c_ptr[UInt8]]](
        file, argv
    )


def execvpe(
    file: c_ptr[UInt8], argv: c_ptr[c_ptr[UInt8]], envp: c_ptr[c_ptr[UInt8]]
) -> Int32:
    """Libc GNU `execvpe` function.

        int execvpe(const char *file, char *const argv[], char *const envp[])

    Reference:
        https://man7.org/linux/man-pages/man3/exec.3.html

    Description:
        What `execvp` does of a file said with no path,
        looked for in the directories the PATH keeps,
        said with the caller's own room of names: the
        program the file becomes is told what the caller
        says, not what the shell around it keeps.

    Args:
        file: The name looked for in the directories the
            PATH keeps.
        argv: Array of arguments.
        envp: Array of environment variables.

    Returns:
        Only on error, -1 with `errno` set; the asking
        that works does not come back.
    """
    return external_call[
        "execvpe", Int32, c_ptr[UInt8], c_ptr[c_ptr[UInt8]], c_ptr[c_ptr[UInt8]]
    ](file, argv, envp)


def syncfs(fd: Int32) -> Int32:
    """Libc GNU `syncfs` function.

        int syncfs(int fd)

    Reference:
        https://man7.org/linux/man-pages/man2/syncfs.2.html

    Description:
        What `sync` does of every file at once, said of
        one: the writing the file `fd` opens waits for is
        waited for -- all of it, the whole mount the file
        lives on -- and everything the mount still owes its
        way to the storage is handed over before the asking
        comes back. The word is GNU's own, and Darwin has
        no call that says it.

    Args:
        fd: Any file on the mount to be waited for.

    Returns:
        0 on success, or -1 on error with `errno` set.
    """
    return external_call["syncfs", Int32, Int32](fd)


def setfsuid(uid: Int32) -> Int32:
    """Libc GNU `setfsuid` function.

        int setfsuid(uid_t fsuid)

    Reference:
        https://man7.org/linux/man-pages/man2/setfsuid.2.html

    Description:
        Who the file-keeping is said as -- the user the
        kernel checks a file's keeping against when a
        file is opened, kept beside the user the asking
        runs as, which is the one a permission may be
        dropped from without the asking losing its right
        to say itself. The answer is always who it was:
        said with a user, the asking comes back with the
        one before; said with nothing -- a -1 -- it only
        says who it is. Nothing the asking refuses is
        said as a refusal; what it could not do it says
        back the same way it would have, and the caller
        asks again to be told. The word is GNU's own,
        and Darwin has no call that says it.

    Args:
        uid: The user the file-keeping is said as, or -1
            to only ask who it is.

    Returns:
        Who the file-keeping was said as before.
    """
    return external_call["setfsuid", Int32, Int32](uid)


def setfsgid(gid: Int32) -> Int32:
    """Libc GNU `setfsgid` function.

        int setfsgid(gid_t fsgid)

    Reference:
        https://man7.org/linux/man-pages/man2/setfsgid.2.html

    Description:
        What `setfsuid` does of a user, said of a
        group: who the file-keeping is said as -- the
        group the kernel checks a file's keeping
        against when a file is opened, kept beside the
        group the asking runs as. The answer is always
        what it was: said with a group, the asking
        comes back with the one before; said with
        nothing -- a -1 -- it only says what it is.
        Nothing the asking refuses is said as a
        refusal; what it could not do it says back the
        same way it would have, and the caller asks
        again to be told. The word is GNU's own, and
        Darwin has no call that says it.

    Args:
        gid: The group the file-keeping is said as, or
            -1 to only ask what it is.

    Returns:
        What the file-keeping was said as before.
    """
    return external_call["setfsgid", Int32, Int32](gid)


def chroot(path: c_ptr[UInt8]) -> Int32:
    """Libc POSIX `chroot` function.

        int chroot(const char *path)

    Reference:
        https://man7.org/linux/man-pages/man2/chroot.2.html

    Description:
        Where / begins, said again -- the directory
        `path` says becomes the asking's own root, and
        everything said after is looked for under it,
        whatever stands above it being no longer part
        of the asking's view of the tree. What the
        asking has open stays open: the saying is of
        the sayings looked for, not of the files
        already taken, which is what a jail is careful
        about.

    Args:
        path: The directory that becomes the root.

    Returns:
        0 on success, or -1 on error with `errno` set.
    """
    return external_call["chroot", Int32, c_ptr[UInt8]](path)


def sethostname(name: c_ptr[UInt8], length: c_size_t) -> c_int:
    """Libc POSIX `sethostname` function.

        int sethostname(const char *name, size_t length)

    Reference:
        https://man7.org/linux/man-pages/man2/sethostname.2.html

    Description:
        Who the machine says it is, said again -- the
        name the asking of a host comes back with is
        what the saying makes it, for the length that
        goes with it. Who may say it is the kernel's
        own keeping; a caller without it is refused
        with `errno` saying so, and the name is what
        it was. Said back where it already is, the
        machine keeps its name.

    Args:
        name: The name the machine is said as.
        length: How much of `name` is the name.

    Returns:
        0 on success, or -1 on error with `errno` set.
    """
    return external_call["sethostname", c_int, c_ptr[UInt8], c_size_t](
        name, length
    )


def vhangup() -> Int32:
    """Libc Linux `vhangup` function.

        int vhangup(void)

    Reference:
        https://man7.org/linux/man-pages/man2/vhangup.2.html

    Description:
        The terminal, hung up: the asking that
        holds the talking place says to every
        holder but itself that the line is
        gone. What may say it is the tree's
        own keeping, and every asking less
        than that is refused, which is what
        the asking here says -- said by a
        caller who keeps no tree, the answer
        is the refusal, and `errno` says why.
        The word is Linux's own, and Darwin
        has no call that says it.

    Returns:
        0 where the hanging up was said, or -1
        on failure with `errno` set.
    """
    return external_call["vhangup", Int32]()


def ulimit(cmd: Int32, newlimit: c_long) -> c_long:
    """Libc POSIX `ulimit` function.

        long ulimit(int cmd, long newlimit)

    Reference:
        https://man7.org/linux/man-pages/man3/ulimit.3.html

    Description:
        What the asking says a name it says may
        keep, as a count: the largest word a
        file may be said in, asked with the
        command that asks and changed with the
        command that says the new count, and
        the answer is what the count is either
        way. A command no saying knows is
        refused, and `errno` says why. `setrlimit`
        is what to say now; this is the older
        word, which says of one kind only. The
        word is POSIX's own, and Darwin has no
        call that says it.

    Args:
        cmd: What is being asked: 1 to ask, 2 to say.
        newlimit: The new count, where the command says.

    Returns:
        The count as it is after the asking, or
        -1 on failure with `errno` set.
    """
    return external_call["ulimit", c_long, Int32, c_long](cmd, newlimit)


def sethostid(id: c_long) -> c_int:
    """Libc Linux `sethostid` function.

        int sethostid(long id)

    Reference:
        https://man7.org/linux/man-pages/man3/gethostid.3.html

    Description:
        What the asking says it is, as a number,
        said again: the saying is written where
        the asking of it later reads, and who may
        say it is the tree's own keeping -- a
        caller without the say is refused with
        `errno` saying so. Said back where it
        was, the number is what it was either
        way. The word is Linux's own, and Darwin
        has no call that says it.

    Args:
        id: The number the asking is said as.

    Returns:
        0 on success, or -1 on error with `errno`
        set.
    """
    return external_call["sethostid", c_int, c_long](id)


def get_current_dir_name() -> c_ptr[UInt8]:
    """Libc GNU `get_current_dir_name` function.

        char *get_current_dir_name(void)

    Reference:
        https://man7.org/linux/man-pages/man3/get_current_dir_name.3.html

    Description:
        What the asking's own room of names is said
        as now -- the way `getcwd` says it, with the
        room made for the saying and handed back,
        which is the asking's to take back with
        `free` when the saying is done with. Where
        the asking is said to be by what stands
        around it -- the `PWD` the shell keeps -- is
        looked at first, and said if it is what the
        tree says too. The word is GNU's own, and
        Darwin has no call that says it.

    Returns:
        The name of the asking's own room, in a room
        the saying made, which the asking takes back
        with `free`.
    """
    return external_call["get_current_dir_name", c_ptr[UInt8]]()


def fork() -> Int32:
    """Libc POSIX `fork` function.

    Reference:
        https://man7.org/linux/man-pages/man2/fork.2.html

    Description:
        fork() creates a new process by duplicating the calling process.

    Returns:
        Twice over, which nothing else here does: 0 in the child, and in
        the parent the child's own process id. Failure is -1 and is only
        ever answered once, with `errno` set. Getting 0 is not this
        reporting that it worked — that is the child carrying on — and a
        parent reading it that way takes itself for a failure.
    """
    return external_call["fork", Int32]()


def ftruncate(fd: Int32, length: Int64) -> Int32:
    """Libc POSIX `ftruncate` function.

    Reference:
        https://man7.org/linux/man-pages/man2/ftruncate.2.html

    Description:
        ftruncate() changes the size of the file associated with the file descriptor fd to the
        specified length.

    Args:
        fd: File descriptor.
        length: New size of the file.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["ftruncate", Int32, Int32, Int64](fd, length)


def fchdir(fd: Int32) -> Int32:
    """Libc POSIX `fchdir` function.

    Reference:
        https://man7.org/linux/man-pages/man2/fchdir.2.html

    Description:
        fchdir() changes the current working directory of the calling process to the directory
        referenced by the file descriptor fd.

    Args:
        fd: File descriptor.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["fchdir", Int32, Int32](fd)


def fpathconf(fd: Int32, name: Int32) -> Int64:
    """Libc POSIX `fpathconf` function.

    Reference:
        https://man7.org/linux/man-pages/man3/fpathconf.3.html

    Description:
        fpathconf() returns the value of the configuration variable associated with the file
        descriptor fd.

    Args:
        fd: File descriptor.
        name: Name of the configuration variable.

    Returns:
        The value of the configuration variable.
    """
    return external_call["fpathconf", Int64, Int32, Int32](fd, name)


def fdatasync(fd: Int32) -> Int32:
    """Libc POSIX `fdatasync` function.

    Reference:
        https://man7.org/linux/man-pages/man2/fdatasync.2.html

    Description:
        What the saying of a file wrote, said
        down as far as the data: the words the
        saying said are down on the disk, and
        the saying of where the file is said
        to stand waits, where `fsync` says
        both. A number that is no file is
        refused, and `errno` says so.

    Args:
        fd: File descriptor.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["fdatasync", Int32, Int32](fd)


def fsync(fd: Int32) -> Int32:
    """Libc POSIX `fsync` function.

    Reference:
        https://man7.org/linux/man-pages/man2/fsync.2.html

    Description:
        fsync() flushes the data and metadata of the file referenced by the file descriptor fd
        to the disk.

    Args:
        fd: File descriptor.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["fsync", Int32, Int32](fd)


def getcwd(buf: c_ptr[UInt8], size: UInt64) -> c_ptr[UInt8]:
    """Libc POSIX `getcwd` function.

    Reference:
        https://man7.org/linux/man-pages/man3/getcwd.3.html

    Description:
        Writes the absolute path of the current working directory into `buf`
        and returns it.

    Args:
        buf: Pointer to the buffer to store the current working directory.
        size: The size of the buffer in bytes, which has to leave room for
            the path and the byte that ends it.

    Returns:
        `buf` on success, or null on failure with `errno` set: `ERANGE` if
        the path is longer than `size`, `EACCES` if a parent directory
        cannot be read. It is not the 0 or -1 that most of these give back.
    """
    return external_call["getcwd", c_ptr[UInt8], c_ptr[UInt8], UInt64](
        buf, size
    )


def geteuid() -> Int32:
    """Libc POSIX `geteuid` function.

    Reference:
        https://man7.org/linux/man-pages/man2/geteuid.2.html

    Description:
        geteuid() returns the effective user ID of the calling process.

    Returns:
        The effective user ID.
    """
    return external_call["geteuid", Int32]()


def getopt(
    argc: Int32, argv: c_ptr[c_ptr[UInt8]], optstring: c_ptr[UInt8]
) -> Int32:
    """Libc POSIX `getopt` function.

    Reference:
        https://man7.org/linux/man-pages/man3/getopt.3.html

    Description:
        getopt() parses the command line arguments.

    Args:
        argc: Number of arguments.
        argv: Array of arguments.
        optstring: String of options.

    Returns:
        0 on success, -1 on error.
    """
    return external_call[
        "getopt", Int32, Int32, c_ptr[c_ptr[UInt8]], c_ptr[UInt8]
    ](argc, argv, optstring)


def getpid() -> Int32:
    """Libc POSIX `getpid` function.

    Reference:
        https://man7.org/linux/man-pages/man2/getpid.2.html

    Description:
        getpid() returns the process ID of the calling process.

    Returns:
        The process ID.
    """
    return external_call["getpid", Int32]()


def getppid() -> Int32:
    """Libc POSIX `getppid` function.

    Reference:
        https://man7.org/linux/man-pages/man2/getppid.2.html

    Description:
        getppid() returns the process ID of the parent process of the calling process.

    Returns:
        The process ID of the parent process.
    """
    return external_call["getppid", Int32]()


def getuid() -> Int32:
    """Libc POSIX `getuid` function.

    Reference:
        https://man7.org/linux/man-pages/man2/getuid.2.html

    Description:
        getuid() returns the real user ID of the calling process.

    Returns:
        The real user ID.
    """
    return external_call["getuid", Int32]()


def gettid() -> Int32:
    """Libc POSIX `gettid` function.

    Reference:
        https://man7.org/linux/man-pages/man2/gettid.2.html

    Description:
        gettid() returns the thread ID of the calling process.

    Returns:
        The thread ID.
    """
    comptime if CompilationTarget.is_macos():
        return -1
    else:
        return external_call["gettid", Int32]()


def isatty(fd: Int32) -> Int32:
    """Libc POSIX `isatty` function.

    Reference:
        https://man7.org/linux/man-pages/man2/isatty.2.html

    Description:
        isatty() checks whether the file descriptor fd is a terminal.

    Args:
        fd: File descriptor.

    Returns:
        1 if `fd` is a terminal, 0 if it is not, which is an answer rather
        than a failure even though `errno` is set to `ENOTTY` alongside it.
        The two kinds of no are not told apart by what comes back either:
        something that is not a terminal and something that is not even
        open both give 0, and only errno says which.
    """
    return external_call["isatty", Int32, Int32](fd)


def ttyname(fd: Int32) -> c_ptr[UInt8]:
    """Libc POSIX `ttyname` function.

    Reference:
        https://man7.org/linux/man-pages/man3/ttyname.3p.html

    Args:
        fd: A descriptor to ask about.

    Returns:
        The path of the terminal it is attached to, or a null pointer
        where it is not attached to one, with `errno` set to `ENOTTY`.

    Notes:
        The path is the library's own: it belongs to the library and not
        to the caller, and the next call of this kind may write over it,
        which is the reason `ttyname_r` exists. Both platforms keep it in
        what amounts to one buffer per thread.

        A descriptor that is not a terminal is not an error to ask about,
        so the answer is a null pointer rather than a failure with `errno`
        left where it was — except that `ENOTTY` is set as well, which
        says what it was not.
    """
    return external_call["ttyname", c_ptr[UInt8], Int32](fd)


def ttyname_r(fd: Int32, buf: c_ptr[UInt8], buflen: UInt64) -> Int32:
    """Libc POSIX `ttyname_r` function.

    Reference:
        https://man7.org/linux/man-pages/man3/ttyname_r.3p.html

    Args:
        fd: A descriptor to ask about.
        buf: Room for the path, which is written into and not owned by
            the library.
        buflen: How much room there is, which has to be at least 32 and
            wants to be as long as the longest path a terminal can have.

    Returns:
        Zero, or the error number itself — `ENOTTY` where the descriptor
        is not a terminal, `ERANGE` where the room was too small.

    Notes:
        This is one of the few calls on this side of the library that
        answers with an error number instead of -1 and `errno`, which is
        how the reentrant versions usually do it and a trap for a caller
        who checks for -1: a full error number is positive and a check
        against -1 would call it a success.
    """
    return external_call["ttyname_r", Int32, Int32, c_ptr[UInt8], UInt64](
        fd, buf, buflen
    )


def link(oldpath: c_ptr[UInt8], newpath: c_ptr[UInt8]) -> Int32:
    """Libc POSIX `link` function.

    Reference:
        https://man7.org/linux/man-pages/man2/link.2.html

    Description:
        link() creates a hard link.

    Args:
        oldpath: Path to the existing file.
        newpath: Path to the new link.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["link", Int32, c_ptr[UInt8], c_ptr[UInt8]](
        oldpath, newpath
    )


def linkat(
    olddirfd: Int32,
    oldpath: c_ptr[UInt8],
    newdirfd: Int32,
    newpath: c_ptr[UInt8],
    flags: Int32,
) -> Int32:
    """Libc POSIX `linkat` function.

    Reference:
        https://man7.org/linux/man-pages/man2/linkat.2.html

    Description:
        linkat() creates a hard link.

    Args:
        olddirfd: File descriptor for the old path.
        oldpath: Path to the existing file.
        newdirfd: File descriptor for the new path.
        newpath: Path to the new link.
        flags: Flags to set on the new link.

    Returns:
        0 on success, -1 on error.
    """
    return external_call[
        "linkat", Int32, Int32, c_ptr[UInt8], Int32, c_ptr[UInt8], Int32
    ](olddirfd, oldpath, newdirfd, newpath, flags)


def lseek(fd: Int32, offset: Int64, whence: Int32) -> Int64:
    """Libc POSIX `lseek` function.

    Reference:
        https://man7.org/linux/man-pages/man2/lseek.2.html

    Description:
        lseek() repositions the file pointer of the file associated with the file descriptor fd
        to the argument offset according to the directive whence.

    Args:
        fd: File descriptor.
        offset: Offset.
        whence: Whence.

    Returns:
        The offset the file now sits at, in bytes from its start, or -1 on
        failure with `errno` set. What comes back is where this landed and
        not whether it landed, so anything wanting to know where the file
        was has to ask before asking this to move it.
    """
    return external_call["lseek", Int64, Int32, Int64, Int32](
        fd, offset, whence
    )


def pipe(fds: c_ptr[Int32]) -> Int32:
    """Libc POSIX `pipe` function.

    Reference:
        https://man7.org/linux/man-pages/man2/pipe.2.html

    Description:
        pipe() creates a pipe.

    Args:
        fds: Pointer to an array of two file descriptors.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["pipe", Int32, c_ptr[Int32]](fds)


def readahead(fd: Int32, offset: Int64, count: UInt64) -> Int:
    """Libc `readahead` function.

    Reference:
        https://man7.org/linux/man-pages/man2/readahead.2.html

    Description:
        Tells the system to bring pages of a file into memory before
        an asking needs them. The telling is only a hint: the system
        may bring nothing at all, and answers zero either way when
        the number names a file. A number that names no file is
        refused with -1 and an errno.

    Args:
        fd: The number of the file whose pages are spoken of.
        offset: Where in the file the telling begins.
        count: How much of the file the telling covers.

    Returns:
        0 when the telling was taken, or -1 when it was refused.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man2/readahead.2.html).
        Fn signature: `ssize_t readahead(int fd, off64_t offset, size_t count)`.

        This is a Linux word: where the C library has no symbol behind
        it, the asking is answered with -1 rather than calling it.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["readahead", Int, Int32, Int64, UInt64](
            fd, offset, count
        )
    else:
        return -1


def pread(fd: Int32, buf: c_ptr[UInt8], count: UInt64, offset: Int64) -> Int:
    """Libc POSIX `pread` function.

    Reference:
        https://man7.org/linux/man-pages/man2/pread.2.html

    Description:
        pread() reads count bytes from the file associated with the file descriptor fd into the
        buffer starting at the location pointed to by buf, starting at the file position
        specified by offset.

    Args:
        fd: File descriptor.
        buf: Buffer to read into.
        count: Number of bytes to read.
        offset: Offset.

    Returns:
        How many bytes were read, which is short only at the end of the
        file, or -1 on failure with `errno` set. Where the file position
        was is left alone either way, which is the whole difference
        between this and reading after `lseek`.
    """
    return external_call["pread", Int, Int32, c_ptr[UInt8], UInt64, Int64](
        fd, buf, count, offset
    )


def pwrite(fd: Int32, buf: c_ptr[UInt8], count: UInt64, offset: Int64) -> Int:
    """Libc POSIX `pwrite` function.

    Reference:
        https://man7.org/linux/man-pages/man2/pwrite.2.html

    Description:
        pwrite() writes count bytes from the buffer starting at the location pointed to by buf
        into the file associated with the file descriptor fd, starting at the file position
        specified by offset.

    Args:
        fd: File descriptor.
        buf: Buffer to write from.
        count: Number of bytes to write.
        offset: Offset.

    Returns:
        How many bytes were written, which can be short for the reasons
        `write` lists, or -1 on failure with `errno` set. Where the file
        position was is left alone either way, so writing the same offset
        twice is not what happens next.
    """
    return external_call["pwrite", Int, Int32, c_ptr[UInt8], UInt64, Int64](
        fd, buf, count, offset
    )


def read(fd: Int32, buf: c_ptr[UInt8], count: UInt32) -> Int:
    """Libc POSIX `read` function.

    Reference:
        https://man7.org/linux/man-pages/man2/read.2.html

    Description:
        read() reads count bytes from the file associated with the file descriptor fd into the
        buffer starting at the location pointed to by buf.

    Args:
        fd: File descriptor.
        buf: Buffer to read into.
        count: Number of bytes to read.

    Returns:
        How many bytes were read, or -1 on failure with `errno` set. Fewer
        than were asked for is ordinary rather than failure: a pipe hands
        over whatever has arrived so far and a terminal stops at the end
        of a line, so asking for 4096 and getting 11 is a read that
        worked. Zero is the end of the file, and -1 is the only failure.
    """
    # Handed over as the `c_ptr[UInt8]` it is, and not bitcast to
    # `NoneType` first. An untyped pointer is one the compiler will
    # not lower, and `read` is bound in the standard library as well
    # as here, so where the two are compiled together the untyped one
    # is what gets thrown out.
    return external_call["read", Int, Int, c_ptr[UInt8], Int](
        Int(fd), buf, Int(count)
    )


def euidaccess(path: c_ptr[UInt8], mode: Int32) -> Int32:
    """Libc POSIX `euidaccess` function.

    Reference:
        https://man7.org/linux/man-pages/man3/euidaccess.3.html

    Prototype:
        int euidaccess(const char *path, int mode)

    Description:
        The asking `access` says, asked against the effective user
        rather than the real one. The bits are read the same way;
        what changes is whose leave is asked for. A name that is
        not there answers -1 with `errno` saying why.

    Args:
        path: The path asked about.
        mode: 4 to ask whether it may be read, 2 to ask whether it
            may be written, 1 to ask whether it may be run, or the
            ones among them the asking wants.

    Returns:
        0 when the effective user may, -1 when it may not.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/euidaccess.3.html).
        Fn signature: `int euidaccess(const char *path, int mode)`.

        Darwin has no such symbol; where it is the library the
        asking is answered with -1 and is not made at all.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["euidaccess", Int32, c_ptr[UInt8], Int32](
            path, mode
        )
    else:
        return -1


def eaccess(path: c_ptr[UInt8], mode: Int32) -> Int32:
    """Libc POSIX `eaccess` function.

    Reference:
        https://man7.org/linux/man-pages/man3/euidaccess.3.html

    Prototype:
        int eaccess(const char *path, int mode)

    Description:
        The asking `access` says, asked again of
        what the asking may do rather than what
        the one behind it may: the permission
        bits are read the same way, but against
        what the asking runs as rather than what
        called for it. On this machine the two
        askings read the same, and a name that
        says nothing answers nothing, with
        `errno` saying why.

    Args:
        path: The path asked about.
        mode: 4 to ask whether the name may be read,
            2 to ask whether it may be written, 1 to
            ask whether it may be run, or the ones
            among them the asking wants.

    Returns:
        0 when the asking may, -1 when it may
        not.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["eaccess", Int32, c_ptr[UInt8], Int32](path, mode)
    else:
        return -1


def cuserid(buf: c_ptr[UInt8]) -> c_ptr[UInt8]:
    """Libc POSIX `cuserid` function.

    Reference:
        https://man7.org/linux/man-pages/man3/getlogin.3.html

    Description:
        The word that says who is at the line:
        the name of the one the asking runs as,
        said into the room the asking brings,
        or said from the word's own room when no
        room is brought. A word the saying keeps
        that Darwin's library has no call to
        say, and one the old sayings have laid
        down -- `getlogin` is what to say.

    Args:
        buf: The room the name is said into,
            of `L_cuserid` bytes, or a null
            pointer to have the word say it from
            its own room.

    Returns:
        The room the name was said into, or
        the null pointer when no name could be
        said.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["cuserid", c_ptr[UInt8], c_ptr[UInt8]](buf)
    else:
        return null_ptr[UInt8]()


def acct(path: c_ptr[UInt8]) -> Int32:
    """Libc POSIX `acct` function.

    Reference:
        https://man7.org/linux/man-pages/man2/acct.2.html

    Description:
        The word that says the machine keeps an
        account of itself: what every saying on
        the machine ran is laid in the file the
        asking names, and a null name says the
        account stops being kept. A word the
        kernel only says for the keeper of the
        machine -- an asking from anyone else is
        refused, and `errno` says so.

    Args:
        path: The path the account is kept in,
            or a null pointer to stop the account
            being kept.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["acct", Int32, c_ptr[UInt8]](path)


def readlink(path: c_ptr[UInt8], buf: c_ptr[UInt8], size: UInt64) -> Int:
    """Libc POSIX `readlink` function.

    Reference:
        https://man7.org/linux/man-pages/man2/readlink.2.html

    Description:
        readlink() reads the contents of the file specified by path into the buffer starting at
        the location pointed to by buf.

    Args:
        path: Path to the file.
        buf: Buffer to read into.
        size: Size of the buffer.

    Returns:
        How many bytes went into the buffer, or -1 on failure with
        `errno` set. It puts down the target and stops there: there is no
        NUL at the end and no room made for one, so reading the buffer as
        a string runs on into whatever bytes follow it. Take how many it
        says and use that much, or leave a byte spare and put one there.
    """
    return external_call["readlink", Int, c_ptr[UInt8], c_ptr[UInt8], UInt64](
        path, buf, size
    )


def readlinkat(
    dirfd: Int32, path: c_ptr[UInt8], buf: c_ptr[UInt8], size: UInt64
) -> Int:
    """Libc POSIX `readlinkat` function.

    Reference:
        https://man7.org/linux/man-pages/man2/readlinkat.2.html

    Description:
        readlinkat() reads the contents of the file specified by path into the buffer starting at
        the location pointed to by buf.

    Args:
        dirfd: File descriptor.
        path: Path to the file.
        buf: Buffer to read into.
        size: Size of the buffer.

    Returns:
        How many bytes went into the buffer, or -1 on failure with
        `errno` set, with the same absence of a NUL that `readlink`
        leaves: how much came back is how much of the buffer means
        anything, and treating it as a string reads past the end of that.
    """
    return external_call[
        "readlinkat", Int, Int32, c_ptr[UInt8], c_ptr[UInt8], UInt64
    ](dirfd, path, buf, size)


def rmdir(path: c_ptr[UInt8]) -> Int32:
    """Libc POSIX `rmdir` function.

    Reference:
        https://man7.org/linux/man-pages/man2/rmdir.2.html

    Description:
        rmdir() removes the directory specified by path.

    Args:
        path: Path to the directory.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["rmdir", Int32, c_ptr[UInt8]](path)


def swab(a: c_ptr[UInt8], b: c_ptr[UInt8], size: Int64):
    """Libc POSIX `swab` function.

    Reference:
        https://man7.org/linux/man-pages/man3/swab.3.html

    Description:
        Copies `size` bytes from `a` to `b`, swapping each pair of adjacent
        bytes on the way. An odd `size` is allowed and the last byte is
        copied as it is.

    Args:
        a: The buffer to read from.
        b: The buffer to write to, which must not overlap `a`.
        size: How many bytes to copy.

    Notes:
        There is no result to report: C declares this one `void`, and it is
        not one of the calls that reports failure in `errno` either.
    """
    external_call["swab", NoneType, c_ptr[UInt8], c_ptr[UInt8], Int64](
        a, b, size
    )


def symlink(oldpath: c_ptr[UInt8], newpath: c_ptr[UInt8]) -> Int32:
    """Libc POSIX `symlink` function.

    Reference:
        https://man7.org/linux/man-pages/man2/symlink.2.html

    Description:
        symlink() creates a symbolic link.

    Args:
        oldpath: Path to the existing file.
        newpath: Path to the new link.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["symlink", Int32, c_ptr[UInt8], c_ptr[UInt8]](
        oldpath, newpath
    )


def symlinkat(
    oldpath: c_ptr[UInt8], newdirfd: Int32, newpath: c_ptr[UInt8]
) -> Int32:
    """Libc POSIX `symlinkat` function.

    Reference:
        https://man7.org/linux/man-pages/man2/symlinkat.2.html

    Description:
        symlinkat() creates a symbolic link.

    Args:
        oldpath: Path to the existing file.
        newdirfd: File descriptor for the new path.
        newpath: Path to the new link.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["symlinkat", Int32, c_ptr[UInt8], Int32, c_ptr[UInt8]](
        oldpath, newdirfd, newpath
    )


# remember update
def syscall(number: Int64) -> Int64:
    """Libc POSIX `syscall` function.

    Reference:
        https://man7.org/linux/man-pages/man2/syscall.2.html

    Description:
        syscall() executes a system call.

    Args:
        number: Which system call, by the number `<sys/syscall.h>` gives
            it.

    Returns:
        What that call gives back, which is whatever it means by it and
        not 0 or -1: the number for `getpid` comes back with the process
        id. -1 is what most of them give when they fail, and `errno`
        says which.

    Notes:
        C's is `long syscall(long number, ...)` and this one takes no
        more than the number, there being no way through
        `external_call` to hand over what comes after it. Of the calls
        it can reach, then, only those wanting no arguments of their
        own; the rest need a binding of their own.
    """
    return external_call["syscall", Int64, Int64](number)


def unlink(path: c_ptr[UInt8]) -> Int32:
    """Libc POSIX `unlink` function.

    Reference:
        https://man7.org/linux/man-pages/man2/unlink.2.html

    Description:
        unlink() removes the file specified by path.

    Args:
        path: Path to the file.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["unlink", Int32, c_ptr[UInt8]](path)


def unlinkat(dirfd: Int32, path: c_ptr[UInt8], flags: Int32) -> Int32:
    """Libc POSIX `unlinkat` function.

    Reference:
        https://man7.org/linux/man-pages/man2/unlinkat.2.html

    Description:
        unlinkat() removes the file specified by path.

    Args:
        dirfd: File descriptor.
        path: Path to the file.
        flags: Flags.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["unlinkat", Int32, Int32, c_ptr[UInt8], Int32](
        dirfd, path, flags
    )


def truncate(path: c_ptr[UInt8], length: Int64) -> Int32:
    """Libc POSIX `truncate` function.

    Reference:
        https://man7.org/linux/man-pages/man2/truncate.2.html

    Description:
        truncate() changes the size of the file specified by path.

    Args:
        path: Path to the file.
        length: Length.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["truncate", Int32, c_ptr[UInt8], Int64](path, length)


# The name `write` is asked by, per machine: plain on x86-64 and Darwin,
# glibc's alias on aarch64, where the two spellings refuse to share a
# module and the alias is the same address.
comptime WRITE_AS = "__write" if (
    CompilationTarget.is_linux() and CompilationTarget.is_arm()
) else "write"


def write(fd: Int32, buf: c_ptr[UInt8], count: UInt32) -> Int:
    """Libc POSIX `write` function.

    Reference:
        https://man7.org/linux/man-pages/man2/write.2.html

    Description:
        write() writes count bytes from the buffer starting at the location pointed to by buf
        into the file associated with the file descriptor fd.

    Args:
        fd: File descriptor.
        buf: Buffer to write from.
        count: Number of bytes to write.

    Returns:
        How many bytes were written, or -1 on failure with `errno` set.
        Fewer than were handed over is allowed — a pipe whose buffer has
        filled, a signal arriving part way through, a disk with nothing
        left on it — and whatever did not go out stays the caller's to
        send again. Testing this against -1 and not against how much was
        handed over is how the tail gets quietly lost.
    """
    # `__write` is glibc's own alias for the call, asked for by name
    # because `write` is a name the standard library's I/O also answers,
    # and on aarch64 the two spellings of it refuse to share a module --
    # the third machine's compiler is what refused them. The alias is the
    # same address.
    #
    # `count` goes as `UInt64`, which is what C's `size_t` is on the
    # platforms this binds: the compiler of 1.2.0 checks the argument
    # types of an external call against the signature the symbol really
    # has, and an `Int` where the kernel takes an unsigned count is the
    # mismatch it refuses -- 1.1.0 accepted it without a word.
    return external_call[WRITE_AS, Int, Int32, c_ptr[UInt8], UInt64](
        fd, buf, UInt64(count)
    )


def writev(fd: Int32, iov: c_ptr[UInt8], iovcnt: Int32) -> Int:
    """Libc POSIX `writev` function.

    Reference:
        https://man7.org/linux/man-pages/man2/writev.2.html

    Description:
        writev() writes iovcnt buffers of data described by iov to the file associated with the
        file descriptor fd.

    Args:
        fd: File descriptor.
        iov: Buffer to write from.
        iovcnt: Number of buffers to write.

    Returns:
        How many bytes went out in total across all of the buffers, or -1
        on failure with `errno` set. Fewer than they come to means it
        stopped part way, and the stopping need not have been on a
        boundary: the rest lives at some offset inside one of them rather
        than at the front of the next.
    """
    return external_call["writev", Int, Int32, c_ptr[UInt8], Int32](
        fd, iov, iovcnt
    )


def readv(fd: Int32, iov: c_ptr[UInt8], iovcnt: Int32) -> Int:
    """Libc POSIX `readv` function.

    Reference:
        https://man7.org/linux/man-pages/man2/readv.2.html

    Description:
        readv() reads into several buffers one after the other, filling the
        first before starting on the next, which is gathered reading: a
        header into one buffer and whatever follows it into another
        without asking twice or piecing anything together afterwards. It is
        `read` doing the same thing it does, spread over more than one
        destination, and it is the half of the pair `writev` was alone in.

        The buffers are described by an array of `iovec`, which is to say
        by pairs of a pointer and a length, sixteen bytes to a pair. What
        comes in here is the address of the first of them; `libc.sys.socket`
        declares `iovec`, and an array of those is what to point at.

    Args:
        fd: File descriptor.
        iov: Array of buffers to read into, in the order they are filled.
        iovcnt: Number of buffers to read into.

    Returns:
        How many bytes were read in total across all of them, or -1 on
        failure with `errno` set. As with `read`, getting fewer than were
        asked for is an answer and not an error, and it is the buffers
        taken together that get short rather than the last one in
        particular: count what came back before trusting what any one of
        them holds. Zero is the end of the file.
    """
    return external_call["readv", Int, Int32, c_ptr[UInt8], Int32](
        fd, iov, iovcnt
    )


def chown(path: c_ptr[UInt8], owner: Int32, group: Int32) -> Int32:
    """Libc POSIX `chown` function.

    Reference:
        https://man7.org/linux/man-pages/man2/chown.2.html

    Description:
        chown() changes the owner and the group of a file.

    Args:
        path: The file to change.
        owner: The user ID to set, or -1 to leave it as it is.
        group: The group ID to set, or -1 to leave it as it is.

    Returns:
        0 on success, -1 on error.

    Notes:
        Following a symbolic link is what this does and `lchown` is the one
        that does not. Only a privileged process can give a file away, or
        set its group to one it does not belong to.
    """
    return external_call["chown", Int32, c_ptr[UInt8], Int32, Int32](
        path, owner, group
    )


def fchown(fd: Int32, owner: Int32, group: Int32) -> Int32:
    """Libc POSIX `fchown` function.

    Reference:
        https://man7.org/linux/man-pages/man2/fchown.2.html

    Description:
        fchown() changes the owner and the group of an open file.

    Args:
        fd: A file descriptor for the file to change.
        owner: The user ID to set, or -1 to leave it as it is.
        group: The group ID to set, or -1 to leave it as it is.

    Returns:
        0 on success, -1 on error.

    Notes:
        Taking a descriptor rather than a path is what makes this the one to
        use when the file could be moved or replaced between looking at it
        and changing it.
    """
    return external_call["fchown", Int32, Int32, Int32, Int32](fd, owner, group)


def lchown(path: c_ptr[UInt8], owner: Int32, group: Int32) -> Int32:
    """Libc POSIX `lchown` function.

    Reference:
        https://man7.org/linux/man-pages/man2/lchown.2.html

    Description:
        lchown() changes the owner and the group of a symbolic link itself
        rather than of what it points at.

    Args:
        path: The link to change.
        owner: The user ID to set, or -1 to leave it as it is.
        group: The group ID to set, or -1 to leave it as it is.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["lchown", Int32, c_ptr[UInt8], Int32, Int32](
        path, owner, group
    )


def fchownat(
    dirfd: Int32, path: c_ptr[UInt8], owner: Int32, group: Int32, flags: Int32
) -> Int32:
    """Libc POSIX `fchownat` function.

    Reference:
        https://man7.org/linux/man-pages/man2/fchownat.2.html

    Description:
        fchownat() changes the owner and the group of a file named relative
        to a directory that is open.

    Args:
        dirfd: A descriptor for the directory `path` is relative to, or
            `AT_FDCWD` for the current one.
        path: The file to change, relative to `dirfd` when it is not
            absolute.
        owner: The user ID to set, or -1 to leave it as it is.
        group: The group ID to set, or -1 to leave it as it is.
        flags: `AT_SYMLINK_NOFOLLOW` to change the link rather than what it
            points at, or `AT_EMPTY_PATH` on Linux to change `dirfd` itself.

    Returns:
        0 on success, -1 on error.
    """
    return external_call[
        "fchownat", Int32, Int32, c_ptr[UInt8], Int32, Int32, Int32
    ](dirfd, path, owner, group, flags)


def getgid() -> Int32:
    """Libc POSIX `getgid` function.

    Reference:
        https://man7.org/linux/man-pages/man2/getgid.2.html

    Description:
        getgid() returns the real group ID of the calling process.

    Returns:
        The real group ID.
    """
    return external_call["getgid", Int32]()


def getegid() -> Int32:
    """Libc POSIX `getegid` function.

    Reference:
        https://man7.org/linux/man-pages/man2/getegid.2.html

    Description:
        getegid() returns the effective group ID of the calling process.

    Returns:
        The effective group ID.
    """
    return external_call["getegid", Int32]()


def setuid(uid: Int32) -> Int32:
    """Libc POSIX `setuid` function.

    Reference:
        https://man7.org/linux/man-pages/man2/setuid.2.html

    Description:
        setuid() sets the real, effective and saved user ID of the calling
        process.

    Args:
        uid: The user ID to set.

    Returns:
        0 on success, -1 on error.

    Notes:
        For a privileged process this is one-way: once the real user ID is
        set there is no setting it back. `seteuid` is the one that leaves
        the saved ID alone and can be undone.
    """
    return external_call["setuid", Int32, Int32](uid)


def setgid(gid: Int32) -> Int32:
    """Libc POSIX `setgid` function.

    Reference:
        https://man7.org/linux/man-pages/man2/setgid.2.html

    Description:
        setgid() sets the real, effective and saved group ID of the calling
        process.

    Args:
        gid: The group ID to set.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["setgid", Int32, Int32](gid)


def seteuid(euid: Int32) -> Int32:
    """Libc POSIX `seteuid` function.

    Reference:
        https://man7.org/linux/man-pages/man2/seteuid.2.html

    Description:
        seteuid() sets the effective user ID of the calling process.

    Args:
        euid: The effective user ID to set.

    Returns:
        0 on success, -1 on error.

    Notes:
        The saved user ID is left alone, so a privileged process can set
        this to something else and come back, which is what `setuid` will
        not do. An unprivileged process can only set it to what its real or
        saved user ID already is.
    """
    return external_call["seteuid", Int32, Int32](euid)


def setegid(egid: Int32) -> Int32:
    """Libc POSIX `setegid` function.

    Reference:
        https://man7.org/linux/man-pages/man2/setegid.2.html

    Description:
        setegid() sets the effective group ID of the calling process.

    Args:
        egid: The effective group ID to set.

    Returns:
        0 on success, -1 on error.

    Notes:
        An unprivileged process can only set it to what its real or saved
        group ID already is.
    """
    return external_call["setegid", Int32, Int32](egid)


def setreuid(ruid: Int32, euid: Int32) -> Int32:
    """Libc POSIX `setreuid` function.

    Reference:
        https://man7.org/linux/man-pages/man2/setreuid.2.html

    Description:
        setreuid() sets the real and the effective user ID, either or
        both of them, in one call.

    Args:
        ruid: The real user ID to set, or -1 to leave it alone.
        euid: The effective user ID to set, or -1 to leave it alone.

    Returns:
        0 on success, -1 on error.

    Notes:
        -1 is how one of the two is left alone, which is what makes this
        the call for swapping them: given the two the other way round it
        is a swap, and an unprivileged process is allowed exactly that and
        nothing else. `seteuid` and `setegid` beside it set one id and
        leave the other, which is this with half the arguments.

        It is in POSIX though withdrawn, and both platforms keep it for
        the code that has not moved.
    """
    return external_call["setreuid", Int32, Int32, Int32](ruid, euid)


def setregid(rgid: Int32, egid: Int32) -> Int32:
    """Libc POSIX `setregid` function.

    Reference:
        https://man7.org/linux/man-pages/man2/setregid.2.html

    Description:
        setregid() sets the real and the effective group ID, either or
        both of them, in one call.

    Args:
        rgid: The real group ID to set, or -1 to leave it alone.
        egid: The effective group ID to set, or -1 to leave it alone.

    Returns:
        0 on success, -1 on error.

    Notes:
        The same call as `setreuid` for the group side, -1 and all: it is
        the one that can swap the two group IDs, which is what a program
        that puts a file group's rights down and then back up does.
    """
    return external_call["setregid", Int32, Int32, Int32](rgid, egid)


def alarm(seconds: Int32) -> Int32:
    """Libc POSIX `alarm` function.

    Reference:
        https://man7.org/linux/man-pages/man2/alarm.2.html

    Description:
        alarm() arranges for a `SIGALRM` to arrive in `seconds` seconds.

    Args:
        seconds: How long to wait, or 0 to cancel the one already waiting.

    Returns:
        How many seconds were left on the alarm this one replaces, or 0 if
        there was none.

    Notes:
        One alarm per process: setting a second one replaces the first. It
        does not wait for anything and returns at once.
    """
    return external_call["alarm", Int32, Int32](seconds)


def ualarm(usec: UInt32, interval: UInt32) -> UInt32:
    """Libc BSD `ualarm` function.

    Reference:
        https://man7.org/linux/man-pages/man3/ualarm.3.html

    Args:
        usec: How long to wait, in microseconds, or 0 to cancel the one
            already waiting.
        interval: How long to wait before each one after that, in
            microseconds, or 0 for a single `SIGALRM`.

    Returns:
        How many microseconds were left on the alarm this one replaces,
        which is 0 where there was none.

    Notes:
        `alarm` counted in whole seconds and went off once; this counts in
        microseconds and can go off again and again. Both are the same
        `ITIMER_REAL` underneath — on both platforms this is `setitimer`
        with the microseconds divided up differently — so an `alarm`, a
        `ualarm` and a `setitimer` on `ITIMER_REAL` all replace one
        another and only one of them can be pending.

        What comes back is what was left of the one it replaced, and not
        what it was set to, which is the same thing `setitimer` reports
        through its out argument rather than as its answer.

        `SIGALRM` by default ends the process, so a timer that is set and
        not taken back will do it — not here but somewhere after, which
        is what makes reading the return value of the cancelling call
        worth doing.

        A microsecond count of a million or more is not portable, and the
        two platforms differ on it: Darwin divides it into seconds and
        microseconds as it should, and glibc hands it straight to the
        `tv_usec` of a `setitimer`, which takes less than a million — so
        asking for a second's worth here comes back as -1 with `EINVAL`
        rather than a timer. Nothing about that is in the standard, and
        the standard's own advice is to use `setitimer` for anything
        longer than a second.
    """
    return external_call["ualarm", UInt32, UInt32, UInt32](usec, interval)


def pause() -> Int32:
    """Libc POSIX `pause` function.

    Reference:
        https://man7.org/linux/man-pages/man2/pause.2.html

    Description:
        pause() waits until a signal arrives and its handler returns.

    Returns:
        -1, with `errno` set to `EINTR` when the signal's handler returns,
        which is the only way out of it.

    Notes:
        This does not come back until a signal does, so it is the one call
        here that a program cannot call and then carry on with.
    """
    return external_call["pause", Int32]()


def sleep(seconds: Int32) -> Int32:
    """Libc POSIX `sleep` function.

    Reference:
        https://man7.org/linux/man-pages/man3/sleep.3.html

    Description:
        sleep() waits for `seconds` seconds, or until a signal that is not
        ignored arrives.

    Args:
        seconds: How long to wait.

    Returns:
        0 if the whole time passed, or how many seconds were left when a
        signal cut it short.
    """
    return external_call["sleep", Int32, Int32](seconds)


def nice(inc: Int32) -> Int32:
    """Libc POSIX `nice` function.

    Reference:
        https://man7.org/linux/man-pages/man2/nice.2.html

    Description:
        nice() adds `inc` to how nice this process is, which is how willing
        it is to give up the processor: a bigger number is a politer one.

    Args:
        inc: How much to add, which can be negative, though only a
            privileged process can take away what it did not give.

    Returns:
        The new niceness, which is -1 both when that is the answer and when
        the call failed — check `errno` to tell them apart.

    Notes:
        Darwin answers 0 for success and -1 for failure and does not say
        what the niceness came to, so the two platforms do not mean the
        same thing by this result. Asking for 0 is the portable use.
    """
    return external_call["nice", Int32, Int32](inc)


def getpagesize() -> Int32:
    """Libc `getpagesize` function.

    Reference:
        https://man7.org/linux/man-pages/man2/getpagesize.2.html

    Description:
        getpagesize() returns the size of a page in bytes.

    Returns:
        The size of a page.

    Notes:
        Not in POSIX anymore, which says to ask `sysconf` for `SC_PAGESIZE`
        instead, but it is in both glibc and Darwin and it is the number a
        call like `mmap` wants.
    """
    return external_call["getpagesize", Int32]()


def sysconf(name: c_int) -> c_long:
    """Libc POSIX `sysconf` function.

    Args:
        name: Which limit to ask about, as one of the `_SC_*`.

    Returns:
        The value, or -1 when `name` names nothing the system knows.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/sysconf.3.html).
        Fn signature: `long sysconf(int name)`.

        -1 is both an answer and a failure here, and `errno` is what tells
        them apart: it is left alone when -1 is the value, and set when the
        name was not one this system has. Ask `get_errno` before deciding
        which it was.
    """
    return external_call["sysconf", c_long, c_int](name)


# Which variable `confstr` is asked about, in the same shape as the
# `_SC_*` above and for the same reason: of the twenty-five both platforms
# have, every one is numbered differently. glibc numbers them from 0 in
# POSIX order and XNU from 1 in an order of its own, so `_CS_PATH` is 0
# here and 1 there.
#
# `_CS_GNU_LIBC_VERSION`, `_CS_GNU_LIBPTHREAD_VERSION` and the `_CS_LFS_*`
# are glibc's own and XNU has nothing to answer them; `_CS_DARWIN_USER_*`
# are XNU's. A variable only one side answers is not one this package can
# claim to bind.
comptime CS_PATH: Int32 = 1 if CompilationTarget.is_macos() else 0
comptime CS_POSIX_V6_ILP32_OFF32_CFLAGS: Int32 = (
    2 if CompilationTarget.is_macos() else 1116
)
comptime CS_POSIX_V6_ILP32_OFF32_LDFLAGS: Int32 = (
    3 if CompilationTarget.is_macos() else 1117
)
comptime CS_POSIX_V6_ILP32_OFF32_LIBS: Int32 = (
    4 if CompilationTarget.is_macos() else 1118
)
comptime CS_POSIX_V6_ILP32_OFFBIG_CFLAGS: Int32 = (
    5 if CompilationTarget.is_macos() else 1120
)
comptime CS_POSIX_V6_ILP32_OFFBIG_LDFLAGS: Int32 = (
    6 if CompilationTarget.is_macos() else 1121
)
comptime CS_POSIX_V6_ILP32_OFFBIG_LIBS: Int32 = (
    7 if CompilationTarget.is_macos() else 1122
)
comptime CS_POSIX_V6_LP64_OFF64_CFLAGS: Int32 = (
    8 if CompilationTarget.is_macos() else 1124
)
comptime CS_POSIX_V6_LP64_OFF64_LDFLAGS: Int32 = (
    9 if CompilationTarget.is_macos() else 1125
)
comptime CS_POSIX_V6_LP64_OFF64_LIBS: Int32 = (
    10 if CompilationTarget.is_macos() else 1126
)
comptime CS_POSIX_V6_LPBIG_OFFBIG_CFLAGS: Int32 = (
    11 if CompilationTarget.is_macos() else 1128
)
comptime CS_POSIX_V6_LPBIG_OFFBIG_LDFLAGS: Int32 = (
    12 if CompilationTarget.is_macos() else 1129
)
comptime CS_POSIX_V6_LPBIG_OFFBIG_LIBS: Int32 = (
    13 if CompilationTarget.is_macos() else 1130
)
comptime CS_XBS5_ILP32_OFF32_CFLAGS: Int32 = (
    20 if CompilationTarget.is_macos() else 1100
)
comptime CS_XBS5_ILP32_OFF32_LDFLAGS: Int32 = (
    21 if CompilationTarget.is_macos() else 1101
)
comptime CS_XBS5_ILP32_OFF32_LIBS: Int32 = (
    22 if CompilationTarget.is_macos() else 1102
)
comptime CS_XBS5_ILP32_OFFBIG_CFLAGS: Int32 = (
    24 if CompilationTarget.is_macos() else 1104
)
comptime CS_XBS5_ILP32_OFFBIG_LDFLAGS: Int32 = (
    25 if CompilationTarget.is_macos() else 1105
)
comptime CS_XBS5_ILP32_OFFBIG_LIBS: Int32 = (
    26 if CompilationTarget.is_macos() else 1106
)
comptime CS_XBS5_LP64_OFF64_CFLAGS: Int32 = (
    28 if CompilationTarget.is_macos() else 1108
)
comptime CS_XBS5_LP64_OFF64_LDFLAGS: Int32 = (
    29 if CompilationTarget.is_macos() else 1109
)
comptime CS_XBS5_LP64_OFF64_LIBS: Int32 = (
    30 if CompilationTarget.is_macos() else 1110
)
comptime CS_XBS5_LPBIG_OFFBIG_CFLAGS: Int32 = (
    32 if CompilationTarget.is_macos() else 1112
)
comptime CS_XBS5_LPBIG_OFFBIG_LDFLAGS: Int32 = (
    33 if CompilationTarget.is_macos() else 1113
)
comptime CS_XBS5_LPBIG_OFFBIG_LIBS: Int32 = (
    34 if CompilationTarget.is_macos() else 1114
)


def pathconf(path: c_ptr[UInt8], name: c_int) -> c_long:
    """Libc POSIX `pathconf` function.

    Reference:
        https://man7.org/linux/man-pages/man3/pathconf.3.html

    Description:
        The same question `fpathconf` asks, of a path instead of a
        descriptor. Useful where a descriptor would have to be opened
        first, and for asking about a directory that is about to be
        written into rather than one already open.

    Args:
        path: The file or directory to ask about.
        name: Which knob to ask about, as one of the `PC_*` above.

    Returns:
        The value, or -1 on error with `errno` set.

    Notes:
        Fn signature: `long pathconf(const char *path, int name)`.

        -1 is both an answer and a failure here, and `errno` is what tells
        them apart, exactly as with `fpathconf`.
    """
    return external_call["pathconf", c_long, c_ptr[UInt8], c_int](path, name)


def confstr(name: c_int, buf: c_ptr[UInt8], length: c_size_t) -> c_size_t:
    """Libc POSIX `confstr` function.

    Reference:
        https://man7.org/linux/man-pages/man3/confstr.3p.html

    Args:
        name: Which variable to ask about, as one of the `_CS_*` above.
        buf: Where the answer goes, or NULL to ask only how long it is.
        length: How many bytes `buf` holds, terminator included.

    Returns:
        How many bytes the answer needs, terminator included, which is 0
        when `name` names nothing this system has. The answer is not
        written when `buf` is NULL or `length` is 0, and is truncated
        without a terminator when `length` is too short.

    Notes:
        Fn signature: `size_t confstr(int name, char *buf, size_t len)`.

        The one variable worth asking for by name rather than by number
        is `CS_PATH`, the default search path. The rest are the compiler
        and linker flags for one of the ABIs, which is what a build
        system wants and not much else.
    """
    return external_call["confstr", c_size_t, c_int, c_ptr[UInt8], c_size_t](
        name, buf, length
    )


def usleep(usec: UInt32) -> c_int:
    """Libc POSIX `usleep` function.

    Args:
        usec: How long to sleep, in microseconds.

    Returns:
        0 on success. Otherwise -1 and `errno` is set.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/usleep.3.html).
        Fn signature: `int usleep(useconds_t usec)`.

        POSIX dropped this in 2008 in favour of `nanosleep` and put it back
        in 2024, and every platform that matters kept it throughout. The
        argument is 32 bits, so the longest sleep it can name is a little
        over 71 minutes.
    """
    return external_call["usleep", c_int, UInt32](usec)


def getpgid(pid: c_int) -> c_int:
    """Libc POSIX `getpgid` function.

    Args:
        pid: Which process to ask about, or 0 for this one.

    Returns:
        The process group id. Otherwise -1 and `errno` is set.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man2/getpgid.2.html).
        Fn signature: `pid_t getpgid(pid_t pid)`.
    """
    return external_call["getpgid", c_int, c_int](pid)


def setpgid(pid: c_int, pgid: c_int) -> c_int:
    """Libc POSIX `setpgid` function.

    Args:
        pid: Which process to move, or 0 for this one.
        pgid: Which process group to move it into, or 0 to make a new one
            with `pid` as its leader.

    Returns:
        0 on success. Otherwise -1 and `errno` is set.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man2/setpgid.2.html).
        Fn signature: `int setpgid(pid_t pid, pid_t pgid)`.

        A process may set its own group and its children's, and nothing
        else's: `EPERM` for a process that is not one of those, and
        `EACCES` for a child that has gone on to `execve`.
    """
    return external_call["setpgid", c_int, c_int, c_int](pid, pgid)


def daemon(nochdir: c_int, noclose: c_int) -> c_int:
    """Libc BSD `daemon` function.

    Reference:
        https://man7.org/linux/man-pages/man3/daemon.3.html

    Description:
        The word that cuts a process
        loose from the asking that
        started it: the asking goes
        away, and the one that goes
        on has a session of its own,
        at the desk the asking says
        (its own, when the first
        argument says so), with the
        streams the asking kept (its
        own, when the second says
        keep them). The word is said
        by one that goes away: what
        goes on is the one the word
        left behind.

    Args:
        nochdir: Whether the desk
            stays where it is, said
            so; otherwise the root.
        noclose: Whether the streams
            the asking kept stay kept,
            said so; otherwise they
            are closed.

    Returns:
        0 when the cutting loose was
        had on, or -1 with `errno`
        set.
    """
    return external_call["daemon", c_int, c_int, c_int](nochdir, noclose)


def getsid(pid: c_int) -> c_int:
    """Libc POSIX `getsid` function.

    Args:
        pid: Which process to ask about, or 0 for this one.

    Returns:
        The session id. Otherwise -1 and `errno` is set.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man2/getsid.2.html).
        Fn signature: `pid_t getsid(pid_t pid)`.
    """
    return external_call["getsid", c_int, c_int](pid)


def setsid() -> c_int:
    """Libc POSIX `setsid` function.

    Returns:
        The new session id, which is this process's id. Otherwise -1 and
        `errno` is set.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man2/setsid.2.html).
        Fn signature: `pid_t setsid(void)`.

        `EPERM` when the caller already leads a process group, since a
        session leader that kept its old group would have one foot in each
        session. Fork first and call this from the child.
    """
    return external_call["setsid", c_int]()


def gethostname(name: c_ptr[UInt8], length: c_size_t) -> c_int:
    """Libc POSIX `gethostname` function.

    Reference:
        https://man7.org/linux/man-pages/man2/gethostname.2.html

    Description:
        Asks the kernel for the name this host is known by, the same
        `uname` reports in its `nodename` field, the same that
        `/proc/sys/kernel/hostname` is here. What it is set to is set
        at boot and not by a process.

    Args:
        name: Where the name is written, as a NUL-terminated C string
            when the name fits and a C string of that length, NUL at
            the end, when it does not. The same pointer, for either
            result.
        length: The room `name` has, in bytes. POSIX leaves a length
            too small undefined; this package's own tests never hand
            one that is too small.

    Returns:
        0 when the name is written, or -1 with `errno` set when it is
        not — `ENAMETOOLONG` on glibc, which is what it calls a
        buffer smaller than the name is. Darwin answers 0 in that case
        and writes what fits.

    Notes:
        Fn signature: `int gethostname(char *name, size_t len)`.

        The two platforms disagree about a short buffer: glibc answers
        -1 with `ENAMETOOLONG` and writes nothing, Darwin answers 0
        and truncates to the room it was given. There is no answer
        that is right for both, and this binding does not pick one:
        the tests use a buffer that holds the longest hostname there
        is and ask for the call, not for what it does on overflow.
    """
    return external_call["gethostname", c_int, c_ptr[UInt8], c_size_t](
        name, length
    )


def getdtablesize() -> c_int:
    """Libc BSD `getdtablesize` function.

    Description:
        Says how many descriptors this process may have open at once.

    Returns:
        That number, which is never fewer than a process may count
        on being allowed.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/getdtablesize.3.html).
        Fn signature: `int getdtablesize(void)`.

        This is the soft limit, which is to say the one that may be
        raised: `getrlimit` with `RLIMIT_NOFILE` is what says what it
        is and what it may be raised to, and is the one to reach for
        where either is wanted. This one says only the one that is in
        force now.
    """
    return external_call["getdtablesize", c_int]()


def getdomainname(name: c_ptr[UInt8], length: c_size_t) -> c_int:
    """Libc BSD `getdomainname` function.

    Description:
        Says the name of the NIS domain this machine is in.

    Args:
        name: Where to write it, which is written to.
        length: How much room that is.

    Returns:
        0 where it was written, and -1 where it was not, with `errno`
        saying why.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/getdomainname.3.html).
        Fn signature: `int getdomainname(char *name, size_t len)`.

        This is `uname` asking for one field, and like it, what comes
        back is the machine's own to say and is not to be held to any
        particular characters: a machine with no domain name is a
        machine with no domain name, and what is written may be
        nothing at all.
    """
    return external_call["getdomainname", c_int, c_ptr[UInt8], c_size_t](
        name, length
    )


def getgroups(size: c_int, list: c_ptr[c_uint]) -> c_int:
    """Libc POSIX `getgroups` function.

    Description:
        Says which groups besides its own this process is in.

    Args:
        size: How many of them there is room for in `list`, or 0 to be
            told only how many there are.
        list: Where to put them, which is written to, or a null
            pointer where only the count is wanted.

    Returns:
        How many there are, or -1 where that could not be said, with
        `errno` saying why.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/getgroups.3.html).
        Fn signature: `int getgroups(int size, gid_t list[])`.

        Asked with a `size` of 0 it says how many there are and writes
        nothing, which is how the room is come by before it is asked
        for — a call given too little room answers -1 with `errno` set
        to `EINVAL` rather than writing as many as would fit.

        The group this process is in of its own may or may not be
        among them, which is another thing the two platforms need not
        agree on.
    """
    return external_call["getgroups", c_int, c_int, c_ptr[c_uint]](size, list)


def gethostid() -> c_long:
    """Libc BSD `gethostid` function.

    Description:
        Says the number this machine is known by on its network.

    Returns:
        That number.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/gethostid.3.html).
        Fn signature: `long gethostid(void)`.

        Where it comes from is the platform's own to say: it is made
        from the address the machine has on its network where there
        is one, and where there is not, what comes back need not be
        anything in particular. Nothing about the number is to be held
        to, only that it can be asked for.
    """
    return external_call["gethostid", c_long]()


def getpgrp() -> c_int:
    """Libc POSIX `getpgrp` function.

    Description:
        Says which process group this one is in.

    Returns:
        The group's number, which is the number of the process that
        leads it.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/getpgrp.3.html).
        Fn signature: `pid_t getpgrp(void)`.

        This is `getpgid` asking about the calling process, and it
        cannot fail. What it hands back is never 0: the number of a
        process group is the number of the process leading it, and no
        process is numbered 0.
    """
    return external_call["getpgrp", c_int]()


def setpgrp() -> c_int:
    """C library `setpgrp` function.

    Reference:
        https://man7.org/linux/man-pages/man3/setpgid.3.html

    Description:
        The word that makes this
        one its own: the asking
        leaves the group it was
        put in and leads the one
        that carries its number,
        which is what `setpgid`
        says with both numbers
        being this one's.

    Returns:
        0 when the group was
        made, or -1 with `errno`
        set.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/setpgrp.3p.html).
        Fn signature: `int setpgrp(void)`.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["setpgrp", c_int]()
    else:
        return -1


def getusershell() -> c_ptr[UInt8]:
    """Libc BSD `getusershell` function.

    Description:
        Hands back the next shell a user may have, walking the list of
        them from the beginning.

    Returns:
        A pointer to the path of the next one, or a null pointer where
        the list is at its end.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/getusershell.3.html).
        Fn signature: `char *getusershell(void)`.

        `setusershell` puts the walk back at the beginning and
        `endusershell` shuts it, and the three go together: what comes
        back points into storage the library keeps, so it is read
        before the next call rather than held.

        Which shells are in the list is the machine's own to say, and
        a machine with no list at all is one where the first call here
        hands back nothing.
    """
    return external_call["getusershell", c_ptr[UInt8]]()


def setusershell():
    """Libc BSD `setusershell` function.

    Description:
        Puts the walk over the shells a user may have back at the
        beginning.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/getusershell.3.html).
        Fn signature: `void setusershell(void)`.

        This is what is called before `getusershell` is asked for the
        first of them, there being only one walk and its place being
        kept between calls.
    """
    external_call["setusershell", NoneType]()


def endusershell():
    """Libc BSD `endusershell` function.

    Description:
        Shuts the walk over the shells a user may have.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/getusershell.3.html).
        Fn signature: `void endusershell(void)`.

        What this gives back is whatever was opened to read the list,
        and after it the walk is at its beginning again.
    """
    external_call["endusershell", NoneType]()


def getlogin() -> c_ptr[UInt8]:
    """Libc POSIX `getlogin` function.

    Description:
        Says the name of the user who is logged in on the controlling
        terminal of this process, as the login accounting file has it.

    Returns:
        A pointer to the name, or a null pointer where there is no
        such user to be found, with `errno` saying why.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/getlogin.3.html).
        Fn signature: `char *getlogin(void)`.

        The name is what the accounting file says rather than what
        `getuid` says: a process that has changed user keeps being
        answered with the name it was logged in under.

        The pointer is into storage the library keeps, and the next
        call replaces what is there, so it is read rather than held.
        A process with no controlling terminal — or one the
        accounting file says nothing about, which is what a machine
        running a suite of tests is — is answered with a null pointer,
        and that is an answer rather than a failure.
    """
    return external_call["getlogin", c_ptr[UInt8]]()


def getlogin_r(name: c_ptr[UInt8], namesize: c_size_t) -> c_int:
    """Libc POSIX `getlogin_r` function.

    Description:
        Says the name of the user who is logged in on the controlling
        terminal of this process, writing it into the caller's buffer
        rather than into storage of the library's own.

    Args:
        name: Where to write the name, as a string with a NUL on its
            end.
        namesize: How much room `name` has, in bytes.

    Returns:
        0 where the name is written, or the error number itself where
        it is not — this one answers with the number rather than with
        -1, and leaves `errno` alone.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/getlogin_r.3.html).
        Fn signature: `int getlogin_r(char *name, size_t namesize)`.

        A buffer too small for the name is answered with `ERANGE`, so
        the room to give is the longest name there can be rather than
        the name there happens to be.
    """
    return external_call["getlogin_r", c_int, c_ptr[UInt8], c_size_t](
        name, namesize
    )


def sync() raises:
    """Libc POSIX `sync` function.

    Description:
        Asks for every write the kernel is holding back — every file
        on every filesystem — to be started on its way to the disk.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man2/sync.2.html).
        Fn signature: `void sync(void)`.

        This comes back once the asking is done, not once the writing
        is: which writes have landed by then is nothing the call
        promises, and that is the difference between it and `fsync`,
        which waits for one file and answers for that file. Nothing
        is reported back, so there is no answer to read.
    """
    external_call["sync", NoneType]()


def ttyslot() -> c_int:
    """Libc Legacy `ttyslot` function.

    Description:
        Says which line of the machine's file of login terminals the
        controlling terminal of this process is on.

    Returns:
        The line number, counting from 1, or 0 where there is no
        controlling terminal to look for or no such file to look in.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/ttyslot.3.html).
        Fn signature: `int ttyslot(void)`.

        The file is the machine's own to have, and a machine without
        one — which is most of the ones running the Linux this
        package is developed against — is answered with 0 whatever
        terminal the process is on.

        glibc declares this one in `<utmp.h>` and Darwin in
        `<unistd.h>`, which is the one of the two this package keeps
        it in.
    """
    return external_call["ttyslot", c_int]()


def getwd(buf: c_ptr[UInt8]) -> c_ptr[UInt8]:
    """Libc BSD `getwd` function.

    Description:
        Says the directory this process is in, as a path all the way
        from the root.

    Args:
        buf: Where to write it, which has to hold `PATH_MAX`
            characters and is written to.

    Returns:
        `buf` where it was written, or a null pointer where it could
        not be, with `errno` saying why.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/getwd.3.html).
        Fn signature: `char *getwd(char *buf)`.

        This is `getcwd` that cannot be told how much room there is,
        which is why it is the one to leave alone: it will write past
        the end of a buffer shorter than the longest path there can
        be. `getcwd` is the one that takes the room as an argument,
        and is the one to reach for.

        The room has to be `PATH_MAX` long, and that is not a number
        this package hands out.
    """
    return external_call["getwd", c_ptr[UInt8], c_ptr[UInt8]](buf)


def tcgetpgrp(fildes: c_int) -> c_int:
    """Libc POSIX `tcgetpgrp` function.

    Args:
        fildes: A descriptor for the terminal to ask about.

    Returns:
        The process group in the foreground of that terminal, or -1
        where the descriptor is not a terminal.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/tcgetpgrp.3p.html).
        Fn signature: `pid_t tcgetpgrp(int fildes)`.

        A terminal has one foreground group, and it belongs to the
        terminal rather than to any process: a process may ask about a
        terminal it is not in the foreground of and be answered rather
        than refused, and more than one process asking gets the same
        answer. What is refused is asking about something that is not a
        terminal at all, which is -1 with `ENOTTY`.

        The descriptor only has to be one for that terminal, so it need
        not be a standard one and need not be the one the group was set
        through. A terminal that nothing has been put in the foreground
        of answers 0 on Linux.

        A session leader with no terminal of its own takes the first one
        it opens, and that terminal's foreground group becomes the
        leader's own -- which is how a process ends up with a terminal
        worth asking about in the first place.
    """
    return external_call["tcgetpgrp", c_int, c_int](fildes)


def tcsetpgrp(fildes: c_int, pgrp_id: c_int) -> c_int:
    """Libc POSIX `tcsetpgrp` function.

    Args:
        fildes: A descriptor for the terminal whose foreground group is
            to be changed.
        pgrp_id: The process group to put in the foreground of it.

    Returns:
        0 where the group was taken, or -1 where it was not.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/tcsetpgrp.3p.html).
        Fn signature: `int tcsetpgrp(int fildes, pid_t pgrp_id)`.

        The group has to be one in the caller's session. A group in no
        session at all, or in a different one, is refused with `EPERM`
        and the terminal is left as it was -- so a call that fails has
        changed nothing, and that is worth knowing because the caller
        cannot go back and read what the group used to be after a
        partial write.

        The caller is expected to be in the foreground of that terminal
        already. Where it is not, the call raises `SIGTTOU` against the
        caller's process group before doing anything, and the default
        for that signal stops the process, so a caller that means to
        hand the foreground on has to have that signal blocked or
        ignored first. That is a rule about the signal rather than about
        the call, and it is why the group that sets this in anger is a
        shell putting a job in the foreground rather than the job
        itself.
    """
    return external_call["tcsetpgrp", c_int, c_int, c_int](fildes, pgrp_id)


def brk(addr: c_ptr[c_void]):
    """Libc BSD `brk` function, bound without the value it hands back:
    where the end went is read back with `sbrk(0)`, which is the reading
    this call is paired with.

    Args:
        addr: Where the end of the data segment is to be put.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man2/brk.2.html).
        Fn signature: `int brk(void *addr)`.

        Darwin declares this one as a `void *` returning `void *` taker, so
        the two platforms do not agree about what the call hands back, and
        what is bound is the call rather than the answer: reading an int out
        of a returned pointer is reading whatever the low half of it holds.

        glibc moves the break and says whether it went. Darwin does not
        implement the call at all: `Libc/emulated/brk.c` sets `errno` to
        `ENOMEM` and returns without looking at its argument, so the break
        there is moved by `sbrk` and never moved back.

        The break is not this program's alone to move: the allocator grows
        the segment by the same means, so a caller that moves the break owes
        it a move back before anything is asked of the allocator again.
    """
    external_call["brk", NoneType, c_ptr[c_void]](addr)


def sbrk(increment: c_long) -> c_ptr[c_void]:
    """Libc BSD `sbrk` function.

    Reference:
        https://man7.org/linux/man-pages/man2/sbrk.2.html

    Args:
        increment: How far to move the end of the data segment, in
            bytes, positive to grow it and negative to shrink it.

    Returns:
        Where the end of the data segment was before the move, or
        `(void *) -1` where the move did not happen, with `errno` set.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man2/sbrk.2.html).
        Fn signature: `void *sbrk(intptr_t increment)`.

        An `increment` of 0 moves nothing and answers with where the
        break is, which is the reading this call is most often asked
        for. What comes back is the old end and not the new one, which
        is where the memory this call handed over begins -- the one
        call in the library whose return value is an address the
        caller may write to without anything else having been asked.

        The break is not this program's alone to move: the allocator
        grows the segment by the same means, so a caller that moves the
        break owes it a move back before anything is asked of the
        allocator again.
    """
    return external_call["sbrk", c_ptr[c_void], c_long](increment)


def copy_file_range(
    fd_in: Int32,
    off_in: c_ptr[Int64],
    fd_out: Int32,
    off_out: c_ptr[Int64],
    count: UInt64,
    flags: UInt32,
) -> Int:
    """Libc POSIX `copy_file_range` function.

    Reference:
        https://man7.org/linux/man-pages/man2/copy_file_range.2.html

    Description:
        copy_file_range() copies count bytes from the file associated with fd_in
        to the file associated with fd_out, working through the kernel rather
        than through a user-space buffer: the bytes go from one page cache to
        the other, and never come up to the caller and back down.

    Args:
        fd_in: The file to copy from.
        off_in: Where the position to copy from is, and where the position
            that was copied to is put back; null means the file's own
            position is used and advanced instead.
        fd_out: The file to copy into.
        off_out: The same, for the file being written.
        count: Number of bytes to copy.
        flags: None the kernel answers to yet; zero goes.

    Returns:
        How many bytes were copied, which can be short when one of the
        files ran out before the count did -- a copy that asked for the
        whole of a file shorter than the count comes back with what was
        there, and the next ask comes back with zero -- or -1 with
        `errno` set. A position that was given is advanced by what was
        copied; a file's own position is too, when it was used.
    """
    return external_call[
        "copy_file_range",
        Int,
        Int32,
        c_ptr[Int64],
        Int32,
        c_ptr[Int64],
        UInt64,
        UInt32,
    ](fd_in, off_in, fd_out, off_out, count, flags)


# `close_range` asks for the descriptors of a span to be closed
# at one descent, and its flag asks for the span to be kept and
# marked instead: the two bits are Linux's own, from a header of
# its own, and there is no Darwin name for either.
comptime CLOSE_RANGE_UNSHARE: Int32 = 1 << 1
comptime CLOSE_RANGE_CLOEXEC: Int32 = 1 << 2


def close_range(first: UInt32, last: UInt32, flags: Int32) -> Int32:
    """C library <unistd.h> function `close_range`.

    Reference:
        https://man7.org/linux/man-pages/man2/close_range.2.html

    Description:
        Closes every descriptor in the span `first` through `last`,
        inclusive, in one descent -- the work a process that means
        to run another image would otherwise do descriptor by
        descriptor, and the closing of a descriptor whose number
        the process never knew is no error here, because the span
        is the promise and not a list of names. a number with no top in
        `last` is how the span says "everything from here up".

    Args:
        first: The lowest descriptor number in the span.
        last: The highest descriptor number in the span, which may
            be the largest descriptor number there is, where the span has no top.
        flags: 0, or `CLOSE_RANGE_CLOEXEC` to mark the span for
            closing at the next exec rather than closing it now.

    Returns:
        0 on success, or -1 with `errno` saying why.

    Notes:
        Linux-specific; the wrapper has been in the C library
        since 2.34. The flag is the part worth words for: with
        `CLOSE_RANGE_CLOEXEC` the descriptors stay open and are
        told, each of them, to close themselves when the next
        image takes the process over -- which is the difference
        between throwing a bridge away and wiring it to fall
        when the next train is on it, and the caller that runs
        a child and wants its own descriptors gone from the
        child's table does it without closing anything in
        between. A span of numbers with nothing open in it
        answers 0 as well, which is honest: the promise has
        been kept, there simply was nothing to keep it against.

        `close` on its own closes what is named, and errors
        when the name is not open. `close_range` closes what
        lies in the span, and cannot be told the difference
        between a span that was empty and one that emptied.
    """
    return external_call["close_range", Int32, UInt32, UInt32, Int32](
        first, last, flags
    )


def faccessat(
    dirfd: c_int, path: c_ptr[UInt8], mode: Int32, flags: Int32
) -> Int32:
    """C library <unistd.h> function `faccessat`.

    Reference:
        https://man7.org/linux/man-pages/man3/faccessat.3.html

    Description:
        The question `access` asks, of a path that is named
        relative to a directory rather than to the working one --
        which is the way of asking that cannot be led astray
        between the open and the check, the name being taken
        where the descriptor says and nowhere else.

    Args:
        dirfd: A descriptor for the directory `path` is relative to,
            or `AT_FDCWD` for the working directory.
        path: The path to ask after.
        mode: The asking `access` takes: 0 to ask only that the file
            is there, and the read, write and execute bits where the
            caller means to ask after what it may do.
        flags: 0, or `AT_SYMLINK_NOFOLLOW` to ask after the link
            itself rather than the file it leads to.

    Returns:
        0 where the answer is yes, -1 with `errno` saying no and
        why.

    Notes:
        The wrapper has been in the C library since 2.4. The
        asking is the process's real permissions and not the
        ids the caller may have put on: the kernel answers for
        what this process may do, which is the same honest
        answer `access` gives, taken now at a directory rather
        than at the working one. The flag is the part a caller
        of `access` has never had: a link asked by `access` is
        always the file it leads to, and the caller that wants
        to know whether the link itself is reachable has no
        way to say so -- `faccessat` has the flag for it.
    """
    return external_call["faccessat", Int32, c_int, c_ptr[UInt8], Int32, Int32](
        dirfd, path, mode, flags
    )


def closefrom(lowfd: c_int) raises:
    """C library <unistd.h> function `closefrom`.

    Reference:
        https://man7.org/linux/man-pages/man3/close_range.3.html

    Description:
        Closes every descriptor from `lowfd` up, in one descent --
        the tail of the work `close_range` does, the span having
        no top: from here to the highest number there is.

    Args:
        lowfd: The lowest descriptor number to close, which the
            span closes and every number above.


    Notes:
        The C library's own answer to this call is void: a span
        with no top is a call that cannot be refused, and a call
        that cannot be refused is a call that reports nothing.
        The wrapper has been in the C library since 2.34, and the
        work is the span with no top: `close_range(lowfd,
        UINT32_MAX, 0)` is what it asks for, said without a name
        this package binds -- the closing of a descriptor whose
        number the process never knew is no error here, because
        the span is the promise and not a list of names.
    """
    external_call["closefrom", NoneType, c_int](lowfd)


def getresuid(
    ruid: c_ptr[UInt32], euid: c_ptr[UInt32], suid: c_ptr[UInt32]
) -> Int32:
    """C library <unistd.h> function `getresuid`.

    Reference:
        https://man7.org/linux/man-pages/man2/getresuid.2.html

    Description:
        The three numbers of the user the process runs as: the
        one it was born with, the one its permissions are read
        by, and the one it was and could be again -- the asking
        writes all three where they are pointed at, which is
        the asking the pair of calls that read one apiece
        cannot do in one word.

    Args:
        ruid: Where the real number -- the one it was born with
            -- is written.
        euid: Where the effective number -- the one its
            permissions are read by -- is written.
        suid: Where the saved number -- the one it was and
            could be again -- is written.

    Returns:
        0 on success, -1 with `errno` saying why on a failure.

    Notes:
        The wrapper has been in the C library since 2.2.5, and
        it is the kernel's own asking rather than POSIX's: what
        POSIX asks for is the pair of numbers, and the third --
        the one it was and could be again -- is the kernel's
        own keeping, had here where the kernel keeps it. A
        process the whole way through as one user has three
        numbers that are the same, and the asking still says
        all three, each where it is pointed at.
    """
    return external_call[
        "getresuid", Int32, c_ptr[UInt32], c_ptr[UInt32], c_ptr[UInt32]
    ](ruid, euid, suid)


def getresgid(
    rgid: c_ptr[UInt32], egid: c_ptr[UInt32], sgid: c_ptr[UInt32]
) -> Int32:
    """C library <unistd.h> function `getresgid`.

    Reference:
        https://man7.org/linux/man-pages/man2/getresuid.2.html

    Description:
        The three numbers of the group the process runs as --
        the one it was born with, the one its permissions are
        read by, and the one it was and could be again -- the
        asking of the user's three numbers said for the group
        it stands in.

    Args:
        rgid: Where the real number is written.
        egid: Where the effective number is written.
        sgid: Where the saved number is written.

    Returns:
        0 on success, -1 with `errno` saying why on a failure.

    Notes:
        The wrapper has been in the C library since 2.2.5, and
        it is the kernel's own asking as the user's is: the
        three numbers of the group are kept the way the three
        of the user are, and the asking writes all three where
        they are pointed at. Darwin's libSystem has no such
        call to ask, so the asking is had where the kernel
        keeps the third number.
    """
    return external_call[
        "getresgid", Int32, c_ptr[UInt32], c_ptr[UInt32], c_ptr[UInt32]
    ](rgid, egid, sgid)


def setresuid(ruid: c_uint, euid: c_uint, suid: c_uint) -> c_int:
    """C library <unistd.h> function `setresuid`.

    Reference:
        https://man7.org/linux/man-pages/man2/setresuid.2.html

    Description:
        Sets the three numbers of the user the process runs
        as -- the one it was born with, the one its permissions
        are read by, and the one it was and could be again --
        each to what the caller says, where a word that is
        nothing but the biggest number there is means leave
        what is there, and a word the process is not allowed
        to say is refused.

    Args:
        ruid: The real number, or the biggest number there is
            to leave what is there.
        euid: The effective number, or the biggest number
            there is to leave what is there.
        suid: The saved number, or the biggest number there is
            to leave what is there.

    Returns:
        0 on success, -1 with `errno` saying why on a failure.

    Notes:
        The wrapper has been in the C library since 2.2.5, and
        it is the kernel's own setting rather than POSIX's:
        what POSIX says is the pair, and the third -- the one
        the process was and could be again -- is the kernel's
        own word. A process that is not the user it runs as
        cannot say a number it is not, and the asking of three
        numbers none of them are is refused with `EPERM`, the
        asking of the ones it already is being answered with
        nothing done and nothing said. Darwin's libSystem has
        no such call to say, so the setting is had where the
        kernel keeps the third number.
    """
    return external_call["setresuid", c_int, c_uint, c_uint, c_uint](
        ruid, euid, suid
    )


def setresgid(rgid: c_uint, egid: c_uint, sgid: c_uint) -> c_int:
    """C library <unistd.h> function `setresgid`.

    Reference:
        https://man7.org/linux/man-pages/man2/setresuid.2.html

    Description:
        Sets the three numbers of the group the process runs
        as -- the one it was born with, the one its permissions
        are read by, and the one it was and could be again --
        the saying of the user's three numbers said for the
        group it stands in.

    Args:
        rgid: The real number, or the biggest number there is
            to leave what is there.
        egid: The effective number, or the biggest number there
            is to leave what is there.
        sgid: The saved number, or the biggest number there is
            to leave what is there.

    Returns:
        0 on success, -1 with `errno` saying why on a failure.

    Notes:
        The wrapper has been in the C library since 2.2.5, and
        it is the kernel's own setting as the user's is: the
        three numbers of the group are kept the way the three
        of the user are, a process that is not the group it
        runs as cannot say a number it is not, and the asking
        of three numbers none of them are is refused with
        `EPERM`. Darwin's libSystem has no such call to say,
        so the setting is had where the kernel keeps the third
        number.
    """
    return external_call["setresgid", c_int, c_uint, c_uint, c_uint](
        rgid, egid, sgid
    )


comptime ADDR_NO_RANDOMIZE: c_ulong = 0x00040000


def personality(persona: c_ulong) -> c_long:
    """C library <sys/personality.h> function `personality`.

    Reference:
        https://man7.org/linux/man-pages/man2/personality.2.html

    Description:
        The persona the process keeps -- the word of how the
        kernel presents itself to what the process does, one
        flag of which is whether the addresses the kernel
        hands out are shuffled or not. The asking of the
        biggest number there is says what the persona is and
        leaves it, and the saying of another word makes that
        word the persona and says back the one it replaced.

    Args:
        persona: The word to keep as the persona, or the
            biggest number there is to ask what it is and
            leave it.

    Returns:
        The persona that was kept before the saying -- the
        asking of the biggest number there is being answered
        with the persona itself.

    Notes:
        The wrapper has been in the C library since 2.2.5, and
        it is the kernel's own word and not POSIX's: what
        POSIX says of the process is its numbers, and the
        persona is how the kernel presents itself, which is a
        thing a caller keeps to itself until the saying of it.
        The flag for the shuffling of addresses is the one a
        caller says to have the kernel hand the same addresses
        every time, which is what a caller that is looking for
        something that moves asks for -- and the persona that
        was there is what the saying says back, which is the
        thing to keep for the saying that puts it back.
        Darwin's libSystem has no such call to ask, so the
        persona is had where the kernel keeps it.
    """
    return external_call["personality", c_long, c_ulong](persona)


def setdomainname(name: c_ptr[UInt8], length: c_size_t) -> c_int:
    """C library <unistd.h> function `setdomainname`.

    Reference:
        https://man7.org/linux/man-pages/man2/setdomainname.2.html

    Description:
        Says again the name of the network domain the machine
        stands in -- the word the asking of the domain name
        reads -- and the saying of it is not the saying of the
        hostname: it is the NIS domain the machine is told it
        belongs to, and a process that is not allowed to say
        it is refused whatever it says, even the name the
        machine already goes by.

    Args:
        name: The name, ended with nothing.
        length: The length of the name said, not counting the
            ending.

    Returns:
        0 on success, -1 with `errno` saying why on a failure.

    Notes:
        The wrapper has been in the C library since 2.2.5, and
        it is the kernel's own setting and not POSIX's: what
        POSIX says of the machine is the hostname, and the
        domain is the word of which NIS ground the machine
        stands in -- a thing kept where the kernel keeps it,
        and said by a process that is allowed to say it. A
        process that is not allowed is refused with `EPERM`
        whatever the name it says, even the name the machine
        already goes by, the asking of the length too long for
        the kernel's word being refused the same way before
        the kernel looks at what is said. Darwin's libSystem
        has no such call to say, so the saying is had where
        the kernel keeps the domain.
    """
    return external_call["setdomainname", c_int, c_ptr[UInt8], c_size_t](
        name, length
    )


def _exit(p0: c_int) -> NoneType:
    """Libc C function `_exit`.

    Prototype:
        void _exit(int)

    Description:
        Ends the calling process at once without running exit handlers.

    Args:
        p0: The int C takes.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking does nothing.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["_exit", NoneType, c_int](p0)
    else:
        return


def execl(p0: c_ptr[UInt8], p1: c_ptr[UInt8]) -> c_int:
    """Libc C function `execl`.

    Prototype:
        int execl(const char *, const char *)

    Description:
        The C library function execl.

    Args:
        p0: The const char * C takes.
        p1: The const char * C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["execl", c_int, c_ptr[UInt8], c_ptr[UInt8]](p0, p1)
    else:
        return Int32(-1)


def execle(p0: c_ptr[UInt8], p1: c_ptr[UInt8]) -> c_int:
    """Libc C function `execle`.

    Prototype:
        int execle(const char *, const char *)

    Description:
        The C library function execle.

    Args:
        p0: The const char * C takes.
        p1: The const char * C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["execle", c_int, c_ptr[UInt8], c_ptr[UInt8]](
            p0, p1
        )
    else:
        return Int32(-1)


def execlp(p0: c_ptr[UInt8], p1: c_ptr[UInt8]) -> c_int:
    """Libc C function `execlp`.

    Prototype:
        int execlp(const char *, const char *)

    Description:
        The C library function execlp.

    Args:
        p0: The const char * C takes.
        p1: The const char * C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["execlp", c_int, c_ptr[UInt8], c_ptr[UInt8]](
            p0, p1
        )
    else:
        return Int32(-1)


def getpw(p0: UInt32, p1: c_ptr[UInt8]) -> c_int:
    """Libc C function `getpw`.

    Prototype:
        int getpw(__uid_t, char *)

    Description:
        Looks up a user name by user id.

    Args:
        p0: The __uid_t C takes.
        p1: The char * C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["getpw", c_int, UInt32, c_ptr[UInt8]](p0, p1)
    else:
        return Int32(-1)


def lchmod(p0: c_ptr[UInt8], p1: UInt32) -> c_int:
    """Libc C function `lchmod`.

    Prototype:
        int lchmod(const char *, __mode_t)

    Description:
        Changes the mode of a path without following a symbolic link.

    Args:
        p0: The const char * C takes.
        p1: The __mode_t C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["lchmod", c_int, c_ptr[UInt8], UInt32](p0, p1)
    else:
        return Int32(-1)


def revoke(p0: c_ptr[UInt8]) -> c_int:
    """Libc C function `revoke`.

    Prototype:
        int revoke(const char *)

    Description:
        Revokes access to a terminal.

    Args:
        p0: The const char * C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["revoke", c_int, c_ptr[UInt8]](p0)
    else:
        return Int32(-1)


def setgroups(p0: c_size_t, p1: c_ptr[UInt32]) -> c_int:
    """Libc C function `setgroups`.

    Prototype:
        int setgroups(size_t, const __gid_t *)

    Description:
        Sets the supplementary group ids of the process.

    Args:
        p0: The size_t C takes.
        p1: The const __gid_t * C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["setgroups", c_int, c_size_t, c_ptr[UInt32]](
            p0, p1
        )
    else:
        return Int32(-1)


def setlogin(p0: c_ptr[UInt8]) -> c_int:
    """Libc C function `setlogin`.

    Prototype:
        int setlogin(const char *)

    Description:
        Sets the login name of the session.

    Args:
        p0: The const char * C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["setlogin", c_int, c_ptr[UInt8]](p0)
    else:
        return Int32(-1)


struct timezone:
    """A C `struct timezone`: the obsolete timezone pair."""

    var _slots: Array[UInt64, 1]

    def __init__(out self):
        self._slots = Array[UInt64, 1](fill=0)


def settimeofday(p0: c_ptr[timeval], p1: c_ptr[timezone]) -> c_int:
    """Libc C function `settimeofday`.

    Prototype:
        int settimeofday(const struct timeval *, const struct timezone *)

    Description:
        Sets the system time and timezone.

    Args:
        p0: The const struct timeval * C takes.
        p1: The const struct timezone * C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "settimeofday", c_int, c_ptr[timeval], c_ptr[timezone]
        ](p0, p1)
    else:
        return Int32(-1)


def profil(
    p0: c_ptr[c_ushort], p1: c_size_t, p2: c_size_t, p3: c_uint
) -> c_int:
    """Libc C function `profil`.

    Prototype:
        int profil(short unsigned int *, size_t, size_t, unsigned int)

    Description:
        Controls the execution-time profile buffer.

    Args:
        p0: The short unsigned int * C takes.
        p1: The size_t C takes.
        p2: The size_t C takes.
        p3: The unsigned int C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "profil", c_int, c_ptr[c_ushort], c_size_t, c_size_t, c_uint
        ](p0, p1, p2, p3)
    else:
        return Int32(-1)


def mount(
    p0: c_ptr[UInt8],
    p1: c_ptr[UInt8],
    p2: c_ptr[UInt8],
    p3: c_ulong,
    p4: c_ptr[c_void],
) -> c_int:
    """Libc C function `mount`.

    Prototype:
        int mount(const char *, const char *, const char *, long unsigned int, const void *)

    Description:
        Mounts a filesystem.

    Args:
        p0: The const char * C takes.
        p1: The const char * C takes.
        p2: The const char * C takes.
        p3: The long unsigned int C takes.
        p4: The const void * C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "mount",
            c_int,
            c_ptr[UInt8],
            c_ptr[UInt8],
            c_ptr[UInt8],
            c_ulong,
            c_ptr[c_void],
        ](p0, p1, p2, p3, p4)
    else:
        return Int32(-1)


def umount(p0: c_ptr[UInt8]) -> c_int:
    """Libc C function `umount`.

    Prototype:
        int umount(const char *)

    Description:
        Unmounts a filesystem.

    Args:
        p0: The const char * C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["umount", c_int, c_ptr[UInt8]](p0)
    else:
        return Int32(-1)


def umount2(p0: c_ptr[UInt8], p1: c_int) -> c_int:
    """Libc C function `umount2`.

    Prototype:
        int umount2(const char *, int)

    Description:
        Unmounts a filesystem with flags.

    Args:
        p0: The const char * C takes.
        p1: The int C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["umount2", c_int, c_ptr[UInt8], c_int](p0, p1)
    else:
        return Int32(-1)
