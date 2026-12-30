# -----------------------------------
# author: llango
# email: rontomai@gmail.com
# github: github.com/llango
# ----------------------------------
from std.memory import Pointer
from std.ffi import external_call
from std.sys import CompilationTarget
from libc.constant import Int32, c_int, c_ptr, c_size_t, c_uint, c_void
from libc.sched import sched_param
from libc.time import timespec

# POSIX leaves the values of these two up to the platform. glibc
# says JOINABLE is 0 and DETACHED is 1; Darwin says 1 and 2. A test
# that wants the opposite of the one it just read should ask for
# the other constant rather than pick a number.
comptime PTHREAD_CREATE_JOINABLE: Int32 = 1 if CompilationTarget.is_macos() else 0
comptime PTHREAD_CREATE_DETACHED: Int32 = 2 if CompilationTarget.is_macos() else 1


struct pthread_attr_t:
    """An opaque `pthread_attr_t` from `<pthread.h>`.

    glibc's is 56 bytes and Darwin's is 64, so this holds the larger: every
    call takes it by pointer, which means libc only ever writes into it. The
    members are unavailable on purpose — a binding cannot tell you the
    detachstate without knowing which layout it is looking at.
    """

    # Words rather than bytes: C asks for eight-byte alignment, and `memset`
    # aside nothing here promises an unaligned one is acceptable.
    var _opaque: Array[UInt64, 8]

    def __init__(out self):
        """Zeroes the object. `pthread_attr_init` is what makes it usable."""
        self._opaque = Array[UInt64, 8](fill=0)


struct pthread_condattr_t:
    """An opaque `pthread_condattr_t` from `<pthread.h>`.

    glibc's is 4 bytes and Darwin's is 16, so this holds the larger; see
    `pthread_attr_t` for why the members are not exposed.
    """

    var _opaque: Array[UInt64, 2]

    def __init__(out self):
        """Zeroes the object. `pthread_condattr_init` is what makes it usable.
        """
        self._opaque = Array[UInt64, 2](fill=0)


def pthread_atfork(
    prepare: def() thin -> None,
    parent: def() thin -> None,
    child: def() thin -> None,
) -> Int32:
    """C library <pthread.h> function `pthread_atfork`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_atfork.3.html

    Args:
        prepare: The function to be called in the context of the forking
            thread, before the fork happens.
        parent: The function to be called in the parent process, after the
            fork.
        child: The function to be called in the child process, after the
            fork.

    Notes:
        Each is a `def` that captures nothing -- a thin function value,
        which is a code address, and the shape C asks for. What is handed
        over the fork is only the address: a handler that captures
        nothing can reach nothing but its own code, so everything it is
        to work on has to be reachable without an argument.

        What still stands in the way is the name rather than the call.
        glibc exports this one only as pthread_atfork@GLIBC_2.2.5, with
        no default version, so a lookup of the bare name finds nothing:
        `mojo run` stops at "JIT session error: Symbols not found: [
        pthread_atfork ]". A built binary never looks the name up — the
        linker resolves it once — and the same call there answers 0.
        Measured both ways from one source file: `mojo build` links and
        runs, `mojo run` does not.

    Returns:
        0 on success, or -1 on error.
    """
    return external_call[
        "pthread_atfork",
        Int32,
        def() thin -> None,
        def() thin -> None,
        def() thin -> None,
    ](prepare, parent, child)


def pthread_attr_destroy(attr: c_ptr[pthread_attr_t]) -> Int32:
    """C library <pthread.h> function `pthread_attr_destroy`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_attr_destroy.3.html

    Args:
        attr: The attribute object to be destroyed.

    Returns:
        On success, these functions return 0; on error, they return a
       nonzero error number.
    """
    return external_call["pthread_attr_destroy", Int32, c_ptr[pthread_attr_t]](
        attr
    )


def pthread_attr_init(attr: c_ptr[pthread_attr_t]) -> Int32:
    """C library <pthread.h> function `pthread_attr_init`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_attr_init.3.html

    Args:
        attr: The attribute object to be initialized.

    Returns:
        On success, these functions return 0; on error, they return a
       nonzero error number.
    """
    return external_call["pthread_attr_init", Int32, c_ptr[pthread_attr_t]](
        attr
    )


def pthread_attr_getdetachstate(
    attr: c_ptr[pthread_attr_t], detachstate: c_ptr[Int32]
) -> Int32:
    """C library <pthread.h> function `pthread_attr_getdetachstate`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_attr_getdetachstate.3.html

    Args:
        attr: The attribute object to be queried.
        detachstate: The value of the detachstate attribute.

    Returns:
        On success, these functions return 0; on error, they return a
       nonzero error number.
    """
    return external_call[
        "pthread_attr_getdetachstate",
        Int32,
        c_ptr[pthread_attr_t],
        c_ptr[Int32],
    ](attr, detachstate)


def pthread_attr_setdetachstate(
    attr: c_ptr[pthread_attr_t], detachstate: Int32
) -> Int32:
    """C library <pthread.h> function `pthread_attr_setdetachstate`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_attr_setdetachstate.3.html

    Args:
        attr: The attribute object to be set.
        detachstate: The value of the detachstate attribute.

    Returns:
        On success, these functions return 0; on error, they return a
       nonzero error number.
    """
    return external_call[
        "pthread_attr_setdetachstate", Int32, c_ptr[pthread_attr_t], Int32
    ](attr, detachstate)


def pthread_attr_getguardsize(
    attr: c_ptr[pthread_attr_t], guardsize: c_ptr[UInt64]
) -> Int32:
    """C library <pthread.h> function `pthread_attr_getguardsize`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_attr_getguardsize.3.html

    Args:
        attr: The attribute object to be queried.
        guardsize: The value of the guardsize attribute.

    Returns:
        On success, these functions return 0; on error, they return a
       nonzero error number.
    """
    return external_call[
        "pthread_attr_getguardsize", Int32, c_ptr[pthread_attr_t], c_ptr[UInt64]
    ](attr, guardsize)


def pthread_attr_setguardsize(
    attr: c_ptr[pthread_attr_t], guardsize: UInt64
) -> Int32:
    """C library <pthread.h> function `pthread_attr_setguardsize`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_attr_setguardsize.3.html

    Args:
        attr: The attribute object to be set.
        guardsize: The value of the guardsize attribute.

    Returns:
        On success, these functions return 0; on error, they return a
       nonzero error number.
    """
    return external_call[
        "pthread_attr_setguardsize", Int32, c_ptr[pthread_attr_t], UInt64
    ](attr, guardsize)


def pthread_attr_getstack(
    attr: c_ptr[pthread_attr_t],
    stackaddr: c_ptr[c_ptr[UInt8]],
    stacksize: c_ptr[Int],
) -> Int32:
    """C library <pthread.h> function `pthread_attr_getstack`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_attr_getstack.3.html

    Args:
        attr: The attribute object to be queried.
        stackaddr: The value of the stackaddr attribute.
        stacksize: The value of the stacksize attribute.

    Returns:
        On success, these functions return 0; on error, they return a
       nonzero error number.
    """
    return external_call[
        "pthread_attr_getstack",
        Int32,
        c_ptr[pthread_attr_t],
        c_ptr[c_ptr[UInt8]],
        c_ptr[Int],
    ](attr, stackaddr, stacksize)


def pthread_attr_setstack(
    attr: c_ptr[pthread_attr_t], stackaddr: c_ptr[UInt8], stacksize: Int
) -> Int32:
    """C library <pthread.h> function `pthread_attr_setstack`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_attr_setstack.3.html

    Args:
        attr: The attribute object to be set.
        stackaddr: The value of the stackaddr attribute.
        stacksize: The value of the stacksize attribute.

    Returns:
        On success, these functions return 0; on error, they return a
       nonzero error number.
    """
    return external_call[
        "pthread_attr_setstack", Int32, c_ptr[pthread_attr_t], c_ptr[UInt8], Int
    ](attr, stackaddr, stacksize)


def pthread_attr_setstacksize(
    attr: c_ptr[pthread_attr_t], stacksize: Int
) -> Int32:
    """C library <pthread.h> function `pthread_attr_setstacksize`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_attr_setstacksize.3.html

    Args:
        attr: The attribute object to be set.
        stacksize: The value of the stacksize attribute.

    Returns:
        On success, these functions return 0; on error, they return a
       nonzero error number.
    """
    return external_call[
        "pthread_attr_setstacksize", Int32, c_ptr[pthread_attr_t], Int
    ](attr, stacksize)


def pthread_attr_getstacksize(
    attr: c_ptr[pthread_attr_t], stacksize: c_ptr[Int]
) -> Int32:
    """C library <pthread.h> function `pthread_attr_getstacksize`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_attr_getstacksize.3.html

    Args:
        attr: The attribute object to be queried.
        stacksize: The value of the stacksize attribute.

    Returns:
        On success, these functions return 0; on error, they return a
       nonzero error number.
    """
    return external_call[
        "pthread_attr_getstacksize", Int32, c_ptr[pthread_attr_t], c_ptr[Int]
    ](attr, stacksize)


def pthread_attr_getstackaddr(
    attr: c_ptr[pthread_attr_t], stackaddr: c_ptr[c_ptr[c_void]]
) -> Int32:
    """C library <pthread.h> function `pthread_attr_getstackaddr`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_attr_getstackaddr.3.html

    Prototype:
        int pthread_attr_getstackaddr(const pthread_attr_t *restrict attr,
                                      void **restrict stackaddr)

    Description:
        Writes through `stackaddr` the address the stack of a thread
        made from `attr` is to start at, or null where the system is
        left to choose.

    Args:
        attr: The attribute object to be queried.
        stackaddr: Where the address is written.

    Returns:
        0 on success, or an error number.

    Notes:
        This is the older form of the stack address question;
        `pthread_attr_getstack` also asks the size beside it. POSIX
        marks this pair obsolete and the C library keeps the symbols.
    """
    return external_call[
        "pthread_attr_getstackaddr",
        Int32,
        c_ptr[pthread_attr_t],
        c_ptr[c_ptr[c_void]],
    ](attr, stackaddr)


def pthread_attr_setstackaddr(
    attr: c_ptr[pthread_attr_t], stackaddr: c_ptr[c_void]
) -> Int32:
    """C library <pthread.h> function `pthread_attr_setstackaddr`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_attr_setstackaddr.3.html

    Prototype:
        int pthread_attr_setstackaddr(pthread_attr_t *attr,
                                      void *stackaddr)

    Description:
        Chooses the address the stack of a thread made from `attr` is
        to start at; null leaves the choice to the system.

    Args:
        attr: The attribute object to be set.
        stackaddr: The address the stack is to start at.

    Returns:
        0 on success, or `EINVAL` where the address is not one the
        system can use.

    Notes:
        This is the older form of the stack address question;
        `pthread_attr_setstack` also writes the size beside it. POSIX
        marks this pair obsolete and the C library keeps the symbols.
        Darwin's libSystem asks that `stackaddr` be a multiple of the
        system page size, and answers `EINVAL` when it is not.
    """
    return external_call[
        "pthread_attr_setstackaddr",
        Int32,
        c_ptr[pthread_attr_t],
        c_ptr[c_void],
    ](attr, stackaddr)


def pthread_condattr_destroy(attr: c_ptr[pthread_condattr_t]) -> Int32:
    """C library <pthread.h> function `pthread_condattr_destroy`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_condattr_destroy.3.html

    Args:
        attr: The attribute object to be destroyed.

    Returns:
        On success, these functions return 0; on error, they return a
       nonzero error number.
    """
    return external_call[
        "pthread_condattr_destroy", Int32, c_ptr[pthread_condattr_t]
    ](attr)


# ....
# 后续补充


# Mutex kinds. POSIX fixes no numbering for these, and the two libcs
# number them the other way round from each other: glibc has RECURSIVE
# at 1 and ERRORCHECK at 2, Darwin has ERRORCHECK at 1 and RECURSIVE
# at 2. So two of the four are one another's values, which is the
# sort of mix-up that costs nothing to make and a long time to find —
# `pthread_mutex_init` answers 0 either way, and what comes back is a
# lock of the other kind.
comptime PTHREAD_MUTEX_NORMAL: Int32 = 0
comptime PTHREAD_MUTEX_ERRORCHECK: Int32 = 1 if CompilationTarget.is_macos() else 2
comptime PTHREAD_MUTEX_RECURSIVE: Int32 = 2 if CompilationTarget.is_macos() else 1
comptime PTHREAD_MUTEX_DEFAULT = PTHREAD_MUTEX_NORMAL

# What a lock is to do when the thread holding it ends: stay held and
# stall every other asker (STALLED, 0), or let the next asker take it
# and be told the owner ended (ROBUST, 1). The numbers agree on both
# platforms, but Darwin's libSystem has neither the constants nor the
# robust mutexes they name.
comptime PTHREAD_MUTEX_STALLED: Int32 = 0
comptime PTHREAD_MUTEX_ROBUST: Int32 = 1

# Whether a lock may be shared between processes. SHARED is 1 on
# both; PRIVATE is 0 on glibc and 2 here.
comptime PTHREAD_PROCESS_SHARED: Int32 = 1
comptime PTHREAD_PROCESS_PRIVATE: Int32 = 2 if CompilationTarget.is_macos() else 0

# What a lock is to do about priority. These three happen to agree.
comptime PTHREAD_PRIO_NONE: Int32 = 0
comptime PTHREAD_PRIO_INHERIT: Int32 = 1
comptime PTHREAD_PRIO_PROTECT: Int32 = 2

# Whether a thread made from an attribute object is to take its
# scheduling from the caller or carry its own settings. INHERIT is 0
# on glibc and 1 here; EXPLICIT is 1 and 2.
comptime PTHREAD_INHERIT_SCHED: Int32 = 1 if CompilationTarget.is_macos() else 0
comptime PTHREAD_EXPLICIT_SCHED: Int32 = 2 if CompilationTarget.is_macos() else 1

# How far a thread's contention reaches. SYSTEM is 0 on glibc and 1
# here; PROCESS is 1 and 2. Darwin notes in its own header that it
# supports SYSTEM only, which is the one thing to know about asking
# for PROCESS there.
comptime PTHREAD_SCOPE_SYSTEM: Int32 = 1 if CompilationTarget.is_macos() else 0
comptime PTHREAD_SCOPE_PROCESS: Int32 = 2 if CompilationTarget.is_macos() else 1

# What a read-write lock made from an attribute object prefers where
# readers and a writer are both waiting: readers (0), writers (1), or
# writers with readers not taking it again while one waits (2).
# DEFAULT is readers, which is where the attributes start. glibc
# accepts WRITER and reads it back but ignores it; the nonrecursive
# kind is the one that keeps a writer from starving. Darwin's
# libSystem has none of the names and no call that asks.
comptime PTHREAD_RWLOCK_PREFER_READER_NP: Int32 = 0
comptime PTHREAD_RWLOCK_PREFER_WRITER_NP: Int32 = 1
comptime PTHREAD_RWLOCK_PREFER_WRITER_NONRECURSIVE_NP: Int32 = 2
comptime PTHREAD_RWLOCK_DEFAULT_NP = PTHREAD_RWLOCK_PREFER_READER_NP

# What `pthread_attr_getsigmask_np` answers when the attribute
# object holds no signal mask of its own.
comptime PTHREAD_ATTR_NO_SIGMASK_NP: Int32 = -1


struct pthread_mutex_t:
    """An opaque `pthread_mutex_t` from `<pthread.h>`.

    glibc's is 40 bytes and Darwin's is 64, so this holds the larger.
    Every call takes it by pointer, so libc only ever writes into it,
    and the members are not exposed: a binding cannot say what one of
    them is without knowing which layout it is looking at.

    Zeroing one is not initialising it. `pthread_mutex_init` is what
    does that. A zeroed one happens to behave as a normal lock on both
    of these libcs, which is a coincidence and not a promise.
    """

    var _opaque: Array[UInt64, 8]

    def __init__(out self):
        """Zeroes the object. `pthread_mutex_init` is what makes it usable."""
        self._opaque = Array[UInt64, 8](fill=0)


struct pthread_mutexattr_t:
    """An opaque `pthread_mutexattr_t` from `<pthread.h>`.

    glibc's is 4 bytes and Darwin's is 16, so this holds the larger;
    see `pthread_mutex_t` for why the members are not exposed.
    """

    var _opaque: Array[UInt64, 2]

    def __init__(out self):
        """Zeroes the object. `pthread_mutexattr_init` is what makes it usable.
        """
        self._opaque = Array[UInt64, 2](fill=0)


def pthread_mutex_init(
    mutex: c_ptr[pthread_mutex_t], attr: c_ptr[pthread_mutexattr_t]
) -> Int32:
    """C library <pthread.h> function `pthread_mutex_init`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_mutex_init.3p.html

    Prototype:
        int pthread_mutex_init(pthread_mutex_t *restrict mutex,
                               const pthread_mutexattr_t *restrict attr)

    Description:
        Makes `mutex` into a lock of the kind `attr` asks for.

    Args:
        mutex: The storage, which `pthread_mutex_destroy` gives back.
        attr: The kind, built up with the `pthread_mutexattr_*` calls
            below. `null_ptr[pthread_mutexattr_t]()` means the
            default kind, which is what most callers want.

    Returns:
        0 on success, or the error number on failure.

    Notes:
        The answer is the error number and not -1. This package's
        other bindings answer -1 and leave it in `errno`; these do
        neither, and the difference is POSIX's rather than this
        package's.
    """
    return external_call[
        "pthread_mutex_init",
        Int32,
        c_ptr[pthread_mutex_t],
        c_ptr[pthread_mutexattr_t],
    ](mutex, attr)


def pthread_mutex_destroy(mutex: c_ptr[pthread_mutex_t]) -> Int32:
    """C library <pthread.h> function `pthread_mutex_destroy`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_mutex_destroy.3p.html

    Prototype:
        int pthread_mutex_destroy(pthread_mutex_t *mutex)

    Description:
        Gives back whatever `pthread_mutex_init` took for `mutex`.

    Args:
        mutex: The lock, which nobody is to be holding.

    Returns:
        0 on success, or the error number on failure.

    Notes:
        Destroying a lock somebody holds, or one that was never
        initialised, is undefined.
    """
    return external_call[
        "pthread_mutex_destroy", Int32, c_ptr[pthread_mutex_t]
    ](mutex)


def pthread_mutex_lock(mutex: c_ptr[pthread_mutex_t]) -> Int32:
    """C library <pthread.h> function `pthread_mutex_lock`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_mutex_lock.3p.html

    Prototype:
        int pthread_mutex_lock(pthread_mutex_t *mutex)

    Description:
        Takes `mutex`, waiting until it comes free.

    Args:
        mutex: The lock.

    Returns:
        0 on success, or the error number on failure. `EDEADLK`
        comes back for locking one this caller already holds where
        the lock is not recursive.

    Notes:
        This waits. A test calling it on a lock somebody else holds
        is a test that stops.
    """
    return external_call["pthread_mutex_lock", Int32, c_ptr[pthread_mutex_t]](
        mutex
    )


def pthread_mutex_trylock(mutex: c_ptr[pthread_mutex_t]) -> Int32:
    """C library <pthread.h> function `pthread_mutex_trylock`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_mutex_trylock.3p.html

    Prototype:
        int pthread_mutex_trylock(pthread_mutex_t *mutex)

    Description:
        Takes `mutex` if it is free, and says so without waiting if
        it is not.

    Args:
        mutex: The lock.

    Returns:
        0 on success, `EBUSY` where somebody else holds it, or
        another error number.

    Notes:
        This is the one to reach for in a test: it cannot hang.
    """
    return external_call[
        "pthread_mutex_trylock", Int32, c_ptr[pthread_mutex_t]
    ](mutex)


def pthread_mutex_unlock(mutex: c_ptr[pthread_mutex_t]) -> Int32:
    """C library <pthread.h> function `pthread_mutex_unlock`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_mutex_unlock.3p.html

    Prototype:
        int pthread_mutex_unlock(pthread_mutex_t *mutex)

    Description:
        Gives `mutex` up.

    Args:
        mutex: The lock, which this caller holds.

    Returns:
        0 on success, or the error number on failure.

    Notes:
        Unlocking a lock this caller does not hold is undefined on
        most platforms and silently permitted on some.
    """
    return external_call["pthread_mutex_unlock", Int32, c_ptr[pthread_mutex_t]](
        mutex
    )


def pthread_mutex_timedlock(
    mutex: c_ptr[pthread_mutex_t], abs_timeout: c_ptr[timespec]
) -> Int32:
    """C library <pthread.h> function `pthread_mutex_timedlock`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_mutex_timedlock.3p.html

    Prototype:
        int pthread_mutex_timedlock(
            pthread_mutex_t *restrict mutex,
            const struct timespec *restrict abs_timeout)

    Description:
        Takes `mutex`, waiting no later than `abs_timeout` where it is
        held.

    Args:
        mutex: The lock.
        abs_timeout: The moment to give up at, as `timespec`, on the
            `CLOCK_REALTIME` clock.

    Returns:
        0 on success, `ETIMEDOUT` where the moment came first, or
        another error number.

    Notes:
        A lock that can be taken at once is taken whatever the moment
        says -- a deadline already gone only matters where somebody
        else holds it. A `timespec` whose nanoseconds are out of range
        is refused with `EINVAL` once there is a wait to make. Darwin's
        libSystem declares neither timed mutex call and has no symbol
        for either.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "pthread_mutex_timedlock",
            Int32,
            c_ptr[pthread_mutex_t],
            c_ptr[timespec],
        ](mutex, abs_timeout)
    else:
        return Int32(-1)


def pthread_mutex_clocklock(
    mutex: c_ptr[pthread_mutex_t], clockid: c_int, abs_timeout: c_ptr[timespec]
) -> Int32:
    """C library <pthread.h> function `pthread_mutex_clocklock`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_mutex_clocklock.3.html

    Prototype:
        int pthread_mutex_clocklock(
            pthread_mutex_t *restrict mutex,
            clockid_t clockid,
            const struct timespec *restrict abs_timeout)

    Description:
        Takes `mutex`, waiting no later than `abs_timeout` as counted
        by `clockid` where it is held.

    Args:
        mutex: The lock.
        clockid: The clock the moment is read from, such as
            `CLOCK_MONOTONIC` or `CLOCK_REALTIME`.
        abs_timeout: The moment to give up at, as `timespec`.

    Returns:
        0 on success, `ETIMEDOUT` where the moment came first, or
        `EINVAL` where the clock is not one the system keeps.

    Notes:
        The same waiting as `pthread_mutex_timedlock` with the clock
        named rather than assumed. Darwin's libSystem declares neither
        timed mutex call and has no symbol for either.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "pthread_mutex_clocklock",
            Int32,
            c_ptr[pthread_mutex_t],
            c_int,
            c_ptr[timespec],
        ](mutex, clockid, abs_timeout)
    else:
        return Int32(-1)


def pthread_mutex_consistent(mutex: c_ptr[pthread_mutex_t]) -> Int32:
    """C library <pthread.h> function `pthread_mutex_consistent`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_mutex_consistent.3p.html

    Prototype:
        int pthread_mutex_consistent(pthread_mutex_t *mutex)

    Description:
        Says the state `mutex` came back in after its owner ended while
        holding it is whole again, so that unlocking it leaves a lock
        that works.

    Args:
        mutex: The lock, which this caller holds after `EOWNERDEAD`.

    Returns:
        0 on success, `EINVAL` where the lock is not a robust one or
        the caller is not the one it came back to, or another error
        number.

    Notes:
        A robust lock taken after its owner ended comes back with
        `EOWNERDEAD` and with whatever the dead owner had done half
        way. Calling this says that is fine and the caller has put
        the protected state to rights. Where the caller unlocks
        without saying so, the lock answers `ENOTRECOVERABLE` to
        every asker after that. Darwin's libSystem declares no robust
        mutex calls and has no symbol for this one.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "pthread_mutex_consistent", Int32, c_ptr[pthread_mutex_t]
        ](mutex)
    else:
        return Int32(-1)


def pthread_mutex_consistent_np(mutex: c_ptr[pthread_mutex_t]) -> Int32:
    """C library <pthread.h> function `pthread_mutex_consistent_np`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_mutex_consistent.3p.html

    Prototype:
        int pthread_mutex_consistent_np(pthread_mutex_t *mutex)

    Description:
        GNU's earlier spelling of `pthread_mutex_consistent`, for
        saying a robust lock's state is whole again.

    Args:
        mutex: The lock, which this caller holds after `EOWNERDEAD`.

    Returns:
        0 on success, or the error number on failure, the same as
        `pthread_mutex_consistent`.

    Notes:
        The GNU C library keeps this name only as a compatibility
        alias at the 2.4 version of the library, not as a default
        version, so a just-in-time lookup of the bare name finds
        nothing. Calling `pthread_mutex_consistent` reaches the same
        function, and that is what this binding does. Darwin has no
        robust mutex calls.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "pthread_mutex_consistent", Int32, c_ptr[pthread_mutex_t]
        ](mutex)
    else:
        return Int32(-1)


def pthread_mutexattr_init(attr: c_ptr[pthread_mutexattr_t]) -> Int32:
    """C library <pthread.h> function `pthread_mutexattr_init`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_mutexattr_init.3p.html

    Prototype:
        int pthread_mutexattr_init(pthread_mutexattr_t *attr)

    Description:
        Makes `attr` into the default lock attributes.

    Args:
        attr: The storage, which `pthread_mutexattr_destroy` gives
            back.

    Returns:
        0 on success, or the error number on failure.

    Notes:
        `attr` says nothing until this has run. The zeroed object
        `__init__` makes is not the same as this.
    """
    return external_call[
        "pthread_mutexattr_init", Int32, c_ptr[pthread_mutexattr_t]
    ](attr)


def pthread_mutexattr_destroy(attr: c_ptr[pthread_mutexattr_t]) -> Int32:
    """C library <pthread.h> function `pthread_mutexattr_destroy`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_mutexattr_destroy.3p.html

    Prototype:
        int pthread_mutexattr_destroy(pthread_mutexattr_t *attr)

    Description:
        Gives back whatever `pthread_mutexattr_init` took.

    Args:
        attr: The attributes.

    Returns:
        0 on success, or the error number on failure.

    Notes:
        Destroying the attributes once the lock is made — the usual
        order — leaves the lock alone.
    """
    return external_call[
        "pthread_mutexattr_destroy", Int32, c_ptr[pthread_mutexattr_t]
    ](attr)


def pthread_mutexattr_settype(
    attr: c_ptr[pthread_mutexattr_t], kind: Int32
) -> Int32:
    """C library <pthread.h> function `pthread_mutexattr_settype`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_mutexattr_settype.3p.html

    Prototype:
        int pthread_mutexattr_settype(pthread_mutexattr_t *attr, int type)

    Description:
        Says what kind of lock this is to be: whether taking one twice
        is to be caught, allowed, or lose.

    Args:
        attr: The attributes, from `pthread_mutexattr_init`.
        kind: `PTHREAD_MUTEX_NORMAL`, `PTHREAD_MUTEX_ERRORCHECK`,
            `PTHREAD_MUTEX_RECURSIVE` or `PTHREAD_MUTEX_DEFAULT`.

    Returns:
        0 on success, or `EINVAL` where `kind` is none of them.

    Notes:
        **The kinds are not numbered the same on both platforms.**
        ERRORCHECK and RECURSIVE are 1 and 2 here and 2 and 1 on
        glibc, so the constants above, not bare integers, are what
        to pass. A lock of the wrong kind works until it does not,
        and `pthread_mutex_init` says nothing either time.
    """
    return external_call[
        "pthread_mutexattr_settype",
        Int32,
        c_ptr[pthread_mutexattr_t],
        Int32,
    ](attr, kind)


def pthread_mutexattr_gettype(
    attr: c_ptr[pthread_mutexattr_t], kind: c_ptr[Int32]
) -> Int32:
    """C library <pthread.h> function `pthread_mutexattr_gettype`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_mutexattr_gettype.3p.html

    Prototype:
        int pthread_mutexattr_gettype(
            const pthread_mutexattr_t *restrict attr, int *restrict type)

    Description:
        Says what kind of lock this is.

    Args:
        attr: The attributes.
        kind: Where the answer is to be written. Compare what comes
            back against `PTHREAD_MUTEX_NORMAL`,
            `PTHREAD_MUTEX_RECURSIVE` and `PTHREAD_MUTEX_ERRORCHECK`
            rather than against a number, the same as when setting it.

    Returns:
        0 on success, or the error number on failure.
    """
    return external_call[
        "pthread_mutexattr_gettype",
        Int32,
        c_ptr[pthread_mutexattr_t],
        c_ptr[Int32],
    ](attr, kind)


def pthread_mutexattr_setrobust(
    attr: c_ptr[pthread_mutexattr_t], robust: Int32
) -> Int32:
    """C library <pthread.h> function `pthread_mutexattr_setrobust`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_mutexattr_setrobust.3p.html

    Prototype:
        int pthread_mutexattr_setrobust(pthread_mutexattr_t *attr, int robust)

    Description:
        Says what a lock made from `attr` is to do where the thread
        holding it ends: stall, or be handed on with `EOWNERDEAD`.

    Args:
        attr: The attributes, from `pthread_mutexattr_init`.
        robust: `PTHREAD_MUTEX_STALLED` or `PTHREAD_MUTEX_ROBUST`.

    Returns:
        0 on success, or `EINVAL` where `robust` is neither.

    Notes:
        Darwin's libSystem has no symbol for this call and no robust
        mutexes to ask about.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "pthread_mutexattr_setrobust",
            Int32,
            c_ptr[pthread_mutexattr_t],
            Int32,
        ](attr, robust)
    else:
        return Int32(-1)


def pthread_mutexattr_getrobust(
    attr: c_ptr[pthread_mutexattr_t], robust: c_ptr[Int32]
) -> Int32:
    """C library <pthread.h> function `pthread_mutexattr_getrobust`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_mutexattr_getrobust.3p.html

    Prototype:
        int pthread_mutexattr_getrobust(
            const pthread_mutexattr_t *restrict attr, int *restrict robust)

    Description:
        Reads back what `attr` says about a lock whose owner ends.

    Args:
        attr: The attributes.
        robust: Where the answer is to be written, compared against
            `PTHREAD_MUTEX_STALLED` and `PTHREAD_MUTEX_ROBUST`.

    Returns:
        0 on success, or the error number on failure.

    Notes:
        The answer is written straight through the pointer, which is
        not checked for null. Darwin's libSystem has no symbol for
        this call and no robust mutexes to ask about.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "pthread_mutexattr_getrobust",
            Int32,
            c_ptr[pthread_mutexattr_t],
            c_ptr[Int32],
        ](attr, robust)
    else:
        return Int32(-1)


def pthread_mutexattr_setrobust_np(
    attr: c_ptr[pthread_mutexattr_t], robust: Int32
) -> Int32:
    """C library <pthread.h> function `pthread_mutexattr_setrobust_np`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_mutexattr_getrobust.3p.html

    Prototype:
        int pthread_mutexattr_setrobust_np(pthread_mutexattr_t *attr, int robust)

    Description:
        GNU's earlier spelling of `pthread_mutexattr_setrobust`, for
        choosing what a lock does when its owner ends.

    Args:
        attr: The attributes, from `pthread_mutexattr_init`.
        robust: `PTHREAD_MUTEX_STALLED` or `PTHREAD_MUTEX_ROBUST`.

    Returns:
        0 on success, or `EINVAL` where `robust` is neither, the same
        as `pthread_mutexattr_setrobust`.

    Notes:
        The GNU C library keeps this name only as a compatibility
        alias at the 2.4 version of the library, not as a default
        version, so a just-in-time lookup of the bare name finds
        nothing. Calling `pthread_mutexattr_setrobust` reaches the
        same function, and that is what this binding does. Darwin
        has no robust mutex calls.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "pthread_mutexattr_setrobust",
            Int32,
            c_ptr[pthread_mutexattr_t],
            Int32,
        ](attr, robust)
    else:
        return Int32(-1)


def pthread_mutexattr_getrobust_np(
    attr: c_ptr[pthread_mutexattr_t], robust: c_ptr[Int32]
) -> Int32:
    """C library <pthread.h> function `pthread_mutexattr_getrobust_np`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_mutexattr_getrobust.3p.html

    Prototype:
        int pthread_mutexattr_getrobust_np(
            const pthread_mutexattr_t *restrict attr, int *restrict robust)

    Description:
        GNU's earlier spelling of `pthread_mutexattr_getrobust`, for
        reading what a lock's attributes say about an owner that ends.

    Args:
        attr: The attributes.
        robust: Where the answer is to be written, compared against
            `PTHREAD_MUTEX_STALLED` and `PTHREAD_MUTEX_ROBUST`.

    Returns:
        0 on success, or the error number on failure, the same as
        `pthread_mutexattr_getrobust`.

    Notes:
        The GNU C library keeps this name only as a compatibility
        alias at the 2.4 version of the library, not as a default
        version, so a just-in-time lookup of the bare name finds
        nothing. Calling `pthread_mutexattr_getrobust` reaches the
        same function, and that is what this binding does. Darwin
        has no robust mutex calls.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "pthread_mutexattr_getrobust",
            Int32,
            c_ptr[pthread_mutexattr_t],
            c_ptr[Int32],
        ](attr, robust)
    else:
        return Int32(-1)


def pthread_mutexattr_setpshared(
    attr: c_ptr[pthread_mutexattr_t], pshared: Int32
) -> Int32:
    """C library <pthread.h> function `pthread_mutexattr_setpshared`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_mutexattr_setpshared.3p.html

    Prototype:
        int pthread_mutexattr_setpshared(pthread_mutexattr_t *attr,
                                         int pshared)

    Description:
        Says whether a lock made from `attr` may be shared between
        processes.

    Args:
        attr: The attributes, from `pthread_mutexattr_init`.
        pshared: `PTHREAD_PROCESS_SHARED` or
            `PTHREAD_PROCESS_PRIVATE`.

    Returns:
        0 on success, or `EINVAL` where it is neither.

    Notes:
        PRIVATE is 0 on glibc and 2 here, while SHARED is 1 on both.
        Pass the constants above.
    """
    return external_call[
        "pthread_mutexattr_setpshared",
        Int32,
        c_ptr[pthread_mutexattr_t],
        Int32,
    ](attr, pshared)


def pthread_mutexattr_getpshared(
    attr: c_ptr[pthread_mutexattr_t], pshared: c_ptr[Int32]
) -> Int32:
    """C library <pthread.h> function `pthread_mutexattr_getpshared`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_mutexattr_getpshared.3p.html

    Prototype:
        int pthread_mutexattr_getpshared(
            const pthread_mutexattr_t *restrict attr, int *restrict pshared)

    Description:
        Says whether a lock made from `attr` may be shared between
    processes.

    Args:
        attr: The attributes.
        pshared: Where the answer is to be written, as
            `PTHREAD_PROCESS_SHARED` or `PTHREAD_PROCESS_PRIVATE`.

    Returns:
        0 on success, or the error number on failure.
    """
    return external_call[
        "pthread_mutexattr_getpshared",
        Int32,
        c_ptr[pthread_mutexattr_t],
        c_ptr[Int32],
    ](attr, pshared)


def pthread_mutexattr_setprotocol(
    attr: c_ptr[pthread_mutexattr_t], protocol: Int32
) -> Int32:
    """C library <pthread.h> function `pthread_mutexattr_setprotocol`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_mutexattr_setprotocol.3p.html

    Prototype:
        int pthread_mutexattr_setprotocol(pthread_mutexattr_t *attr,
                                          int protocol)

    Description:
        Says what a lock made from `attr` is to do about the priority
        of whoever holds it.

    Args:
        attr: The attributes, from `pthread_mutexattr_init`.
        protocol: `PTHREAD_PRIO_NONE`, `PTHREAD_PRIO_INHERIT` or
            `PTHREAD_PRIO_PROTECT`.

    Returns:
        0 on success, or `EINVAL` where it is none of them.

    Notes:
        All three are optional in POSIX, and a libc asked for one it
        does not carry answers `ENOTSUP`. These three are numbered
        the same on both platforms, which is the exception here
        rather than the rule.
    """
    return external_call[
        "pthread_mutexattr_setprotocol",
        Int32,
        c_ptr[pthread_mutexattr_t],
        Int32,
    ](attr, protocol)


def pthread_mutexattr_getprotocol(
    attr: c_ptr[pthread_mutexattr_t], protocol: c_ptr[Int32]
) -> Int32:
    """C library <pthread.h> function `pthread_mutexattr_getprotocol`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_mutexattr_getprotocol.3p.html

    Prototype:
        int pthread_mutexattr_getprotocol(
            const pthread_mutexattr_t *restrict attr, int *restrict protocol)

    Description:
        Says what a lock made from `attr` is to do about the priority
        of whoever holds it.

    Args:
        attr: The attributes.
        protocol: Where the answer is to be written, as
            `PTHREAD_PRIO_NONE`, `PTHREAD_PRIO_INHERIT` or
            `PTHREAD_PRIO_PROTECT`.

    Returns:
        0 on success, or the error number on failure.
    """
    return external_call[
        "pthread_mutexattr_getprotocol",
        Int32,
        c_ptr[pthread_mutexattr_t],
        c_ptr[Int32],
    ](attr, protocol)


def pthread_mutexattr_setprioceiling(
    attr: c_ptr[pthread_mutexattr_t], prioceiling: Int32
) -> Int32:
    """C library <pthread.h> function `pthread_mutexattr_setprioceiling`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_mutexattr_setprioceiling.3p.html

    Prototype:
        int pthread_mutexattr_setprioceiling(pthread_mutexattr_t *attr,
                                             int prioceiling)

    Description:
        Says the priority a thread is to run at while it holds a
        lock made from `attr`.

    Args:
        attr: The attributes, from `pthread_mutexattr_init`.
        prioceiling: The priority, which is what
            `pthread_mutex_getprioceiling` reads back.

    Returns:
        0 on success, or `EINVAL` where no such priority is to be
        had.

    Notes:
        Only means anything with `PTHREAD_PRIO_PROTECT`. Where what
        is asked for is above anything this machine can give,
        `EINVAL` comes back; the highest there is is what
        `sched_get_priority_max` says.
    """
    return external_call[
        "pthread_mutexattr_setprioceiling",
        Int32,
        c_ptr[pthread_mutexattr_t],
        Int32,
    ](attr, prioceiling)


def pthread_mutexattr_getprioceiling(
    attr: c_ptr[pthread_mutexattr_t], prioceiling: c_ptr[Int32]
) -> Int32:
    """C library <pthread.h> function `pthread_mutexattr_getprioceiling`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_mutexattr_getprioceiling.3p.html

    Prototype:
        int pthread_mutexattr_getprioceiling(
            const pthread_mutexattr_t *restrict attr, int *restrict prioceiling)

    Description:
        Says the priority a thread is to run at while it holds a
        lock made from `attr`.

    Args:
        attr: The attributes.
        prioceiling: Where the answer is to be written.

    Returns:
        0 on success, or the error number on failure.
    """
    return external_call[
        "pthread_mutexattr_getprioceiling",
        Int32,
        c_ptr[pthread_mutexattr_t],
        c_ptr[Int32],
    ](attr, prioceiling)


def pthread_mutex_getprioceiling(
    mutex: c_ptr[pthread_mutex_t], prioceiling: c_ptr[Int32]
) -> Int32:
    """C library <pthread.h> function `pthread_mutex_getprioceiling`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_mutex_getprioceiling.3p.html

    Prototype:
        int pthread_mutex_getprioceiling(
            const pthread_mutex_t *restrict mutex, int *restrict prioceiling)

    Description:
        Says the priority a thread runs at while it holds `mutex`.

    Args:
        mutex: The lock.
        prioceiling: Where the answer is to be written.

    Returns:
        0 on success, or the error number on failure.

    Notes:
        Optional in POSIX, so a libc that does not carry it answers
        `ENOTSUP`.
    """
    return external_call[
        "pthread_mutex_getprioceiling",
        Int32,
        c_ptr[pthread_mutex_t],
        c_ptr[Int32],
    ](mutex, prioceiling)


def pthread_mutex_setprioceiling(
    mutex: c_ptr[pthread_mutex_t], prioceiling: Int32, old: c_ptr[Int32]
) -> Int32:
    """C library <pthread.h> function `pthread_mutex_setprioceiling`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_mutex_setprioceiling.3p.html

    Prototype:
        int pthread_mutex_setprioceiling(pthread_mutex_t *restrict mutex,
                                         int prioceiling, int *restrict old_ceiling)

    Description:
        Sets the priority a thread is to run at while it holds
        `mutex`, and says what it was before.

    Args:
        mutex: The lock, which this caller holds.
        prioceiling: The priority.
        old: Where the one that was there before is to be written.
            `null_ptr[Int32]()` means do not bother saying.

    Returns:
        0 on success, or the error number on failure.

    Notes:
        Optional in POSIX. Setting it is a no-op where the priority
        asked for is above what this machine can give.
    """
    return external_call[
        "pthread_mutex_setprioceiling",
        Int32,
        c_ptr[pthread_mutex_t],
        Int32,
        c_ptr[Int32],
    ](mutex, prioceiling, old)


struct pthread_cond_t:
    """An opaque `pthread_cond_t` from `<pthread.h>`.

    48 bytes here and on glibc, which is the one size these two agree
    on among the synchronisation objects — the others differ by a
    factor of two or more. Every call takes it by pointer and the
    members are not exposed.

    As with `pthread_mutex_t`, zeroing one is not initialising it.
    """

    var _opaque: Array[UInt64, 6]

    def __init__(out self):
        """Zeroes the object. `pthread_cond_init` is what makes it usable."""
        self._opaque = Array[UInt64, 6](fill=0)


struct pthread_rwlock_t:
    """An opaque `pthread_rwlock_t` from `<pthread.h>`.

    glibc's is 56 bytes and Darwin's is 200, so this holds the larger.
    The gap is the widest in the header — Darwin carries the lock's
    owner and its whole wait queue inside the object, while glibc
    reaches for them through pointers.

    Every call takes it by pointer and the members are not exposed.
    Zeroing one is not initialising it.
    """

    var _opaque: Array[UInt64, 25]

    def __init__(out self):
        """Zeroes the object. `pthread_rwlock_init` is what makes it usable."""
        self._opaque = Array[UInt64, 25](fill=0)


struct pthread_rwlockattr_t:
    """An opaque `pthread_rwlockattr_t` from `<pthread.h>`.

    glibc's is 8 bytes and Darwin's is 24, so this holds the larger.
    """

    var _opaque: Array[UInt64, 3]

    def __init__(out self):
        """Zeroes the object. `pthread_rwlockattr_init` is what makes it
        usable.
        """
        self._opaque = Array[UInt64, 3](fill=0)


def pthread_cond_init(
    cond: c_ptr[pthread_cond_t], attr: c_ptr[pthread_condattr_t]
) -> Int32:
    """C library <pthread.h> function `pthread_cond_init`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_cond_init.3p.html

    Prototype:
        int pthread_cond_init(pthread_cond_t *restrict cond,
                              const pthread_condattr_t *restrict attr)

    Description:
        Makes `cond` into a thing a thread can wait on.

    Args:
        cond: The storage, which `pthread_cond_destroy` gives back.
        attr: What it is to be, built up with `pthread_condattr_*`.
            `null_ptr[pthread_condattr_t]()` means the default, which
            is what most callers want.

    Returns:
        0 on success, or the error number on failure — the error
        number, not -1, and `errno` is left alone.

    Notes:
        Only `pthread_condattr_init`, `_destroy`, `_setpshared` and
        `_getpshared` are here. `pthread_condattr_setclock` and
        `_getclock` are optional in POSIX, and Darwin declares
        neither — it has no choice of clock to offer — so they are
        left out rather than bound and found missing on one of the
        two runs.
    """
    return external_call[
        "pthread_cond_init",
        Int32,
        c_ptr[pthread_cond_t],
        c_ptr[pthread_condattr_t],
    ](cond, attr)


def pthread_cond_destroy(cond: c_ptr[pthread_cond_t]) -> Int32:
    """C library <pthread.h> function `pthread_cond_destroy`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_cond_destroy.3p.html

    Prototype:
        int pthread_cond_destroy(pthread_cond_t *cond)

    Description:
        Gives back whatever `pthread_cond_init` took for `cond`.

    Args:
        cond: The thing waited on, which nobody is to be waiting on.

    Returns:
        0 on success, or the error number on failure.

    Notes:
        Destroying one that still has waiters is undefined, and there
        is no way to ask whether it has any.
    """
    return external_call["pthread_cond_destroy", Int32, c_ptr[pthread_cond_t]](
        cond
    )


def pthread_cond_signal(cond: c_ptr[pthread_cond_t]) -> Int32:
    """C library <pthread.h> function `pthread_cond_signal`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_cond_signal.3p.html

    Prototype:
        int pthread_cond_signal(pthread_cond_t *cond)

    Description:
        Wakes one of the threads waiting on `cond`.

    Args:
        cond: The thing waited on.

    Returns:
        0 on success, or the error number on failure.

    Notes:
        It does not say which one, and with nobody waiting it does
        nothing and says 0. That it is a no-op rather than an error
        is the ordinary way to use it.
    """
    return external_call["pthread_cond_signal", Int32, c_ptr[pthread_cond_t]](
        cond
    )


def pthread_cond_broadcast(cond: c_ptr[pthread_cond_t]) -> Int32:
    """C library <pthread.h> function `pthread_cond_broadcast`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_cond_broadcast.3p.html

    Prototype:
        int pthread_cond_broadcast(pthread_cond_t *cond)

    Description:
        Wakes every thread waiting on `cond`.

    Args:
        cond: The thing waited on.

    Returns:
        0 on success, or the error number on failure.

    Notes:
        Like `pthread_cond_signal`, with nobody waiting it says 0
        having done nothing.
    """
    return external_call[
        "pthread_cond_broadcast", Int32, c_ptr[pthread_cond_t]
    ](cond)


def pthread_cond_wait(
    cond: c_ptr[pthread_cond_t], mutex: c_ptr[pthread_mutex_t]
) -> Int32:
    """C library <pthread.h> function `pthread_cond_wait`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_cond_wait.3p.html

    Prototype:
        int pthread_cond_wait(pthread_cond_t *restrict cond,
                              pthread_mutex_t *restrict mutex)

    Description:
        Waits on `cond`, letting go of `mutex` while it does and
        taking it again before it returns.

    Args:
        cond: The thing waited on.
        mutex: The lock, which this caller holds and which guards
            whatever it is waiting to be told about.

    Returns:
        0 on success, or the error number on failure.

    Notes:
        **This waits.** With nobody to wake it, it waits for good, so
        the test file does not call it. `pthread_cond_timedwait`
        below is the same call with a time on it, and is the one to
        reach for.

        It can answer having been woken for no reason at all — a
        spurious wake-up — which is why what it guards is always
        asked about again in a loop rather than taken on faith.
    """
    return external_call[
        "pthread_cond_wait",
        Int32,
        c_ptr[pthread_cond_t],
        c_ptr[pthread_mutex_t],
    ](cond, mutex)


def pthread_cond_timedwait(
    cond: c_ptr[pthread_cond_t],
    mutex: c_ptr[pthread_mutex_t],
    abstime: c_ptr[timespec],
) -> Int32:
    """C library <pthread.h> function `pthread_cond_timedwait`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_cond_timedwait.3p.html

    Prototype:
        int pthread_cond_timedwait(pthread_cond_t *restrict cond,
                                   pthread_mutex_t *restrict mutex,
                                   const struct timespec *restrict abstime)

    Description:
        Waits on `cond` no later than `abstime`, letting go of
        `mutex` while it does and taking it again before it returns.

    Args:
        cond: The thing waited on.
        mutex: The lock, which this caller holds.
        abstime: When to give up, as an absolute `CLOCK_REALTIME`
            time — not a duration, which is the usual way to get
            this wrong.

    Returns:
        0 on success, `ETIMEDOUT` where the time came and went, or
        another error number.

    Notes:
        The clock is not a choice here: it is whichever the
        condition variable was made with, and since Darwin does not
        offer `pthread_condattr_setclock`, `CLOCK_REALTIME` is the
        only one in practice on both.

        A time already past is safe to hand it. That comes straight
        back having timed out, which is what lets a test call it.
    """
    return external_call[
        "pthread_cond_timedwait",
        Int32,
        c_ptr[pthread_cond_t],
        c_ptr[pthread_mutex_t],
        c_ptr[timespec],
    ](cond, mutex, abstime)


def pthread_cond_clockwait(
    cond: c_ptr[pthread_cond_t],
    mutex: c_ptr[pthread_mutex_t],
    clockid: c_int,
    abstime: c_ptr[timespec],
) -> Int32:
    """C library <pthread.h> function `pthread_cond_clockwait`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_cond_clockwait.3.html

    Prototype:
        int pthread_cond_clockwait(
            pthread_cond_t *restrict cond,
            pthread_mutex_t *restrict mutex,
            clockid_t clockid,
            const struct timespec *restrict abstime)

    Description:
        Waits on `cond` no later than `abstime` as counted by
        `clockid`, letting go of `mutex` while it does and taking it
        again before it returns.

    Args:
        cond: The thing waited on.
        mutex: The lock, which this caller holds.
        clockid: The clock the moment is read from, such as
            `CLOCK_MONOTONIC` or `CLOCK_REALTIME`.
        abstime: When to give up, as an absolute time on `clockid`.

    Returns:
        0 on success, `ETIMEDOUT` where the time came and went, or
        `EINVAL` where the clock is not one the system keeps or the
        moment is out of range.

    Notes:
        The waiting of `pthread_cond_timedwait` with the clock named,
        overriding whichever clock the condition variable was made
        with. Darwin's libSystem has no symbol for this call.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "pthread_cond_clockwait",
            Int32,
            c_ptr[pthread_cond_t],
            c_ptr[pthread_mutex_t],
            c_int,
            c_ptr[timespec],
        ](cond, mutex, clockid, abstime)
    else:
        return Int32(-1)


def pthread_condattr_init(attr: c_ptr[pthread_condattr_t]) -> Int32:
    """C library <pthread.h> function `pthread_condattr_init`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_condattr_init.3p.html

    Prototype:
        int pthread_condattr_init(pthread_condattr_t *attr)

    Description:
        Makes `attr` into the default condition attributes.

    Args:
        attr: The storage, which `pthread_condattr_destroy` gives
            back.

    Returns:
        0 on success, or the error number on failure.
    """
    return external_call[
        "pthread_condattr_init", Int32, c_ptr[pthread_condattr_t]
    ](attr)


def pthread_condattr_getpshared(
    attr: c_ptr[pthread_condattr_t], pshared: c_ptr[Int32]
) -> Int32:
    """C library <pthread.h> function `pthread_condattr_getpshared`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_condattr_getpshared.3p.html

    Prototype:
        int pthread_condattr_getpshared(
            const pthread_condattr_t *restrict attr, int *restrict pshared)

    Description:
        Says whether a condition variable made from `attr` may be
        shared between processes.

    Args:
        attr: The attributes.
        pshared: Where the answer is to be written, as
            `PTHREAD_PROCESS_SHARED` or `PTHREAD_PROCESS_PRIVATE`.

    Returns:
        0 on success, or the error number on failure.
    """
    return external_call[
        "pthread_condattr_getpshared",
        Int32,
        c_ptr[pthread_condattr_t],
        c_ptr[Int32],
    ](attr, pshared)


def pthread_condattr_setpshared(
    attr: c_ptr[pthread_condattr_t], pshared: Int32
) -> Int32:
    """C library <pthread.h> function `pthread_condattr_setpshared`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_condattr_setpshared.3p.html

    Prototype:
        int pthread_condattr_setpshared(pthread_condattr_t *attr,
                                        int pshared)

    Description:
        Says whether a condition variable made from `attr` may be
        shared between processes.

    Args:
        attr: The attributes, from `pthread_condattr_init`.
        pshared: `PTHREAD_PROCESS_SHARED` or
            `PTHREAD_PROCESS_PRIVATE`.

    Returns:
        0 on success, or `EINVAL` where it is neither.

    Notes:
        PRIVATE is 0 on glibc and 2 here, so pass the constant
        rather than a number. See `pthread_mutexattr_setpshared`.
    """
    return external_call[
        "pthread_condattr_setpshared",
        Int32,
        c_ptr[pthread_condattr_t],
        Int32,
    ](attr, pshared)


def pthread_condattr_getclock(
    attr: c_ptr[pthread_condattr_t], clock_id: c_ptr[Int32]
) -> Int32:
    """C library <pthread.h> function `pthread_condattr_getclock`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_condattr_getclock.3p.html

    Prototype:
        int pthread_condattr_getclock(const pthread_condattr_t *restrict attr,
                                      clockid_t *restrict clock_id)

    Description:
        Says which clock a condition variable made from `attr` counts
        time by: the answer is written where `clock_id` points.

    Args:
        attr: The attributes.
        clock_id: Where the clock number is to be written, as
            `CLOCK_REALTIME` or `CLOCK_MONOTONIC`.

    Returns:
        0 on success, or the error number on failure.

    Notes:
        Darwin's libSystem declares neither this call nor
        `pthread_condattr_setclock`, and has no symbols for them.
        A call here writes nothing and answers -1.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "pthread_condattr_getclock",
            Int32,
            c_ptr[pthread_condattr_t],
            c_ptr[Int32],
        ](attr, clock_id)
    else:
        return Int32(-1)


def pthread_condattr_setclock(
    attr: c_ptr[pthread_condattr_t], clock_id: Int32
) -> Int32:
    """C library <pthread.h> function `pthread_condattr_setclock`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_condattr_setclock.3p.html

    Prototype:
        int pthread_condattr_setclock(pthread_condattr_t *attr,
                                      clockid_t clock_id)

    Description:
        Chooses which clock a condition variable made from `attr`
        counts time by.

    Args:
        attr: The attributes, from `pthread_condattr_init`.
        clock_id: `CLOCK_REALTIME` or `CLOCK_MONOTONIC`.

    Returns:
        0 on success, or `EINVAL` where the clock is not one the
        condition can count by.

    Notes:
        Darwin's libSystem declares neither this call nor
        `pthread_condattr_getclock`, and has no symbols for them.
        A call here changes nothing and answers -1.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "pthread_condattr_setclock",
            Int32,
            c_ptr[pthread_condattr_t],
            Int32,
        ](attr, clock_id)
    else:
        return Int32(-1)


def pthread_rwlock_init(
    rwlock: c_ptr[pthread_rwlock_t], attr: c_ptr[pthread_rwlockattr_t]
) -> Int32:
    """C library <pthread.h> function `pthread_rwlock_init`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_rwlock_init.3p.html

    Prototype:
        int pthread_rwlock_init(pthread_rwlock_t *restrict rwlock,
                                const pthread_rwlockattr_t *restrict attr)

    Description:
        Makes `rwlock` into a lock that any number of readers or one
        writer may hold.

    Args:
        rwlock: The storage, which `pthread_rwlock_destroy` gives back.
        attr: What kind, built up with `pthread_rwlockattr_*`, or
            `null_ptr[pthread_rwlockattr_t]()` for the default.

    Returns:
        0 on success, or the error number on failure.
    """
    return external_call[
        "pthread_rwlock_init",
        Int32,
        c_ptr[pthread_rwlock_t],
        c_ptr[pthread_rwlockattr_t],
    ](rwlock, attr)


def pthread_rwlock_destroy(rwlock: c_ptr[pthread_rwlock_t]) -> Int32:
    """C library <pthread.h> function `pthread_rwlock_destroy`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_rwlock_destroy.3p.html

    Prototype:
        int pthread_rwlock_destroy(pthread_rwlock_t *rwlock)

    Description:
        Gives back whatever `pthread_rwlock_init` took.

    Args:
        rwlock: The lock, which nobody is to be holding.

    Returns:
        0 on success, or the error number on failure.
    """
    return external_call[
        "pthread_rwlock_destroy", Int32, c_ptr[pthread_rwlock_t]
    ](rwlock)


def pthread_rwlock_rdlock(rwlock: c_ptr[pthread_rwlock_t]) -> Int32:
    """C library <pthread.h> function `pthread_rwlock_rdlock`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_rwlock_rdlock.3p.html

    Prototype:
        int pthread_rwlock_rdlock(pthread_rwlock_t *rwlock)

    Description:
        Takes `rwlock` to read, waiting while somebody writes.

    Args:
        rwlock: The lock.

    Returns:
        0 on success, or the error number on failure.

    Notes:
        This waits. It is called here with nobody else holding the
        lock, which is the only reason it is safe in a test.
    """
    return external_call[
        "pthread_rwlock_rdlock", Int32, c_ptr[pthread_rwlock_t]
    ](rwlock)


def pthread_rwlock_tryrdlock(rwlock: c_ptr[pthread_rwlock_t]) -> Int32:
    """C library <pthread.h> function `pthread_rwlock_tryrdlock`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_rwlock_tryrdlock.3p.html

    Prototype:
        int pthread_rwlock_tryrdlock(pthread_rwlock_t *rwlock)

    Description:
        Takes `rwlock` to read if it is free for reading, and says
        so without waiting if it is not.

    Args:
        rwlock: The lock.

    Returns:
        0 on success, or `EBUSY` where a writer holds it.

    Notes:
        This is the one to reach for in a test: it cannot hang.
    """
    return external_call[
        "pthread_rwlock_tryrdlock", Int32, c_ptr[pthread_rwlock_t]
    ](rwlock)


def pthread_rwlock_wrlock(rwlock: c_ptr[pthread_rwlock_t]) -> Int32:
    """C library <pthread.h> function `pthread_rwlock_wrlock`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_rwlock_wrlock.3p.html

    Prototype:
        int pthread_rwlock_wrlock(pthread_rwlock_t *rwlock)

    Description:
        Takes `rwlock` to write, waiting until nobody holds it at
        all.

    Args:
        rwlock: The lock.

    Returns:
        0 on success, or the error number on failure.

    Notes:
        This waits. Called with nobody else holding the lock, it
        comes straight back.
    """
    return external_call[
        "pthread_rwlock_wrlock", Int32, c_ptr[pthread_rwlock_t]
    ](rwlock)


def pthread_rwlock_trywrlock(rwlock: c_ptr[pthread_rwlock_t]) -> Int32:
    """C library <pthread.h> function `pthread_rwlock_trywrlock`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_rwlock_trywrlock.3p.html

    Prototype:
        int pthread_rwlock_trywrlock(pthread_rwlock_t *rwlock)

    Description:
        Takes `rwlock` to write if it is free altogether, and says
        so without waiting if it is not.

    Args:
        rwlock: The lock.

    Returns:
        0 on success, or `EBUSY` where anybody holds it.

    Notes:
        This is the one to reach for in a test: it cannot hang.
    """
    return external_call[
        "pthread_rwlock_trywrlock", Int32, c_ptr[pthread_rwlock_t]
    ](rwlock)


def pthread_rwlock_unlock(rwlock: c_ptr[pthread_rwlock_t]) -> Int32:
    """C library <pthread.h> function `pthread_rwlock_unlock`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_rwlock_unlock.3p.html

    Prototype:
        int pthread_rwlock_unlock(pthread_rwlock_t *rwlock)

    Description:
        Gives `rwlock` up, whether it was held to read or to write.

    Args:
        rwlock: The lock, which this caller holds.

    Returns:
        0 on success, or the error number on failure.

    Notes:
        Unlocking one this caller does not hold is undefined on most
        platforms and silently permitted on some.
    """
    return external_call[
        "pthread_rwlock_unlock", Int32, c_ptr[pthread_rwlock_t]
    ](rwlock)


def pthread_rwlock_timedrdlock(
    rwlock: c_ptr[pthread_rwlock_t], abs_timeout: c_ptr[timespec]
) -> Int32:
    """C library <pthread.h> function `pthread_rwlock_timedrdlock`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_rwlock_timedrdlock.3p.html

    Prototype:
        int pthread_rwlock_timedrdlock(
            pthread_rwlock_t *restrict rwlock,
            const struct timespec *restrict abs_timeout)

    Description:
        Takes `rwlock` to read, waiting no later than `abs_timeout`
        where a writer holds it.

    Args:
        rwlock: The lock.
        abs_timeout: The moment to give up at, as `timespec`, on the
            `CLOCK_REALTIME` clock.

    Returns:
        0 on success, `ETIMEDOUT` where the moment came first, or
        the error number on failure.

    Notes:
        A lock that can be taken at once is taken whatever the moment
        says -- a deadline already gone only matters where something
        stands in the way. Darwin's libSystem has no symbols for the
        timed read-write lock calls.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "pthread_rwlock_timedrdlock",
            Int32,
            c_ptr[pthread_rwlock_t],
            c_ptr[timespec],
        ](rwlock, abs_timeout)
    else:
        return Int32(-1)


def pthread_rwlock_timedwrlock(
    rwlock: c_ptr[pthread_rwlock_t], abs_timeout: c_ptr[timespec]
) -> Int32:
    """C library <pthread.h> function `pthread_rwlock_timedwrlock`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_rwlock_timedwrlock.3p.html

    Prototype:
        int pthread_rwlock_timedwrlock(
            pthread_rwlock_t *restrict rwlock,
            const struct timespec *restrict abs_timeout)

    Description:
        Takes `rwlock` to write, waiting no later than `abs_timeout`
        where anybody holds it.

    Args:
        rwlock: The lock.
        abs_timeout: The moment to give up at, as `timespec`, on the
            `CLOCK_REALTIME` clock.

    Returns:
        0 on success, `ETIMEDOUT` where the moment came first, or
        the error number on failure.

    Notes:
        A lock that can be taken at once is taken whatever the moment
        says -- a deadline already gone only matters where something
        stands in the way. Darwin's libSystem has no symbols for the
        timed read-write lock calls.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "pthread_rwlock_timedwrlock",
            Int32,
            c_ptr[pthread_rwlock_t],
            c_ptr[timespec],
        ](rwlock, abs_timeout)
    else:
        return Int32(-1)


def pthread_rwlock_clockrdlock(
    rwlock: c_ptr[pthread_rwlock_t], clockid: c_int, abstime: c_ptr[timespec]
) -> Int32:
    """C library <pthread.h> function `pthread_rwlock_clockrdlock`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_rwlock_timedrdlock.3p.html

    Prototype:
        int pthread_rwlock_clockrdlock(
            pthread_rwlock_t *restrict rwlock,
            clockid_t clockid,
            const struct timespec *restrict abstime)

    Description:
        Takes `rwlock` to read, waiting no later than `abstime` as
        counted by `clockid` where a writer holds it.

    Args:
        rwlock: The lock.
        clockid: The clock the moment is read from, such as
            `CLOCK_MONOTONIC` or `CLOCK_REALTIME`.
        abstime: The moment to give up at, as `timespec` on `clockid`.

    Returns:
        0 on success, `ETIMEDOUT` where the moment came first,
        `EINVAL` where the clock is not one the system keeps or the
        moment's nanoseconds are out of range, or another error
        number.

    Notes:
        A lock that can be taken at once is taken whatever the moment
        says -- a deadline already gone only matters where a writer
        stands in the way. The moment itself is checked first: unlike
        `pthread_mutex_clocklock`, a `timespec` whose nanoseconds are
        out of range is refused with `EINVAL` even where the lock is
        free. Darwin's libSystem has no symbols for the explicit-clock
        read-write lock calls.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "pthread_rwlock_clockrdlock",
            Int32,
            c_ptr[pthread_rwlock_t],
            c_int,
            c_ptr[timespec],
        ](rwlock, clockid, abstime)
    else:
        return Int32(-1)


def pthread_rwlock_clockwrlock(
    rwlock: c_ptr[pthread_rwlock_t], clockid: c_int, abstime: c_ptr[timespec]
) -> Int32:
    """C library <pthread.h> function `pthread_rwlock_clockwrlock`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_rwlock_timedrdlock.3p.html

    Prototype:
        int pthread_rwlock_clockwrlock(
            pthread_rwlock_t *restrict rwlock,
            clockid_t clockid,
            const struct timespec *restrict abstime)

    Description:
        Takes `rwlock` to write, waiting no later than `abstime` as
        counted by `clockid` where anybody holds it.

    Args:
        rwlock: The lock.
        clockid: The clock the moment is read from, such as
            `CLOCK_MONOTONIC` or `CLOCK_REALTIME`.
        abstime: The moment to give up at, as `timespec` on `clockid`.

    Returns:
        0 on success, `ETIMEDOUT` where the moment came first,
        `EINVAL` where the clock is not one the system keeps or the
        moment's nanoseconds are out of range, or another error
        number.

    Notes:
        A lock that can be taken at once is taken whatever the moment
        says -- a deadline already gone only matters where a reader or
        a writer stands in the way. The moment is checked even where
        the lock is free, so out-of-range nanoseconds answer `EINVAL`
        there too. Darwin's libSystem has no symbols for the
        explicit-clock read-write lock calls.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "pthread_rwlock_clockwrlock",
            Int32,
            c_ptr[pthread_rwlock_t],
            c_int,
            c_ptr[timespec],
        ](rwlock, clockid, abstime)
    else:
        return Int32(-1)


def pthread_rwlockattr_init(attr: c_ptr[pthread_rwlockattr_t]) -> Int32:
    """C library <pthread.h> function `pthread_rwlockattr_init`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_rwlockattr_init.3p.html

    Prototype:
        int pthread_rwlockattr_init(pthread_rwlockattr_t *attr)

    Description:
        Makes `attr` into the default read-write lock attributes.

    Args:
        attr: The storage, which `pthread_rwlockattr_destroy` gives
            back.

    Returns:
        0 on success, or the error number on failure.
    """
    return external_call[
        "pthread_rwlockattr_init", Int32, c_ptr[pthread_rwlockattr_t]
    ](attr)


def pthread_rwlockattr_destroy(attr: c_ptr[pthread_rwlockattr_t]) -> Int32:
    """C library <pthread.h> function `pthread_rwlockattr_destroy`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_rwlockattr_destroy.3p.html

    Prototype:
        int pthread_rwlockattr_destroy(pthread_rwlockattr_t *attr)

    Description:
        Gives back whatever `pthread_rwlockattr_init` took.

    Args:
        attr: The attributes.

    Returns:
        0 on success, or the error number on failure.
    """
    return external_call[
        "pthread_rwlockattr_destroy", Int32, c_ptr[pthread_rwlockattr_t]
    ](attr)


def pthread_rwlockattr_getpshared(
    attr: c_ptr[pthread_rwlockattr_t], pshared: c_ptr[Int32]
) -> Int32:
    """C library <pthread.h> function `pthread_rwlockattr_getpshared`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_rwlockattr_getpshared.3p.html

    Prototype:
        int pthread_rwlockattr_getpshared(
        const pthread_rwlockattr_t *restrict attr, int *restrict pshared)

    Description:
        Says whether a lock made from `attr` may be shared between
    processes.

    Args:
        attr: The attributes.
        pshared: Where the answer is to be written, as
            `PTHREAD_PROCESS_SHARED` or `PTHREAD_PROCESS_PRIVATE`.

    Returns:
        0 on success, or the error number on failure.
    """
    return external_call[
        "pthread_rwlockattr_getpshared",
        Int32,
        c_ptr[pthread_rwlockattr_t],
        c_ptr[Int32],
    ](attr, pshared)


def pthread_rwlockattr_setpshared(
    attr: c_ptr[pthread_rwlockattr_t], pshared: Int32
) -> Int32:
    """C library <pthread.h> function `pthread_rwlockattr_setpshared`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_rwlockattr_setpshared.3p.html

    Prototype:
        int pthread_rwlockattr_setpshared(pthread_rwlockattr_t *attr,
                                          int pshared)

    Description:
        Says whether a lock made from `attr` may be shared between
        processes.

    Args:
        attr: The attributes, from `pthread_rwlockattr_init`.
        pshared: `PTHREAD_PROCESS_SHARED` or
            `PTHREAD_PROCESS_PRIVATE`.

    Returns:
        0 on success, or `EINVAL` where it is neither.

    Notes:
        PRIVATE is 0 on glibc and 2 here, so pass the constant
        rather than a number. See `pthread_mutexattr_setpshared`.
    """
    return external_call[
        "pthread_rwlockattr_setpshared",
        Int32,
        c_ptr[pthread_rwlockattr_t],
        Int32,
    ](attr, pshared)


def pthread_rwlockattr_getkind_np(
    attr: c_ptr[pthread_rwlockattr_t], kind: c_ptr[Int32]
) -> Int32:
    """C library <pthread.h> function `pthread_rwlockattr_getkind_np`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_rwlockattr_getkind_np.3.html

    Prototype:
        int pthread_rwlockattr_getkind_np(
            const pthread_rwlockattr_t *restrict attr,
            int *restrict pref)

    Description:
        Reads what `attr` says a read-write lock made from it is to
        prefer where readers and a writer are both waiting.

    Args:
        attr: The attributes.
        kind: Where the answer is to be written, compared against
            `PTHREAD_RWLOCK_PREFER_READER_NP`,
            `PTHREAD_RWLOCK_PREFER_WRITER_NP` and
            `PTHREAD_RWLOCK_PREFER_WRITER_NONRECURSIVE_NP`.

    Returns:
        0 on success, or the error number on failure.

    Notes:
        The answer is written straight through the pointer, which is
        not checked for null. The kinds are glibc's own and Darwin's
        libSystem has no symbol for this call.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "pthread_rwlockattr_getkind_np",
            Int32,
            c_ptr[pthread_rwlockattr_t],
            c_ptr[Int32],
        ](attr, kind)
    else:
        return Int32(-1)


def pthread_rwlockattr_setkind_np(
    attr: c_ptr[pthread_rwlockattr_t], kind: Int32
) -> Int32:
    """C library <pthread.h> function `pthread_rwlockattr_setkind_np`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_rwlockattr_getkind_np.3.html

    Prototype:
        int pthread_rwlockattr_setkind_np(pthread_rwlockattr_t *attr,
                                          int pref)

    Description:
        Says what a read-write lock made from `attr` is to prefer
        where readers and a writer are both waiting: readers, writers,
        or writers over readers that would take the lock again.

    Args:
        attr: The attributes, from `pthread_rwlockattr_init`.
        kind: `PTHREAD_RWLOCK_PREFER_READER_NP` (the default),
            `PTHREAD_RWLOCK_PREFER_WRITER_NP` or
            `PTHREAD_RWLOCK_PREFER_WRITER_NONRECURSIVE_NP`.

    Returns:
        0 on success, or `EINVAL` where `kind` is none of them.

    Notes:
        A kind the call does not know is refused and the attributes
        are left as they were. glibc accepts WRITER and reads it back
        but ignores it: a reader can still take the lock while a
        writer waits, because recursive readers would otherwise
        deadlock. The nonrecursive kind is the one that keeps a
        writer from starving. Darwin's libSystem has no symbol for
        this call.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "pthread_rwlockattr_setkind_np",
            Int32,
            c_ptr[pthread_rwlockattr_t],
            Int32,
        ](attr, kind)
    else:
        return Int32(-1)


def pthread_attr_getschedparam(
    attr: c_ptr[pthread_attr_t], param: c_ptr[sched_param]
) -> Int32:
    """C library <pthread.h> function `pthread_attr_getschedparam`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_attr_getschedparam.3.html

    Prototype:
        int pthread_attr_getschedparam(const pthread_attr_t *restrict attr,
                                       struct sched_param *restrict param)

    Description:
        Reads the scheduling priority an attribute object carries.

    Args:
        attr: The attribute object to be queried.
        param: Where the priority is written, as a `sched_param`.

    Returns:
        0 on success, or the error number on failure.

    Notes:
        The policy is a separate setting kept by
        `pthread_attr_getschedpolicy`; this one is the priority alone.
    """
    return external_call[
        "pthread_attr_getschedparam",
        Int32,
        c_ptr[pthread_attr_t],
        c_ptr[sched_param],
    ](attr, param)


def pthread_attr_setschedparam(
    attr: c_ptr[pthread_attr_t], param: c_ptr[sched_param]
) -> Int32:
    """C library <pthread.h> function `pthread_attr_setschedparam`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_attr_setschedparam.3.html

    Prototype:
        int pthread_attr_setschedparam(pthread_attr_t *restrict attr,
                                       const struct sched_param *restrict param)

    Description:
        Sets the scheduling priority an attribute object carries.

    Args:
        attr: The attribute object.
        param: The priority, as a `sched_param`.

    Returns:
        0 on success, or the error number on failure.

    Notes:
        Nothing checks the priority against the policy here — the two
        are kept apart and are put together when a thread is made.
    """
    return external_call[
        "pthread_attr_setschedparam",
        Int32,
        c_ptr[pthread_attr_t],
        c_ptr[sched_param],
    ](attr, param)


def pthread_attr_getschedpolicy(
    attr: c_ptr[pthread_attr_t], policy: c_ptr[Int32]
) -> Int32:
    """C library <pthread.h> function `pthread_attr_getschedpolicy`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_attr_getschedpolicy.3.html

    Prototype:
        int pthread_attr_getschedpolicy(const pthread_attr_t *restrict attr,
                                        int *restrict policy)

    Description:
        Reads the scheduling policy an attribute object carries.

    Args:
        attr: The attribute object to be queried.
        policy: Where the policy is written, as one of the `SCHED_*`
            constants from `libc.sched`.

    Returns:
        0 on success, or the error number on failure.
    """
    return external_call[
        "pthread_attr_getschedpolicy",
        Int32,
        c_ptr[pthread_attr_t],
        c_ptr[Int32],
    ](attr, policy)


def pthread_attr_setschedpolicy(
    attr: c_ptr[pthread_attr_t], policy: Int32
) -> Int32:
    """C library <pthread.h> function `pthread_attr_setschedpolicy`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_attr_setschedpolicy.3.html

    Prototype:
        int pthread_attr_setschedpolicy(pthread_attr_t *attr, int policy)

    Description:
        Sets the scheduling policy an attribute object carries.

    Args:
        attr: The attribute object.
        policy: One of the `SCHED_*` constants.

    Returns:
        0 on success, or `ENOTSUP` where the policy is not one this
        platform runs.

    Notes:
        The number is not the same on both: `SCHED_FIFO` is 1 on glibc
        and 4 here. Take the constant from `libc.sched` rather than
        writing the digit down.
    """
    return external_call[
        "pthread_attr_setschedpolicy", Int32, c_ptr[pthread_attr_t], Int32
    ](attr, policy)


def pthread_attr_getinheritsched(
    attr: c_ptr[pthread_attr_t], inheritsched: c_ptr[Int32]
) -> Int32:
    """C library <pthread.h> function `pthread_attr_getinheritsched`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_attr_getinheritsched.3.html

    Prototype:
        int pthread_attr_getinheritsched(
        const pthread_attr_t *restrict attr, int *restrict inheritsched)

    Description:
        Says whether a thread made from these attributes is to take
        its scheduling from the caller or carry its own.

    Args:
        attr: The attribute object to be queried.
        inheritsched: Where the answer is written, as
            `PTHREAD_INHERIT_SCHED` or `PTHREAD_EXPLICIT_SCHED`.

    Returns:
        0 on success, or the error number on failure.
    """
    return external_call[
        "pthread_attr_getinheritsched",
        Int32,
        c_ptr[pthread_attr_t],
        c_ptr[Int32],
    ](attr, inheritsched)


def pthread_attr_setinheritsched(
    attr: c_ptr[pthread_attr_t], inheritsched: Int32
) -> Int32:
    """C library <pthread.h> function `pthread_attr_setinheritsched`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_attr_setinheritsched.3.html

    Prototype:
        int pthread_attr_setinheritsched(pthread_attr_t *attr,
                                         int inheritsched)

    Description:
        Says whether a thread made from these attributes is to take
        its scheduling from the caller or carry its own.

    Args:
        attr: The attribute object.
        inheritsched: `PTHREAD_INHERIT_SCHED` or
            `PTHREAD_EXPLICIT_SCHED`.

    Returns:
        0 on success, or `EINVAL` where it is neither.

    Notes:
        INHERIT is 0 on glibc and 1 here, and EXPLICIT is 1 and 2 —
        a test that wants the other one should name it rather than
        flip a bit.
    """
    return external_call[
        "pthread_attr_setinheritsched", Int32, c_ptr[pthread_attr_t], Int32
    ](attr, inheritsched)


def pthread_attr_getscope(
    attr: c_ptr[pthread_attr_t], scope: c_ptr[Int32]
) -> Int32:
    """C library <pthread.h> function `pthread_attr_getscope`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_attr_getscope.3.html

    Prototype:
        int pthread_attr_getscope(const pthread_attr_t *restrict attr,
                                  int *restrict contentionscope)

    Description:
        Reads how far the threads made from these attributes are to
        contend with one another.

    Args:
        attr: The attribute object to be queried.
        scope: Where the answer is written, as `PTHREAD_SCOPE_SYSTEM`
            or `PTHREAD_SCOPE_PROCESS`.

    Returns:
        0 on success, or the error number on failure.
    """
    return external_call[
        "pthread_attr_getscope",
        Int32,
        c_ptr[pthread_attr_t],
        c_ptr[Int32],
    ](attr, scope)


def pthread_attr_setscope(attr: c_ptr[pthread_attr_t], scope: Int32) -> Int32:
    """C library <pthread.h> function `pthread_attr_setscope`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_attr_setscope.3.html

    Prototype:
        int pthread_attr_setscope(pthread_attr_t *attr, int contentionscope)

    Description:
        Says how far the threads made from these attributes are to
        contend with one another.

    Args:
        attr: The attribute object.
        scope: `PTHREAD_SCOPE_SYSTEM` or `PTHREAD_SCOPE_PROCESS`.

    Returns:
        0 on success, `ENOTSUP` where the platform runs only one of
        them, or `EINVAL` where it is neither.

    Notes:
        Darwin's own header says it supports SYSTEM only, so asking
        for PROCESS there is expected to be refused rather than to
        change anything. The two numbers differ across platforms in
        any case: SYSTEM is 0 on glibc and 1 here.
    """
    return external_call[
        "pthread_attr_setscope", Int32, c_ptr[pthread_attr_t], Int32
    ](attr, scope)


# Whether a thread may be cancelled, and if so, when. POSIX fixes
# neither pair of numbers, and the two platforms disagree on both:
# ENABLE is 0 on glibc and 1 here, DEFERRED is 0 and 2. It is worth
# knowing that on Darwin these are laid out as two bits — ENABLE is
# 0x01 and DEFERRED is 0x02 — so 0 is not the neutral value there
# that it is here.
comptime PTHREAD_CANCEL_ENABLE: Int32 = 1 if CompilationTarget.is_macos() else 0
comptime PTHREAD_CANCEL_DISABLE: Int32 = 0 if CompilationTarget.is_macos() else 1
comptime PTHREAD_CANCEL_DEFERRED: Int32 = 2 if CompilationTarget.is_macos() else 0
comptime PTHREAD_CANCEL_ASYNCHRONOUS: Int32 = (
    0 if CompilationTarget.is_macos() else 1
)


# This one conforms to `TrivialRegisterPassable`, which no other
# struct in the package does. The others are opaque blocks that go to
# libc by pointer and are written into there; this is a handle that
# `pthread_self` hands back by value and that `pthread_equal` takes
# two of, and being copied around is the whole of what happens to it.
# It is one machine word on both platforms, so it fits.
struct pthread_t(TrivialRegisterPassable):
    """An opaque `pthread_t` from `<pthread.h>`: which thread it is.

    glibc's is the thread's `pid_t`; Darwin's a pointer to a struct
    it keeps. Both are one word, and which of the two this is stays
    private, there being nothing to do with one besides hand it back
    to a call that asks, or put two of them to `pthread_equal`.
    """

    var _opaque: UInt64

    def __init__(out self):
        """A zeroed handle, which is no thread at all."""
        self._opaque = 0


def pthread_self() -> pthread_t:
    """C library <pthread.h> function `pthread_self`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_self.3.html

    Prototype:
        pthread_t pthread_self(void)

    Description:
        Names the thread that asked.

    Returns:
        The calling thread's ID.

    Notes:
        Never fails, and the ID is not a number to be read: on Darwin
        it is a pointer. `pthread_equal` is how two are compared.
    """
    return external_call["pthread_self", pthread_t]()


def pthread_equal(t1: pthread_t, t2: pthread_t) -> Int32:
    """C library <pthread.h> function `pthread_equal`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_equal.3.html

    Prototype:
        int pthread_equal(pthread_t t1, pthread_t t2)

    Description:
        Says whether two thread IDs are the same thread.

    Args:
        t1: One thread ID.
        t2: The other.

    Returns:
        Nonzero if the two are the same thread, 0 if they are not.

    Notes:
        Thread IDs are not compared with `==` in portable code, this
        being the call that does it. On Darwin the ID is a pointer.
    """
    return external_call["pthread_equal", Int32, pthread_t, pthread_t](t1, t2)


def pthread_create(
    thread: c_ptr[pthread_t],
    attr: c_ptr[pthread_attr_t],
    start_routine: def(c_ptr[c_void]) thin -> c_ptr[c_void],
    arg: c_ptr[c_void],
) -> Int32:
    """C library <pthread.h> function `pthread_create`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_create.3.html

    Prototype:
        int pthread_create(pthread_t *thread, const pthread_attr_t *attr, void *(*start_routine)(void *), void *arg)

    Description:
        Starts a second thread of control, which calls `start_routine`
        with `arg` and whose ID is written to `thread`.

        This is the call the rest of the module was waiting on. It was
        left unbound for a long time on the reading that Mojo has no way
        to hand C a function: it has. A `def` that captures nothing
        converts to a `thin` function value, and a thin function value
        is a code address -- the eight bytes C's `void *(*)(void *)`
        holds -- so the argument goes as it is, and the thread it starts
        calls back into Mojo.

        What cannot cross is state. A `thin` function value has no
        environment with it, so `start_routine` reaches nothing that was
        in scope where it was written; everything it is to work on goes
        through `arg`, which is what C's signature is shaped around.
        Point it at a struct, or at a block from `unsafe_alloc`, and mind
        that the thread and the caller are now reading the same bytes at
        the same time.

    Args:
        thread: Where to write the new thread's ID.
        attr: The attributes to start it with, or a null pointer for the
            defaults -- joinable, with the usual stack.
        start_routine: What the thread is to run.
        arg: Handed to `start_routine` unchanged.

    Returns:
        0 on success. `EAGAIN` when the system cannot make another
        thread, `EINVAL` when the attributes make no sense, `EPERM` when
        the caller may not set the scheduling policy asked for.
    """
    return external_call[
        "pthread_create",
        Int32,
        c_ptr[pthread_t],
        c_ptr[pthread_attr_t],
        def(c_ptr[c_void]) thin -> c_ptr[c_void],
        c_ptr[c_void],
    ](thread, attr, start_routine, arg)


def pthread_join(thread: pthread_t, retval: c_ptr[c_ptr[c_void]]) -> Int32:
    """C library <pthread.h> function `pthread_join`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_join.3.html

    Prototype:
        int pthread_join(pthread_t thread, void **retval)

    Description:
        Waits for a thread to finish and, unless `retval` is null, writes
        there what that thread returned: the pointer its start routine
        answered, or the one `pthread_exit` was given.

        A thread that is joinable has to be joined, or its resources stay
        held after it ends. A thread that has been detached cannot be,
        and this answers `EINVAL` for it.

    Args:
        thread: The thread to wait for.
        retval: Where to write what it returned, or a null pointer to
            throw that away.

    Returns:
        0 on success, `ESRCH` where no such thread was found, `EINVAL`
        where the thread is not joinable, or `EDEADLK` where the thread
        is the one asking.
    """
    return external_call[
        "pthread_join", Int32, pthread_t, c_ptr[c_ptr[c_void]]
    ](thread, retval)


def pthread_tryjoin_np(
    thread: pthread_t, retval: c_ptr[c_ptr[c_void]]
) -> Int32:
    """C library <pthread.h> function `pthread_tryjoin_np`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_tryjoin_np.3.html

    Prototype:
        int pthread_tryjoin_np(pthread_t thread, void **retval)

    Description:
        Joins `thread` if it has already ended, and answers `EBUSY`
        without waiting where it is still running.

    Args:
        thread: The thread to join.
        retval: Where to write what it returned, or a null pointer to
            throw that away.

    Returns:
        0 on success, `EBUSY` where the thread has not ended, `ESRCH`
        where no such thread was found, `EINVAL` where the thread is
        not joinable, or `EDEADLK` where it is the one asking.

    Notes:
        The non-blocking half of the joining calls: the thread is
        joined only where the answer is 0, and one that has ended is
        waited for not at all. Darwin's libSystem has no symbol for
        this call.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "pthread_tryjoin_np", Int32, pthread_t, c_ptr[c_ptr[c_void]]
        ](thread, retval)
    else:
        return Int32(-1)


def pthread_timedjoin_np(
    thread: pthread_t,
    retval: c_ptr[c_ptr[c_void]],
    abstime: c_ptr[timespec],
) -> Int32:
    """C library <pthread.h> function `pthread_timedjoin_np`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_timedjoin_np.3.html

    Prototype:
        int pthread_timedjoin_np(pthread_t thread, void **retval,
                                 const struct timespec *abstime)

    Description:
        Waits for `thread` to end, no later than `abstime` on the
        wall clock, and joins it.

    Args:
        thread: The thread to wait for.
        retval: Where to write what it returned, or a null pointer to
            throw that away.
        abstime: The moment to give up at, as a `timespec` on
            `CLOCK_REALTIME`.

    Returns:
        0 on success, `ETIMEDOUT` where the thread was still running
        at that moment, or the error number `pthread_join` answers.

    Notes:
        Where `ETIMEDOUT` comes back the thread is still running and
        still joinable, so the caller can wait again. Darwin's
        libSystem has no symbol for this call.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "pthread_timedjoin_np",
            Int32,
            pthread_t,
            c_ptr[c_ptr[c_void]],
            c_ptr[timespec],
        ](thread, retval, abstime)
    else:
        return Int32(-1)


def pthread_clockjoin_np(
    thread: pthread_t,
    retval: c_ptr[c_ptr[c_void]],
    clockid: c_int,
    abstime: c_ptr[timespec],
) -> Int32:
    """C library <pthread.h> function `pthread_clockjoin_np`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_timedjoin_np.3.html

    Prototype:
        int pthread_clockjoin_np(pthread_t thread, void **retval,
                                 clockid_t clockid,
                                 const struct timespec *abstime)

    Description:
        Waits for `thread` to end, no later than `abstime` as counted
        by `clockid`, and joins it.

    Args:
        thread: The thread to wait for.
        retval: Where to write what it returned, or a null pointer to
            throw that away.
        clockid: The clock the moment is read from, such as
            `CLOCK_MONOTONIC` or `CLOCK_REALTIME`.
        abstime: The moment to give up at, as a `timespec` on
            `clockid`.

    Returns:
        0 on success, `ETIMEDOUT` where the thread was still running
        at that moment, `EINVAL` where the clock is not one the
        system keeps, or the error number `pthread_join` answers.

    Notes:
        The waiting of `pthread_timedjoin_np` with the clock named:
        where `ETIMEDOUT` comes back the thread is still running and
        still joinable. Darwin's libSystem has no symbol for this
        call.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "pthread_clockjoin_np",
            Int32,
            pthread_t,
            c_ptr[c_ptr[c_void]],
            c_int,
            c_ptr[timespec],
        ](thread, retval, clockid, abstime)
    else:
        return Int32(-1)


def pthread_exit(retval: c_ptr[c_void]) -> c_void:
    """C library <pthread.h> function `pthread_exit`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_exit.3.html

    Prototype:
        void pthread_exit(void *retval)

    Description:
        Ends the thread that calls it, which is what returning from the
        start routine does, and leaves `retval` for `pthread_join` to
        find.

        Called from the first thread it ends the process, the same as
        `exit`, but without the return value a caller could read: the
        last thread to end sets what the process answers with.

    Args:
        retval: What the thread is to be said to have returned.
    """
    return external_call["pthread_exit", c_void, c_ptr[c_void]](retval)


def pthread_detach(thread: pthread_t) -> Int32:
    """C library <pthread.h> function `pthread_detach`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_detach.3.html

    Prototype:
        int pthread_detach(pthread_t thread);

    Description:
        Tells the library that this thread's resources may be given
        back when it finishes, no one being going to join it.

    Args:
        thread: The thread to be detached.

    Returns:
        0 on success, `EINVAL` where the thread is not joinable, or
        `ESRCH` where no such thread was found.
    """
    return external_call["pthread_detach", Int32, pthread_t](thread)


def pthread_cancel(thread: pthread_t) -> Int32:
    """C library <pthread.h> function `pthread_cancel`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_cancel.3.html

    Prototype:
        int pthread_cancel(pthread_t thread);

    Description:
        Asks that a thread be cancelled.

    Args:
        thread: The thread to be cancelled.

    Returns:
        0 on success, or `ESRCH` where no such thread was found.

    Notes:
        A request rather than an act: it is held against the thread
        and taken up at a cancellation point, of which
        `pthread_testcancel` is one, unless the thread has cancelled
        disabled. It is bound and not called here: what it asks for
        cannot be taken back, and a test that asked it of itself
        could not go on to check anything.
    """
    return external_call["pthread_cancel", Int32, pthread_t](thread)


def pthread_setcancelstate(state: Int32, oldstate: c_ptr[Int32]) -> Int32:
    """C library <pthread.h> function `pthread_setcancelstate`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_setcancelstate.3.html

    Prototype:
        int pthread_setcancelstate(int state, int *oldstate);

    Description:
        Says whether this thread is to be cancellable, and hands back
        what it was.

    Args:
        state: `PTHREAD_CANCEL_ENABLE` or `PTHREAD_CANCEL_DISABLE`.
        oldstate: Where the state it had before is written, or
            `null_ptr[Int32]()` where that is not wanted.

    Returns:
        0 on success, or `EINVAL` where `state` is neither.
    """
    return external_call["pthread_setcancelstate", Int32, Int32, c_ptr[Int32]](
        state, oldstate
    )


def pthread_setcanceltype(type: Int32, oldtype: c_ptr[Int32]) -> Int32:
    """C library <pthread.h> function `pthread_setcanceltype`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_setcanceltype.3.html

    Prototype:
        int pthread_setcanceltype(int type, int *oldtype);

    Description:
        Says when a cancellation asked of this thread is to be taken
        up, and hands back what it was.

    Args:
        type: `PTHREAD_CANCEL_DEFERRED` or
            `PTHREAD_CANCEL_ASYNCHRONOUS`.
        oldtype: Where the type it had before is written, or
            `null_ptr[Int32]()` where that is not wanted.

    Returns:
        0 on success, or `EINVAL` where `type` is neither.

    Notes:
        ASYNCHRONOUS, which lets a thread be stopped anywhere it
        happens to be rather than at a point it asked for, is not
        something to ask of a thread whose cleanup one is not
        certain of.
    """
    return external_call["pthread_setcanceltype", Int32, Int32, c_ptr[Int32]](
        type, oldtype
    )


def pthread_testcancel() raises:
    """C library <pthread.h> function `pthread_testcancel`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_testcancel.3.html

    Prototype:
        void pthread_testcancel(void);

    Description:
        Puts a cancellation point here: a cancellation asked of this
        thread is taken up at this line if there is one waiting.

    Notes:
        Does nothing and comes back at once where nothing is waiting,
        which is the case this is called under here. It is the
        opposite of harmless where something is, the thread ending
        at this line rather than carrying on.
    """
    external_call["pthread_testcancel", NoneType]()


# A key is a number the library hands out rather than a pointer to
# anything, and it is a different width on the two platforms: an
# `unsigned int` on glibc and an `unsigned long` here. It is called by
# whichever of the two this one uses, that being what the calls take,
# and it is not wrapped in anything, since there is nothing to hide:
# a key is passed around and compared with nothing, and the only calls
# it answers to are the four in this group.
comptime pthread_key_t = UInt64 if CompilationTarget.is_macos() else UInt32


def pthread_key_create(
    key: c_ptr[pthread_key_t], destructor: c_ptr[UInt8]
) -> Int32:
    """C library <pthread.h> function `pthread_key_create`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_key_create.3.html

    Prototype:
        int pthread_key_create(pthread_key_t *key, void (*)(void *));

    Description:
        Has the library set aside a slot this thread may keep one
        thing in, and hands back the key that names it.

    Args:
        key: Where the new key is written.
        destructor: What is to be done with what is in the slot when
            the thread ends. A Mojo closure cannot be made into a C
            function pointer, so what goes here is
            `null_ptr[UInt8]()`, which is to say nothing at all: the
            value is left where it is when the thread ends.

    Returns:
        0 on success, `EAGAIN` where the library is out of keys, or
        `ENOMEM` where it cannot make another.

    Notes:
        The slot starts out holding nothing, and every thread has its
        own under the same key. `pthread_key_delete` gives it back.
    """
    return external_call[
        "pthread_key_create", Int32, c_ptr[pthread_key_t], c_ptr[UInt8]
    ](key, destructor)


def pthread_getspecific(key: pthread_key_t) -> c_ptr[UInt8]:
    """C library <pthread.h> function `pthread_getspecific`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_getspecific.3.html

    Prototype:
        void *pthread_getspecific(pthread_key_t key);

    Description:
        Reads what this thread has put in the slot `key` names.

    Args:
        key: The key `pthread_key_create` handed back.

    Returns:
        What was put there, or NULL where nothing was: every thread
        starts with nothing in it. `is_null` is how it is asked.
    """
    return external_call["pthread_getspecific", c_ptr[UInt8], pthread_key_t](
        key
    )


def pthread_setspecific(key: pthread_key_t, value: c_ptr[UInt8]) -> Int32:
    """C library <pthread.h> function `pthread_setspecific`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_setspecific.3.html

    Prototype:
        int pthread_setspecific(pthread_key_t key, const void *value);

    Description:
        Puts one thing in the slot `key` names, for this thread.

    Args:
        key: The key `pthread_key_create` handed back.
        value: What to put there, or `null_ptr[UInt8]()` for nothing.

    Returns:
        0 on success, or `ENOMEM` where the library has no room.

    Notes:
        What is in the slot is a pointer and is not copied, and
        nothing happens to whatever was there before. Where a
        destructor was given to `pthread_key_create`, the thread's
        ending is what calls it; giving nothing there, as is the only
        thing that can be done from Mojo, means the value is left
        alone when the thread ends.
    """
    return external_call[
        "pthread_setspecific", Int32, pthread_key_t, c_ptr[UInt8]
    ](key, value)


def pthread_key_delete(key: pthread_key_t) -> Int32:
    """C library <pthread.h> function `pthread_key_delete`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_key_delete.3.html

    Prototype:
        int pthread_key_delete(pthread_key_t key);

    Description:
        Gives the slot `key` names back to the library.

    Args:
        key: The key `pthread_key_create` handed back.

    Returns:
        0 on success, or `EINVAL` where the key is not one that was
        handed out.

    Notes:
        Whatever the thread had in the slot is not disposed of here,
        and no destructor runs: a thread that kept something in it is
        to see to that itself first.
    """
    return external_call["pthread_key_delete", Int32, pthread_key_t](key)


def pthread_sigmask(
    how: Int32, set: c_ptr[UInt8], oldset: c_ptr[UInt8]
) -> Int32:
    """Libc POSIX `pthread_sigmask` function.

    Description:
        Says which signals this thread is to be handed, which is a
        thing each thread keeps for itself and not one the process
        keeps.

    Args:
        how: Which of the `SIG_` names to do it by — `SIG_BLOCK` to
            add to what is blocked, `SIG_UNBLOCK` to take away, and
            `SIG_SETMASK` to say the whole of it.
        set: The set of signals `how` is about, which is read, or a
            null pointer where nothing is to be changed.
        oldset: Where to put the mask as it was before, which is
            written to, or a null pointer where that is not wanted.

    Returns:
        0 where it was said, or a number that says what went wrong,
        which is not in `errno`.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/pthread_sigmask.3.html).
        Fn signature: `int pthread_sigmask(int how,
            const sigset_t *restrict set, sigset_t *restrict oldset)`.

        This is `sigprocmask` for one thread rather than for the
        process, and in a process of one thread the two are the same
        call; POSIX does not say which `sigprocmask` does in a
        process of many, which is why this is the one to call there.

        Which signals are blocked is kept per thread, but what a
        signal does when it is delivered is kept for the whole
        process, so blocking one in one thread does not stop another
        thread from being given it.

        `set` and `oldset` are `sigset_t`, which is not laid out the
        same on the two platforms and is not bound here: a block of
        zeroes big enough for either, filled by `sigemptyset`, is
        what is handed in.
    """
    return external_call[
        "pthread_sigmask", Int32, Int32, c_ptr[UInt8], c_ptr[UInt8]
    ](how, set, oldset)


def pthread_kill(thread: pthread_t, sig: Int32) -> Int32:
    """Libc POSIX `pthread_kill` function.

    Description:
        Sends a signal to one thread.

    Args:
        thread: The thread to send it to, which is `pthread_self`
            for this one.
        sig: Which signal to send, or 0 to send none and only ask
            whether the thread is there.

    Returns:
        0 where it was sent, or a number that says what went wrong,
        which is not in `errno`.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/pthread_kill.3.html).
        Fn signature: `int pthread_kill(pthread_t thread, int sig)`.

        This is `kill` for a thread rather than for a process, and it
        is the only one that can send to one: `kill` sends to a
        process and whichever of its threads takes it is not a thing
        a caller can say.

        Signal 0 is the one that sends nothing. What it does instead
        is the check, which is what makes it the only signal worth
        sending in a test: whether the thread is there is answered
        without disturbing it.

        What the signal does when it arrives is whatever the whole
        process has been told for that number, which is `sigaction`'s
        to say and not this call's.
    """
    return external_call["pthread_kill", Int32, pthread_t, Int32](thread, sig)


def pthread_kill_other_threads_np() -> None:
    """C library <pthread.h> function `pthread_kill_other_threads_np`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_kill_other_threads_np.3.html

    Description:
        GNU's obsolete word for ending every thread of the process
        except the one that calls it, once used before an exec.

    Notes:
        Fn signature: `void pthread_kill_other_threads_np(void)`.

        This is here as a name rather than as a call any test can make.
        The GNU C library declares no header prototype for it and keeps
        the symbol only at a non-default version (version 2.2.5 of the
        library), so a just-in-time lookup of the bare name finds
        nothing, and even a built program has to name that version
        explicitly to link against it. Asking it would also end the
        suite's own worker threads. Darwin has no such call.
    """
    comptime if not CompilationTarget.is_macos():
        external_call["pthread_kill_other_threads_np", NoneType]()


def pthread_getschedparam(
    thread: pthread_t, policy: c_ptr[Int32], param: c_ptr[sched_param]
) -> Int32:
    """C library <pthread.h> function `pthread_getschedparam`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_getschedparam.3.html

    Prototype:
        int pthread_getschedparam(pthread_t thread, int *policy,
                                  struct sched_param *param)

    Description:
        The scheduling policy a thread runs under and the priority it
        has in it, which are one answer rather than two: a priority
        means nothing without the policy it is a priority in, the range
        of priorities being different for each.

    Args:
        thread: The thread to ask about, which is `pthread_self` for
            this one.
        policy: Where the policy is written, one of the `SCHED_*`
            numbers.
        param: Where the priority is written.

    Returns:
        0, or a number that says what went wrong.

    Notes:
        The reason is the return value and not `errno`, which is the
        pthread way and the reason it is worth looking at rather than
        the pointer.

        The same question can be asked of a process rather than of a
        thread, by `sched_getparam` and `sched_getscheduler`, and for
        the thread a program starts on the two answers agree.
    """

    return external_call[
        "pthread_getschedparam",
        Int32,
        pthread_t,
        c_ptr[Int32],
        c_ptr[sched_param],
    ](thread, policy, param)


def pthread_setschedparam(
    thread: pthread_t, policy: Int32, param: c_ptr[sched_param]
) -> Int32:
    """C library <pthread.h> function `pthread_setschedparam`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_setschedparam.3.html

    Prototype:
        int pthread_setschedparam(pthread_t thread, int policy,
                                  const struct sched_param *param)

    Description:
        Asks for a thread to run under another policy, or at another
        priority in the one it has. Both are asked for at once, neither
        of them being optional: a policy with no priority in it is not
        a thing a thread can be given.

    Args:
        thread: The thread to change, which is `pthread_self` for this
            one.
        policy: The policy to run it under, one of the `SCHED_*`
            numbers.
        param: The priority to run it at, which has to be one that
            policy allows.

    Returns:
        0, or a number that says what went wrong.

    Notes:
        A policy that does not exist and a priority outside the range of
        one that does are both refused rather than rounded to the
        nearest that would do.

        Changing another thread's parameters takes the right to do so.
        Changing this one's to the pair it already has does not, which
        is what makes the round trip something a test can ask for.
    """

    return external_call[
        "pthread_setschedparam", Int32, pthread_t, Int32, c_ptr[sched_param]
    ](thread, policy, param)


# What a refused `sem_open` hands back: a pointer no check passes,
# the word for failure in the slot a semaphore comes back in --
# the null word here and the all-ones word on Darwin, which is
# why the constant is asked of each platform's own headers.
comptime SEM_FAILED: c_int = 0 if CompilationTarget.is_linux() else -1


def sem_open(
    name: c_ptr[UInt8], oflag: Int32, mode: c_int, value: c_int
) -> c_ptr[c_int]:
    """C library <semaphore.h> function `sem_open`, taken with the
    mode and the starting value the creating ask carries.

    Reference:
        https://man7.org/linux/man-pages/man3/sem_open.3.html

    Description:
        A named semaphore opened or made: the caller's name finds
        it among the system's, and the creating ask -- the flag
        saying a new one is wanted, the mode it is made with, the
        count it starts from -- leaves it ready for the first
        `sem_wait` before anything waits.

    Args:
        name: The name it is known by, starting with a slash.
        oflag: The flag word: `O_CREAT` to make one if there is
            not one, `O_CREAT` with `O_EXCL` to refuse one that
            already is.
        mode: The permissions a made semaphore is made with.
        value: The count a made semaphore starts from.

    Returns:
        The semaphore, and the word for failure when the ask is
        refused -- the same slot carrying the semaphore or the
        refusal, which is why the caller checks.

    Notes:
        The wrapper has been in the C library since 2.2.5. C's own
        prototype is variadic: two arguments when the caller
        opens what exists, four when it makes what does not --
        and the asking here is the four-argument form, the two
        the opening ask does not want being ones the kernel
        leaves alone, so an opener hands any numbers for them.
        A name that has a slash behind it and one after is the
        caller's to get right; the system keeps the semaphores
        by name until they are unlinked, the same keeping files
        get.
    """
    return external_call[
        "sem_open", c_ptr[c_int], c_ptr[UInt8], Int32, c_int, c_int
    ](name, oflag, mode, value)


def sem_close(sem: c_ptr[c_int]) -> Int32:
    """C library <semaphore.h> function `sem_close`.

    Reference:
        https://man7.org/linux/man-pages/man3/sem_close.3.html

    Description:
        The caller's hold on a named semaphore given back: the
        descriptor the name gave this process is closed, the
        semaphore itself staying with the system until it is
        unlinked, for whoever opens the name next.

    Args:
        sem: The semaphore the caller holds.

    Returns:
        0 on success, -1 with `errno` saying why.

    Notes:
        The wrapper has been in the C library since 2.2.5. What
        closing does not do is destroy: a named semaphore is the
        system's, and it outlives the process that closed it --
        the taking down is `sem_unlink`'s, and the semaphore
        whose last name goes is gone when the last hold does.
    """
    return external_call["sem_close", Int32, c_ptr[c_int]](sem)


def sem_unlink(name: c_ptr[UInt8]) -> Int32:
    """C library <semaphore.h> function `sem_unlink`.

    Reference:
        https://man7.org/linux/man-pages/man3/sem_unlink.3.html

    Description:
        The name taken off the system's list of semaphores: what
        is open stays open, what opens the name after finds
        nothing, and the semaphore dies when the last of its
        holds goes -- the taking down the way an unlink of a
        file is.

    Args:
        name: The name the semaphore is known by.

    Returns:
        0 on success, -1 with `errno` saying why.

    Notes:
        The wrapper has been in the C library since 2.2.5. The
        name and the semaphore are two things until the last
        hold goes: an unlink of a name others hold is the start
        of the end, not the end, and a caller that tests what
        unlinking means opens the name after and finds nothing.
    """
    return external_call["sem_unlink", Int32, c_ptr[UInt8]](name)


def sem_wait(sem: c_ptr[c_int]) -> Int32:
    """C library <semaphore.h> function `sem_wait`.

    Reference:
        https://man7.org/linux/man-pages/man3/sem_wait.3.html

    Description:
        The count taken down by one: when there is a count to
        take, this comes back having taken it, and when there is
        not, this is where the caller waits until there is.

    Args:
        sem: The semaphore to take from.

    Returns:
        0 on success, -1 with `errno` saying why.

    Notes:
        The wrapper has been in the C library since 2.2.5. What
        a count of nothing means is a wait, and what a caller
        that cannot wait wants is `sem_trywait`, which asks the
        same question and refuses to stand in line -- the two
        being the same ask with the waiting on or off.
    """
    return external_call["sem_wait", Int32, c_ptr[c_int]](sem)


def sem_trywait(sem: c_ptr[c_int]) -> Int32:
    """C library <semaphore.h> function `sem_trywait`.

    Reference:
        https://man7.org/linux/man-pages/man3/sem_trywait.3.html

    Description:
        The count taken down by one if there is a count, and a
        refusal with `EAGAIN` if there is not -- the same ask
        `sem_wait` asks, answered without the standing in line.

    Args:
        sem: The semaphore to try to take from.

    Returns:
        0 on success, -1 with `errno` saying why.

    Notes:
        The wrapper has been in the C library since 2.2.5. The
        refusal is the answer: a caller that probes whether the
        thing is available gets its answer at once, and a
        caller that meant to wait should have called the one
        that waits.
    """
    return external_call["sem_trywait", Int32, c_ptr[c_int]](sem)


def sem_post(sem: c_ptr[c_int]) -> Int32:
    """C library <semaphore.h> function `sem_post`.

    Reference:
        https://man7.org/linux/man-pages/man3/sem_post.3.html

    Description:
        The count put up by one: the half of the semaphore's
        work the giver does, and the waking of whoever is
        waiting for the count to be there.

    Args:
        sem: The semaphore to add to.

    Returns:
        0 on success, -1 with `errno` saying why.

    Notes:
        The wrapper has been in the C library since 2.2.5. The
        count has no top the kernel holds it under -- a giver
        that posts more than the takers take builds the count
        up as high as it posts, which is the caller's own
        arithmetic to keep sane.
    """
    return external_call["sem_post", Int32, c_ptr[c_int]](sem)


def sem_timedwait(sem: c_ptr[c_int], abs_timeout: c_ptr[timespec]) -> Int32:
    """C library <semaphore.h> function `sem_timedwait`.

    Reference:
        https://man7.org/linux/man-pages/man3/sem_timedwait.3.html

    Description:
        The count taken down by one, or the waiting given up on
        at a time the caller names: the same ask `sem_wait`
        asks, with a moment after which the caller would rather
        be told there was nothing than kept waiting.

    Args:
        sem: The semaphore to take from.
        abs_timeout: The moment to give up at, as `CLOCK_REALTIME`
            counts it -- absolute, not a length of waiting.

    Returns:
        0 on success, -1 with `errno` saying why.

    Notes:
        The wrapper has been in the C library since 2.2.5. The
        moment is a moment and not a wait: the caller that
        wants to stand in line for a second takes the clock's
        reading now and hands the clock's reading in a second --
        and the refusal that comes at the moment is `ETIMEDOUT`,
        the word for the time being spent and the count still
        not there.
    """
    return external_call["sem_timedwait", Int32, c_ptr[c_int], c_ptr[timespec]](
        sem, abs_timeout
    )


def sem_clockwait(
    sem: c_ptr[c_int], clockid: c_int, abs_timeout: c_ptr[timespec]
) -> Int32:
    """C library <semaphore.h> function `sem_clockwait`.

    Reference:
        https://man7.org/linux/man-pages/man3/sem_clockwait.3.html

    Prototype:
        int sem_clockwait(sem_t *restrict sem, clockid_t clock_id,
                          const struct timespec *restrict abs_timeout)

    Description:
        The count taken down by one, or the waiting given up on at a
        moment `clockid` counts: the same ask `sem_timedwait` asks,
        with the clock named.

    Args:
        sem: The semaphore to take from.
        clockid: The clock the moment is read from, such as
            `CLOCK_MONOTONIC` or `CLOCK_REALTIME`.
        abs_timeout: The moment to give up at, as an absolute time on
            `clockid`.

    Returns:
        0 on success, -1 with `errno` saying why: `ETIMEDOUT` where
        the moment came first, `EINVAL` where the clock is not one the
        system keeps or the moment is out of range.

    Notes:
        Like the other semaphore calls this one answers -1 and sets
        `errno` rather than answering the error number itself. Darwin's
        libSystem has no symbol for this call.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "sem_clockwait",
            Int32,
            c_ptr[c_int],
            c_int,
            c_ptr[timespec],
        ](sem, clockid, abs_timeout)
    else:
        return Int32(-1)


def sem_init(sem: c_ptr[c_int], pshared: Int32, value: c_int) -> Int32:
    """C library <semaphore.h> function `sem_init`.

    Reference:
        https://man7.org/linux/man-pages/man3/sem_init.3.html

    Description:
        An unnamed semaphore made where the caller has room for
        it: the count starts where the caller says, and the
        second argument says who may share it -- the one process
        that holds it, or processes across a map made for
        sharing.

    Args:
        sem: Where the semaphore is made, room the caller has.
        pshared: 0 for a semaphore of this process alone, not 0
            for one shared through a map the processes have in
            common.
        value: The count it starts from.

    Returns:
        0 on success, -1 with `errno` saying why.

    Notes:
        The wrapper has been in the C library since 2.2.5. What
        is made unnamed is taken down unnamed: `sem_destroy`
        for the room the caller gave, there being no name for
        the system to keep alive after. A semaphore made this
        way in memory that vanishes with the process is a
        semaphore that vanishes with it, which is what the
        named ones are for.
    """
    return external_call["sem_init", Int32, c_ptr[c_int], Int32, c_int](
        sem, pshared, value
    )


def sem_destroy(sem: c_ptr[c_int]) -> Int32:
    """C library <semaphore.h> function `sem_destroy`.

    Reference:
        https://man7.org/linux/man-pages/man3/sem_destroy.3.html

    Description:
        The unnamed semaphore taken down: the room the caller
        gave is the caller's again, and a semaphore whose
        takers or givers are still waiting is one that refuses
        to be taken down.

    Args:
        sem: The unnamed semaphore to take down.

    Returns:
        0 on success, -1 with `errno` saying why.

    Notes:
        The wrapper has been in the C library since 2.2.5. What
        a caller destroys it must not use again -- the room is
        the caller's, and what the room held is the caller's to
        have left there, which is why the named kind, kept by
        the system and closed rather than destroyed, is the
        kind that outlives its maker.
    """
    return external_call["sem_destroy", Int32, c_ptr[c_int]](sem)


def sem_getvalue(sem: c_ptr[c_int], valp: c_ptr[Int32]) -> Int32:
    """C library <semaphore.h> function `sem_getvalue`.

    Reference:
        https://man7.org/linux/man-pages/man3/sem_getvalue.3.html

    Description:
        The count as it stands at the moment of the asking,
        written where the caller points -- a reading and not a
        promise, the count being whatever it is when the answer
        is used.

    Args:
        sem: The semaphore to read.
        valp: Where the count is written.

    Returns:
        0 on success, -1 with `errno` saying why.

    Notes:
        The wrapper has been in the C library since 2.2.5, and
        the answer is a reading the caller cannot build a
        decision on: between the ask and the use, another
        thread may take or give, and the standard says the
        value is right when it is written and says nothing
        about when it is read. A caller that means to act on
        the count acts with `sem_trywait`, whose answer comes
        with the count taken, or does not.
    """
    return external_call["sem_getvalue", Int32, c_ptr[c_int], c_ptr[Int32]](
        sem, valp
    )


def pthread_getcpuclockid(thread: pthread_t, clockid: c_ptr[c_int]) -> c_int:
    """POSIX <pthread.h> function `pthread_getcpuclockid`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_getcpuclockid.3.html

    Description:
        The clock that counts the processor time one thread has
        used: the number of the clock is written where it is
        pointed at, and a clock asked with it answers with the
        time the thread -- and not the whole of the process it
        stands in -- has spent on a processor.

    Args:
        thread: The thread whose clock is asked for.
        clockid: Where the number of the clock is written.

    Returns:
        0 on success, -1 with `errno` saying why on a failure.

    Notes:
        The wrapper has been in the C library since 2.2.5, and
        it is POSIX rather than part of the C library's own
        ground: `clock_getcpuclockid` names a clock for a whole
        process, and this one names a clock for one thread
        inside it -- the two clocks of one process, the whole
        and the part, move by the same rule and are told apart
        by their numbers, and a thread that waits while its
        siblings work is a thread whose clock does not move.
        The number is not one of the names the clocks are
        known by, and the reading of it is had with the
        `clock_gettime` that takes any clock.
    """
    return external_call[
        "pthread_getcpuclockid", c_int, pthread_t, c_ptr[c_int]
    ](thread, clockid)


# A `pthread_spinlock_t` from `<pthread.h>`: the storage a spin
# lock is held in. glibc's is 4 bytes and Darwin's is also 4, and
# the calls all take it by pointer, so libc only ever writes into
# it, and the member is not exposed: what the kernel or the C
# library keeps in it is not a thing a binding says.
struct pthread_spinlock_t(TrivialRegisterPassable):
    """An opaque `pthread_spinlock_t` from `<pthread.h>`.

    glibc's and Darwin's are both 4 bytes, so this holds what
    either writes. Every call takes it by pointer, so libc only
    ever writes into it, and the member is not exposed: a binding
    cannot say what one is without knowing which layout it is
    looking at.

    Zeroing one is not initialising it. `pthread_spin_init` is
    what makes one into a lock, and `pthread_spin_destroy` is
    what gives the storage back.
    """

    var _opaque: UInt32

    def __init__(out self):
        self._opaque = 0


def pthread_spin_init(lock: c_ptr[pthread_spinlock_t], pshared: Int32) -> Int32:
    """C library <pthread.h> function `pthread_spin_init`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_spin_init.3.html

    Description:
        Makes `lock` into a spin lock: the caller spins rather
        than sleeps when the lock is held, which is the speed of
        the lock where the wait is short and the cost of it where
        the wait is not.

    Args:
        lock: The storage, which `pthread_spin_destroy` gives back.
        pshared: The word for whether the lock can be shared
            between processes -- `PTHREAD_PROCESS_PRIVATE` is the
            nothing of it.

    Returns:
        0 on success.

    Notes:
        The wrapper has been in the C library since 2.2.5. What
        the word asks is the reach of the lock: a lock shared
        with other processes is a lock the kernel has a say in,
        and a private one is a lock the process spins on alone.
        The kernel does not check the word here: a number that
        is neither the private one nor the shared one is taken
        as the private one, and the lock is made all the same.
    """
    return external_call[
        "pthread_spin_init", Int32, c_ptr[pthread_spinlock_t], Int32
    ](lock, pshared)


def pthread_spin_destroy(lock: c_ptr[pthread_spinlock_t]) -> Int32:
    """C library <pthread.h> function `pthread_spin_destroy`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_spin_init.3.html

    Description:
        Gives back the storage `pthread_spin_init` made into a
        lock. A lock that is held is not a lock this ends.

    Args:
        lock: The lock, whose storage is given back.

    Returns:
        0 on success.

    Notes:
        The wrapper has been in the C library since 2.2.5. What
        is given back is the storage and not the holding: a
        caller that destroys a lock while it is held is a caller
        whose next ask of the storage is not about anything.
    """
    return external_call[
        "pthread_spin_destroy", Int32, c_ptr[pthread_spinlock_t]
    ](lock)


def pthread_spin_lock(lock: c_ptr[pthread_spinlock_t]) -> Int32:
    """C library <pthread.h> function `pthread_spin_lock`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_spin_lock.3.html

    Description:
        Takes the lock, spinning until it is free: the ask does
        not sleep and does not come back with anything but the
        lock in hand.

    Args:
        lock: The lock.

    Returns:
        0 on success.

    Notes:
        The wrapper has been in the C library since 2.2.5, and
        the asking again of a caller who holds it is not
        answered here at all: a spin lock is not one a thread
        can take twice, and the ask of a thread that holds it
        is an ask that spins forever. What the lock is for is
        the wait the caller knows is short.
    """
    return external_call["pthread_spin_lock", Int32, c_ptr[pthread_spinlock_t]](
        lock
    )


def pthread_spin_trylock(lock: c_ptr[pthread_spinlock_t]) -> Int32:
    """C library <pthread.h> function `pthread_spin_trylock`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_spin_lock.3.html

    Description:
        Takes the lock only if it is free: the ask comes back at
        once either way, with the lock in hand or with the word
        that somebody else holds it.

    Args:
        lock: The lock.

    Returns:
        0 when the lock is taken, `EBUSY` where somebody else
        holds it.

    Notes:
        The wrapper has been in the C library since 2.2.5, and
        it is the spin lock's whole manners: where `pthread_spin_lock`
        spins until the lock is free, this one looks once and
        says so, which is what a caller asks for when the
        waiting is not part of the plan.
    """
    return external_call[
        "pthread_spin_trylock", Int32, c_ptr[pthread_spinlock_t]
    ](lock)


def pthread_spin_unlock(lock: c_ptr[pthread_spinlock_t]) -> Int32:
    """C library <pthread.h> function `pthread_spin_unlock`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_spin_lock.3.html

    Description:
        Gives the lock up: the next ask that comes for it is the
        next one that takes it.

    Args:
        lock: The lock.

    Returns:
        0 on success.

    Notes:
        The wrapper has been in the C library since 2.2.5. What
        is given up is the holding, and the caller that unlocks
        a lock it does not hold is a caller whose answer is not
        about anything -- the lock is a thread's own word about
        what it has, and the giving up is the same word said
        the other way.
    """
    return external_call[
        "pthread_spin_unlock", Int32, c_ptr[pthread_spinlock_t]
    ](lock)


def pthread_attr_setaffinity_np(
    attr: c_ptr[pthread_attr_t], cpusetsize: c_size_t, cpuset: c_ptr[Int32]
) -> Int32:
    """C library <pthread.h> function `pthread_attr_setaffinity_np`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_attr_setaffinity_np.3.html

    Prototype:
        int pthread_attr_setaffinity_np(pthread_attr_t *attr,
                                        size_t cpusetsize,
                                        const cpu_set_t *cpuset)

    Description:
        Says which processors a thread made from `attr` may run on.

    Args:
        attr: The attributes.
        cpusetsize: How many bytes are behind `cpuset`, which is what
            tells the call how much of the mask to read.
        cpuset: The mask, or a null pointer to clear it back to every
            processor. It is `c_ptr[Int32]` rather than a `cpu_set_t`,
            there being no `CPU_*` macros here to build one with: a CPU
            is in the set when its bit is set, CPU 0 being bit 0 of the
            first word.

    Returns:
        0 on success, or the error number on failure.

    Notes:
        Passing a null `cpuset` clears a mask back to every bit set,
        which is how glibc says the whole machine. Darwin's libSystem
        declares no affinity calls and has no symbol for this one.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "pthread_attr_setaffinity_np",
            Int32,
            c_ptr[pthread_attr_t],
            c_size_t,
            c_ptr[Int32],
        ](attr, cpusetsize, cpuset)
    else:
        return Int32(-1)


def pthread_attr_getaffinity_np(
    attr: c_ptr[pthread_attr_t], cpusetsize: c_size_t, cpuset: c_ptr[Int32]
) -> Int32:
    """C library <pthread.h> function `pthread_attr_getaffinity_np`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_attr_setaffinity_np.3.html

    Prototype:
        int pthread_attr_getaffinity_np(const pthread_attr_t *attr,
                                        size_t cpusetsize,
                                        cpu_set_t *cpuset)

    Description:
        Writes into `cpuset` the processors a thread made from `attr`
        may run on.

    Args:
        attr: The attributes.
        cpusetsize: How many bytes are behind `cpuset`.
        cpuset: Where the mask is written, as `c_ptr[Int32]` rather
            than a `cpu_set_t`: there are no `CPU_*` macros here, so a
            CPU is in the set when its bit is set, CPU 0 being bit 0
            of the first word.

    Returns:
        0 on success, or the error number on failure.

    Notes:
        A fresh attribute object answers with every bit set, which is
        how glibc says the whole machine, and one set on the object is
        read back as it was given. Darwin's libSystem declares no
        affinity calls and has no symbol for this one.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "pthread_attr_getaffinity_np",
            Int32,
            c_ptr[pthread_attr_t],
            c_size_t,
            c_ptr[Int32],
        ](attr, cpusetsize, cpuset)
    else:
        return Int32(-1)


def pthread_setaffinity_np(
    thread: pthread_t, cpusetsize: c_size_t, cpuset: c_ptr[Int32]
) -> Int32:
    """C library <pthread.h> function `pthread_setaffinity_np`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_setaffinity_np.3.html

    Prototype:
        int pthread_setaffinity_np(pthread_t thread, size_t cpusetsize,
                                   const cpu_set_t *cpuset)

    Description:
        Says which processors `thread` may run on.

    Args:
        thread: The thread to restrict.
        cpusetsize: How many bytes are behind `cpuset`.
        cpuset: The mask, which must name at least one processor the
            system may run on. It is `c_ptr[Int32]` rather than a
            `cpu_set_t`, there being no `CPU_*` macros here to build
            one with: a CPU is in the set when its bit is set, CPU 0
            being bit 0 of the first word.

    Returns:
        0 on success, `EINVAL` where the mask names no processor, or
        another error number.

    Notes:
        Darwin's libSystem declares no affinity calls and has no
        symbol for this one.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "pthread_setaffinity_np",
            Int32,
            pthread_t,
            c_size_t,
            c_ptr[Int32],
        ](thread, cpusetsize, cpuset)
    else:
        return Int32(-1)


def pthread_getaffinity_np(
    thread: pthread_t, cpusetsize: c_size_t, cpuset: c_ptr[Int32]
) -> Int32:
    """C library <pthread.h> function `pthread_getaffinity_np`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_setaffinity_np.3.html

    Prototype:
        int pthread_getaffinity_np(pthread_t thread, size_t cpusetsize,
                                   cpu_set_t *cpuset)

    Description:
        Writes into `cpuset` the processors `thread` may run on.

    Args:
        thread: The thread to ask about.
        cpusetsize: How many bytes are behind `cpuset`, which must be
            enough for the mask the call writes.
        cpuset: Where the mask is written, as `c_ptr[Int32]` rather
            than a `cpu_set_t`: there are no `CPU_*` macros here to
            build or read one with, so a CPU is in the set when its
            bit is set, CPU 0 being bit 0 of the first word.

    Returns:
        0 on success, `EINVAL` where `cpusetsize` is too small for the
        mask, or another error number.

    Notes:
        What the call writes is what `sched_getaffinity` writes for the
        same thread. A buffer too small for the mask is refused with
        `EINVAL` rather than written into half way. Darwin's libSystem
        declares no affinity calls and has no symbol for this one.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "pthread_getaffinity_np",
            Int32,
            pthread_t,
            c_size_t,
            c_ptr[Int32],
        ](thread, cpusetsize, cpuset)
    else:
        return Int32(-1)


def pthread_attr_setsigmask_np(
    attr: c_ptr[pthread_attr_t], sigmask: c_ptr[UInt8]
) -> Int32:
    """C library <pthread.h> function `pthread_attr_setsigmask_np`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_attr_getsigmask_np.3.html

    Prototype:
        int pthread_attr_setsigmask_np(pthread_attr_t *attr,
                                       const sigset_t *sigmask)

    Description:
        Says what signal mask a thread made from `attr` is to start
        with.

    Args:
        attr: The attributes.
        sigmask: A block of bytes big enough for `sigset_t` and
            filled by `sigemptyset` / `sigaddset`, or a null pointer
            to clear the signal mask attribute. `sigset_t` is not
            laid out here, so the set is kept as bytes.

    Returns:
        0 on success, `ENOMEM` where the set could not be kept, or
        another error number.

    Notes:
        A thread made with these attributes begins with the mask that
        was set. Since glibc 2.32; Darwin's libSystem has no symbol
        for this call.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "pthread_attr_setsigmask_np",
            Int32,
            c_ptr[pthread_attr_t],
            c_ptr[UInt8],
        ](attr, sigmask)
    else:
        return Int32(-1)


def pthread_attr_getsigmask_np(
    attr: c_ptr[pthread_attr_t], sigmask: c_ptr[UInt8]
) -> Int32:
    """C library <pthread.h> function `pthread_attr_getsigmask_np`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_attr_getsigmask_np.3.html

    Prototype:
        int pthread_attr_getsigmask_np(const pthread_attr_t *attr,
                                       sigset_t *sigmask)

    Description:
        Reads the signal mask kept in `attr`, if one was set there.

    Args:
        attr: The attributes.
        sigmask: Where the mask is written as bytes, big enough for
            `sigset_t` and to be filled with `sigemptyset` and
            `sigaddset`; `sigset_t` is not laid out here.

    Returns:
        0 where a mask was written, `PTHREAD_ATTR_NO_SIGMASK_NP` (-1)
        where the attribute holds no mask of its own.

    Notes:
        An attribute object from `pthread_attr_init` holds no signal
        mask, so this answers `PTHREAD_ATTR_NO_SIGMASK_NP` until
        `pthread_attr_setsigmask_np` has been given one, and answers
        it again after a null pointer clears one. Since glibc 2.32;
        Darwin's libSystem has no symbol for this call.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "pthread_attr_getsigmask_np",
            Int32,
            c_ptr[pthread_attr_t],
            c_ptr[UInt8],
        ](attr, sigmask)
    else:
        return Int32(-1)


def pthread_getattr_np(thread: pthread_t, attr: c_ptr[pthread_attr_t]) -> Int32:
    """C library <pthread.h> function `pthread_getattr_np`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_getattr_np.3.html

    Prototype:
        int pthread_getattr_np(pthread_t thread, pthread_attr_t *attr)

    Description:
        Fills an uninitialized attribute object with the attributes of
        an already running thread.

    Args:
        thread: The thread to ask about.
        attr: Uninitialized storage for the attributes, to be given
            to `pthread_attr_destroy` when done.

    Returns:
        0 on success, or the error number on failure.

    Notes:
        `attr` has to be uninitialized: this call sets it up rather
        than writing into one from `pthread_attr_init`. On glibc the
        object filled in here does not carry the thread's signal
        mask, so `pthread_attr_getsigmask_np` on it answers
        `PTHREAD_ATTR_NO_SIGMASK_NP`; `pthread_sigmask` with a null
        set is how a thread's current mask is read. Darwin's
        libSystem has no symbol for this call.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "pthread_getattr_np", Int32, pthread_t, c_ptr[pthread_attr_t]
        ](thread, attr)
    else:
        return Int32(-1)


def pthread_setconcurrency(level: Int32) -> Int32:
    """C library <pthread.h> function `pthread_setconcurrency`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_setconcurrency.3.html

    Prototype:
        int pthread_setconcurrency(int level)

    Description:
        Hints how many threads the implementation should keep ready
        to run simultaneously.

    Args:
        level: The desired level of concurrency, or 0 to leave the
            choice to the implementation.

    Returns:
        0 on success, `EINVAL` if `level` is negative.

    Notes:
        On glibc this is a no-op: it accepts any nonnegative level
        and changes nothing. Darwin declares the same call.
    """
    return external_call["pthread_setconcurrency", Int32, Int32](level)


def pthread_getconcurrency() -> Int32:
    """C library <pthread.h> function `pthread_getconcurrency`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_getconcurrency.3.html

    Prototype:
        int pthread_getconcurrency(void)

    Description:
        Reads the level of concurrency previously set by
        `pthread_setconcurrency`.

    Returns:
        The current concurrency level, or 0 if none was set.

    Notes:
        On glibc the concurrency level is a no-op, so this always
        answers 0. Darwin declares the same call.
    """
    return external_call["pthread_getconcurrency", Int32]()


def pthread_setattr_default_np(attr: c_ptr[pthread_attr_t]) -> Int32:
    """C library <pthread.h> function `pthread_setattr_default_np`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_getattr_default_np.3.html

    Prototype:
        int pthread_setattr_default_np(const pthread_attr_t *attr)

    Description:
        Makes `attr` the default attributes used by `pthread_create`
        when it is given a null attribute pointer.

    Args:
        attr: The attributes to make the process default; glibc
            dereferences this pointer, so a null pointer is not
            allowed.

    Returns:
        0 on success, or an error number.

    Notes:
        A copy is kept, so `attr` may be destroyed afterwards; the
        change lasts until another call replaces it. Since glibc
        2.34; Darwin's libSystem has no symbol for this call.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "pthread_setattr_default_np", Int32, c_ptr[pthread_attr_t]
        ](attr)
    else:
        return Int32(-1)


def pthread_getattr_default_np(attr: c_ptr[pthread_attr_t]) -> Int32:
    """C library <pthread.h> function `pthread_getattr_default_np`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_getattr_default_np.3.html

    Prototype:
        int pthread_getattr_default_np(pthread_attr_t *attr)

    Description:
        Copies the default attributes used by `pthread_create` into
        `attr`.

    Args:
        attr: Uninitialized storage for the attributes, to be given
            to `pthread_attr_destroy` when done.

    Returns:
        0 on success, or an error number.

    Notes:
        Since glibc 2.34; Darwin's libSystem has no symbol for this
        call.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "pthread_getattr_default_np", Int32, c_ptr[pthread_attr_t]
        ](attr)
    else:
        return Int32(-1)


def pthread_getname_np(
    thread: pthread_t, name: c_ptr[UInt8], length: c_size_t
) -> c_int:
    """POSIX <pthread.h> function `pthread_getname_np`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_setname_np.3.html

    Description:
        The name one thread goes by: a thread is named when it
        is made, by the name the process that made it goes by,
        and a caller names it again with the ask that names one
        -- the name is had here where it is pointed at, as long
        as the storage given is long enough to hold it and the
        nothing that ends it.

    Args:
        thread: The thread whose name is asked for.
        name: Where the name is written, ended with nothing.
        length: The length of the storage, which the call
            counts against the name and its ending.

    Returns:
        0 on success, or the number of an error -- `ERANGE` for
        storage too short to hold the name -- said by the return
        and not by `errno`.

    Notes:
        The wrapper has been in the C library since 2.2.5. What
        the name is for is the naming a debugger or a `top` sees:
        it is the thread's own word about what it is, and the
        asking of it is not the asking of the process it stands
        in -- the process and the thread that stands for it
        answer the same name until the thread is named again.
        The name the kernel keeps is short -- sixteen bytes
        counting the ending -- and storage too short for that
        much is refused with `ERANGE`, the refusal said by the
        return and not by `errno`, which is what keeps the
        `pthread_*_np` calls apart from the ones that say it the
        other way.
    """
    return external_call[
        "pthread_getname_np", c_int, pthread_t, c_ptr[UInt8], c_size_t
    ](thread, name, length)


def pthread_setname_np(thread: pthread_t, name: c_ptr[UInt8]) -> c_int:
    """POSIX <pthread.h> function `pthread_setname_np`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_setname_np.3.html

    Description:
        Names one thread again: the name the kernel keeps is
        short -- sixteen bytes counting the ending -- and a name
        longer than that is refused.

    Args:
        thread: The thread to be named again.
        name: The name, ended with nothing, at most fifteen of
            what comes before the ending.

    Returns:
        0 on success, or the number of an error -- `ERANGE` for
        a name longer than the kernel keeps -- said by the
        return and not by `errno`.

    Notes:
        The wrapper has been in the C library since 2.2.5, and
        it is POSIX's own naming rather than part of the C
        library's own ground. What the name is for is the
        seeing: a thread named again is a thread a debugger and
        a `top` call by, and the naming is had by the thread
        that asks of its own name as well as by a thread that
        asks of another's. Darwin's libSystem has a call of the
        same name that takes only the name -- the naming of the
        thread that asks and no other -- so this one is asked
        where the kernel takes the thread as well, and the
        test says so where it is had.
    """
    return external_call["pthread_setname_np", c_int, pthread_t, c_ptr[UInt8]](
        thread, name
    )


# What a thread that waits on a barrier is answered when the last
# thread arrives: one of them is told it is the one that let the
# others through, and that one is this number.
comptime PTHREAD_BARRIER_SERIAL_THREAD: Int32 = -1


struct pthread_barrier_t:
    """An opaque `pthread_barrier_t` from `<pthread.h>`.

    glibc's is 32 bytes. Every call takes it by pointer, so libc
    only ever writes into it, and the members are not exposed.
    Zeroing one is not initialising it.
    """

    var _opaque: Array[UInt64, 4]

    def __init__(out self):
        """Zeroes the object. `pthread_barrier_init` is what makes it
        usable.
        """
        self._opaque = Array[UInt64, 4](fill=0)


struct pthread_barrierattr_t:
    """An opaque `pthread_barrierattr_t` from `<pthread.h>`.

    glibc's is 4 bytes, and this holds two words for the same
    reason the other attribute objects do: every call takes it by
    pointer and the members are not exposed.
    """

    var _opaque: Array[UInt64, 2]

    def __init__(out self):
        """Zeroes the object. `pthread_barrierattr_init` is what makes
        it usable.
        """
        self._opaque = Array[UInt64, 2](fill=0)


def pthread_barrier_init(
    barrier: c_ptr[pthread_barrier_t],
    attr: c_ptr[pthread_barrierattr_t],
    count: c_uint,
) -> Int32:
    """C library <pthread.h> function `pthread_barrier_init`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_barrier_init.3.html

    Description:
        Makes `barrier` a place where `count` threads wait until all
        of them have arrived.

    Args:
        barrier: The storage the barrier is made in.
        attr: The attributes to make it with, or null for the usual
            ones.
        count: How many threads arrive before they all go on.

    Returns:
        0 on success, or the number of an error.

    Notes:
        Darwin's libSystem has no symbols for the barrier family.
    """
    return external_call[
        "pthread_barrier_init",
        Int32,
        c_ptr[pthread_barrier_t],
        c_ptr[pthread_barrierattr_t],
        c_uint,
    ](barrier, attr, count)


def pthread_barrier_destroy(barrier: c_ptr[pthread_barrier_t]) -> Int32:
    """C library <pthread.h> function `pthread_barrier_destroy`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_barrier_destroy.3.html

    Description:
        Gives back the storage `pthread_barrier_init` made into a
        barrier. No thread may be waiting on it when this is asked.

    Args:
        barrier: The barrier whose storage is given back.

    Returns:
        0 on success, or the number of an error.

    Notes:
        Darwin's libSystem has no symbols for the barrier family.
    """
    return external_call[
        "pthread_barrier_destroy", Int32, c_ptr[pthread_barrier_t]
    ](barrier)


def pthread_barrier_wait(barrier: c_ptr[pthread_barrier_t]) -> Int32:
    """C library <pthread.h> function `pthread_barrier_wait`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_barrier_wait.3.html

    Description:
        Stands at the barrier until as many threads have arrived as
        it was made for, then goes on. One of the threads is told it
        is the one that let the others through, with
        `PTHREAD_BARRIER_SERIAL_THREAD`.

    Args:
        barrier: The barrier to stand at.

    Returns:
        0 or `PTHREAD_BARRIER_SERIAL_THREAD` on success, or the
        number of an error.

    Notes:
        Darwin's libSystem has no symbols for the barrier family.
    """
    return external_call[
        "pthread_barrier_wait", Int32, c_ptr[pthread_barrier_t]
    ](barrier)


def pthread_barrierattr_init(attr: c_ptr[pthread_barrierattr_t]) -> Int32:
    """C library <pthread.h> function `pthread_barrierattr_init`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_barrierattr_init.3.html

    Description:
        Makes `attr` an attribute object for a barrier, with the
        usual settings.

    Args:
        attr: The attribute object to be initialized.

    Returns:
        0 on success, or the number of an error.

    Notes:
        Darwin's libSystem has no symbols for the barrier family.
    """
    return external_call[
        "pthread_barrierattr_init", Int32, c_ptr[pthread_barrierattr_t]
    ](attr)


def pthread_barrierattr_destroy(attr: c_ptr[pthread_barrierattr_t]) -> Int32:
    """C library <pthread.h> function `pthread_barrierattr_destroy`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_barrierattr_destroy.3.html

    Description:
        Gives back the attribute object made by
        `pthread_barrierattr_init`.

    Args:
        attr: The attribute object to be destroyed.

    Returns:
        0 on success, or the number of an error.

    Notes:
        Darwin's libSystem has no symbols for the barrier family.
    """
    return external_call[
        "pthread_barrierattr_destroy", Int32, c_ptr[pthread_barrierattr_t]
    ](attr)


def pthread_barrierattr_getpshared(
    attr: c_ptr[pthread_barrierattr_t], pshared: c_ptr[Int32]
) -> Int32:
    """C library <pthread.h> function `pthread_barrierattr_getpshared`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_barrierattr_getpshared.3.html

    Description:
        Writes through `pshared` whether a barrier made from this
        attribute object can be shared between processes.

    Args:
        attr: The attribute object to be queried.
        pshared: Where the setting is written.

    Returns:
        0 on success, or the number of an error.

    Notes:
        Darwin's libSystem has no symbols for the barrier family.
    """
    return external_call[
        "pthread_barrierattr_getpshared",
        Int32,
        c_ptr[pthread_barrierattr_t],
        c_ptr[Int32],
    ](attr, pshared)


def pthread_barrierattr_setpshared(
    attr: c_ptr[pthread_barrierattr_t], pshared: Int32
) -> Int32:
    """C library <pthread.h> function `pthread_barrierattr_setpshared`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_barrierattr_setpshared.3.html

    Description:
        Sets whether a barrier made from this attribute object can
        be shared between processes.

    Args:
        attr: The attribute object to be set.
        pshared: `PTHREAD_PROCESS_SHARED` or
            `PTHREAD_PROCESS_PRIVATE`.

    Returns:
        0 on success, or the number of an error.

    Notes:
        Darwin's libSystem has no symbols for the barrier family.
    """
    return external_call[
        "pthread_barrierattr_setpshared",
        Int32,
        c_ptr[pthread_barrierattr_t],
        Int32,
    ](attr, pshared)


struct pthread_once_t:
    """An opaque `pthread_once_t` from `<pthread.h>`.

    glibc's is a four-byte int whose `PTHREAD_ONCE_INIT` is zero.
    Darwin's is sixteen bytes -- a signature word, then the once word
    -- whose `PTHREAD_ONCE_INIT` starts at `0x30B1BCBA`. Building one
    with `pthread_once_t()` gives the bytes the platform's
    `PTHREAD_ONCE_INIT` gives, so it is ready for `pthread_once`
    without an initialiser call; storage zeroed any other way is not
    Darwin's `PTHREAD_ONCE_INIT`.
    """

    var _opaque: Array[UInt64, 2]

    def __init__(out self):
        """Builds one as `PTHREAD_ONCE_INIT` builds it."""
        self._opaque = Array[UInt64, 2](fill=0)
        comptime if CompilationTarget.is_macos():
            self._opaque[0] = 0x30B1BCBA


def pthread_once(
    once_control: c_ptr[pthread_once_t], init_routine: def() thin -> None
) -> Int32:
    """C library <pthread.h> function `pthread_once`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_once.3.html

    Prototype:
        int pthread_once(pthread_once_t *once_control, void (*init_routine)(void))

    Description:
        Calls `init_routine` the first time it is given a particular
        once control, and never calls it again for that control, so
        whoever asks first does the initialising and the others find
        it already done.

    Args:
        once_control: A once control built by `pthread_once_t()`,
            which carries the platform's starting bytes.
        init_routine: The function to call once, taking nothing and
            answering nothing.

    Returns:
        0 on success; POSIX says this call does not return an error
        number.

    Notes:
        A thread asking with a control whose initialiser another
        thread is still running waits for that initialiser to finish
        rather than running it again. On glibc the control is a
        single int, and on Darwin it is a signature word beside the
        once word; building it with `pthread_once_t()` is what gets
        the platform's own starting bytes right.
    """
    return external_call[
        "pthread_once", Int32, c_ptr[pthread_once_t], def() thin -> None
    ](once_control, init_routine)


def pthread_setschedprio(thread: pthread_t, prio: Int32) -> Int32:
    """C library <pthread.h> function `pthread_setschedprio`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_setschedprio.3.html

    Prototype:
        int pthread_setschedprio(pthread_t thread, int prio)

    Description:
        Gives one thread a new scheduling priority without naming or
        changing the scheduling policy it runs under.

    Args:
        thread: The thread whose priority is set, which is
            `pthread_self()` for the asking one.
        prio: The new priority, which has to be one the thread's
            policy allows.

    Returns:
        0 on success, or an error number -- `EINVAL` for a priority
        the policy does not allow -- said by the return and not by
        `errno`.

    Notes:
        Unlike `pthread_setschedparam`, no policy is passed and none
        is changed. The wrapper has been in the C library since
        2.3.4; Darwin's libSystem has no symbol for this call.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["pthread_setschedprio", Int32, pthread_t, Int32](
            thread, prio
        )
    else:
        return Int32(-1)


def pthread_sigqueue(thread: pthread_t, sig: Int32, value: Int64) -> Int32:
    """C library <signal.h> function `pthread_sigqueue`.

    Reference:
        https://man7.org/linux/man-pages/man3/pthread_sigqueue.3.html

    Prototype:
        int pthread_sigqueue(pthread_t thread, int sig,
                             const union sigval value)

    Description:
        Queues one signal with an eight-byte value to one thread, as
        `sigqueue` does for a process and `pthread_kill` does without
        a value. The signal is taken with `sigwaitinfo` or a handler
        that takes the signal's information, and the value rides with
        it.

    Args:
        thread: The thread to send it to, which is `pthread_self()`
            for the asking one.
        sig: The signal to send; it has to be one that exists.
        value: The value to carry, the eight bytes of `union sigval`
            as `sigqueue` takes them.

    Returns:
        0 on success, or an error number -- `EINVAL` for a signal
        that does not exist -- said by the return and not by `errno`.

    Notes:
        Since glibc 2.11, GNU's own; Darwin's libSystem has no symbol
        for this call. The signal is queued, so it is taken once and
        only once; a thread blocking it finds it with `sigwaitinfo`
        rather than a handler.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "pthread_sigqueue", Int32, pthread_t, Int32, Int64
        ](thread, sig, value)
    else:
        return Int32(-1)
