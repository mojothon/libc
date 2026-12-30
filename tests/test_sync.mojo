"""Tests for the `libc.pthread` condition and read-write lock bindings.

Two more ways to wait, and the attributes that go with them. As with
the mutex tests, nothing here starts a thread — `pthread_create` wants
a function pointer, which is the one thing a Mojo binding cannot make
— so what is exercised is the part that does not need a second
thread: making each object, using it where using it does not wait,
and giving it back.

Nothing here starts a thread, and one call does not need a thread to
be woken by: `pthread_cond_wait` waits until somebody signals the
condition, and a condition variable and the lock beside it can live in
a page both a process and its child see (`PTHREAD_PROCESS_SHARED`).
The child is that second waiter's other half — it takes the lock,
signals, and lets go. `pthread_cond_timedwait` is the same call with a
time on it, and a time already past comes straight back.
"""
from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget, size_of
from std.testing import assert_equal, assert_true

from libc.constant import (
    EBUSY,
    EDEADLK,
    EINVAL,
    EOWNERDEAD,
    ETIMEDOUT,
    MAP_ANONYMOUS,
    MAP_SHARED,
    PROT_READ,
    PROT_WRITE,
    c_int,
    c_long,
    c_ptr,
    c_void,
)
from libc.pthread import (
    PTHREAD_MUTEX_ROBUST,
    PTHREAD_MUTEX_STALLED,
    PTHREAD_PROCESS_PRIVATE,
    PTHREAD_PROCESS_SHARED,
    PTHREAD_RWLOCK_DEFAULT_NP,
    PTHREAD_RWLOCK_PREFER_READER_NP,
    PTHREAD_RWLOCK_PREFER_WRITER_NONRECURSIVE_NP,
    PTHREAD_RWLOCK_PREFER_WRITER_NP,
    pthread_attr_t,
    pthread_cond_broadcast,
    pthread_cond_clockwait,
    pthread_cond_destroy,
    pthread_cond_init,
    pthread_cond_signal,
    pthread_cond_t,
    pthread_cond_timedwait,
    pthread_cond_wait,
    pthread_condattr_destroy,
    pthread_condattr_getclock,
    pthread_condattr_getpshared,
    pthread_condattr_init,
    pthread_condattr_setclock,
    pthread_condattr_setpshared,
    pthread_condattr_t,
    pthread_create,
    pthread_join,
    pthread_mutex_clocklock,
    pthread_mutex_consistent,
    pthread_mutex_consistent_np,
    pthread_mutex_destroy,
    pthread_mutex_init,
    pthread_mutex_timedlock,
    pthread_mutex_lock,
    pthread_mutex_t,
    pthread_mutex_unlock,
    pthread_mutexattr_destroy,
    pthread_mutexattr_getrobust,
    pthread_mutexattr_getrobust_np,
    pthread_mutexattr_init,
    pthread_mutexattr_setpshared,
    pthread_mutexattr_setrobust,
    pthread_mutexattr_setrobust_np,
    pthread_mutexattr_t,
    pthread_rwlock_clockrdlock,
    pthread_rwlock_clockwrlock,
    pthread_rwlock_destroy,
    pthread_rwlock_init,
    pthread_rwlock_rdlock,
    pthread_rwlock_t,
    pthread_rwlock_timedrdlock,
    pthread_rwlock_timedwrlock,
    pthread_rwlock_tryrdlock,
    pthread_rwlock_trywrlock,
    pthread_rwlock_unlock,
    pthread_rwlock_wrlock,
    pthread_rwlockattr_destroy,
    pthread_rwlockattr_getkind_np,
    pthread_rwlockattr_getpshared,
    pthread_rwlockattr_init,
    pthread_rwlockattr_setkind_np,
    pthread_rwlockattr_setpshared,
    pthread_rwlockattr_t,
    pthread_t,
)
from libc.stdlib import exit
from libc.sys.mman import mmap, munmap
from libc.signal import SIGKILL, kill
from libc.sys.wait import WIFEXITED, WEXITSTATUS, WNOHANG, waitpid
from libc.time import CLOCK_MONOTONIC, CLOCK_REALTIME, clock_gettime, timespec
from libc.unistd import fork, usleep
from libc.utils import null_ptr


def _a_cond_attribute() raises -> c_ptr[pthread_condattr_t]:
    """One initialised, default set of condition attributes."""
    var attr = unsafe_alloc[pthread_condattr_t](1)
    attr.unsafe_offset(0)[] = pthread_condattr_t()
    assert_equal(pthread_condattr_init(attr), 0, "attributes initialise")
    return attr


def _a_condition() raises -> c_ptr[pthread_cond_t]:
    """One condition variable, made with no attributes."""
    var cond = unsafe_alloc[pthread_cond_t](1)
    cond.unsafe_offset(0)[] = pthread_cond_t()
    assert_equal(
        pthread_cond_init(cond, null_ptr[pthread_condattr_t]()),
        0,
        "the condition initialises",
    )
    return cond


def _a_locked_mutex() raises -> c_ptr[pthread_mutex_t]:
    """One initialised mutex, which this caller holds."""
    var mutex = unsafe_alloc[pthread_mutex_t](1)
    mutex.unsafe_offset(0)[] = pthread_mutex_t()
    assert_equal(
        pthread_mutex_init(mutex, null_ptr[pthread_mutexattr_t]()),
        0,
        "the mutex initialises",
    )
    assert_equal(pthread_mutex_lock(mutex), 0, "and this caller takes it")
    return mutex


def test_a_condition_makes_and_goes_away() raises:
    """`pthread_cond_init` with no attributes, then
    `pthread_cond_destroy`.
    """
    var cond = _a_condition()
    assert_equal(pthread_cond_destroy(cond), 0, "and it goes away")
    cond.unsafe_free()


def test_a_condition_can_be_made_from_attributes() raises:
    """`pthread_cond_init` given a set of attributes it was handed
    rather than nothing, which is the other way to call it.
    """
    var attr = _a_cond_attribute()
    var cond = unsafe_alloc[pthread_cond_t](1)
    cond.unsafe_offset(0)[] = pthread_cond_t()
    assert_equal(pthread_cond_init(cond, attr), 0, "it takes the attributes")
    assert_equal(pthread_cond_destroy(cond), 0, "and goes away")
    cond.unsafe_free()
    _ = pthread_condattr_destroy(attr)
    attr.unsafe_free()


def test_waking_nobody_is_not_an_error() raises:
    """`pthread_cond_signal` and `pthread_cond_broadcast` with no
    thread waiting.

    Both answer 0 having done nothing. That is not a quirk to work
    round but the ordinary case: a condition variable keeps no count
    of who is waiting, so signalling one is a no-op unless somebody
    happens to be there, and `pthread_cond_wait` is written in a loop
    for exactly that reason.
    """
    var cond = _a_condition()
    assert_equal(pthread_cond_signal(cond), 0, "waking nobody is not an error")
    assert_equal(pthread_cond_broadcast(cond), 0, "nor is waking everybody")
    assert_equal(pthread_cond_destroy(cond), 0, "and it goes away")
    cond.unsafe_free()


def test_waiting_for_a_time_that_has_gone() raises:
    """`pthread_cond_timedwait` given a time in the past.

    It comes straight back with `ETIMEDOUT`, having taken the mutex
    again — which is the part worth checking, since a caller that
    assumed otherwise would be holding no lock at all.

    This is the one waiting call here that is safe: it cannot hang,
    so it is the only one the test file makes.
    """
    var mutex = _a_locked_mutex()
    var cond = _a_condition()

    # A time that has already gone by.
    var when = unsafe_alloc[timespec](1)
    when.unsafe_offset(0)[] = timespec()
    assert_equal(clock_gettime(CLOCK_REALTIME, when), 0, "the time reads")
    when.unsafe_offset(0)[] = timespec(
        when.unsafe_offset(0)[].tv_sec - 1, when.unsafe_offset(0)[].tv_nsec
    )

    assert_equal(
        pthread_cond_timedwait(cond, mutex, when),
        Int32(ETIMEDOUT),
        "a time already past times out at once",
    )

    # The mutex came back. Holding it is what lets this be said.
    assert_equal(pthread_mutex_unlock(mutex), 0, "and the lock came back")

    when.unsafe_free()
    _ = pthread_cond_destroy(cond)
    cond.unsafe_free()
    _ = pthread_mutex_destroy(mutex)
    mutex.unsafe_free()


def test_the_condition_attributes_go_both_ways() raises:
    """`pthread_condattr_setpshared` to SHARED and back, with the
    default being PRIVATE.
    """
    var attr = _a_cond_attribute()
    var out = unsafe_alloc[Int32](1)

    assert_equal(pthread_condattr_getpshared(attr, out), 0, "it reads back")
    assert_equal(
        out.unsafe_offset(0)[],
        PTHREAD_PROCESS_PRIVATE,
        "and a new one is for one process",
    )

    assert_equal(
        pthread_condattr_setpshared(attr, PTHREAD_PROCESS_SHARED),
        0,
        "sharing across processes is allowed",
    )
    assert_equal(pthread_condattr_getpshared(attr, out), 0, "and reads back")
    assert_equal(out.unsafe_offset(0)[], PTHREAD_PROCESS_SHARED, "as shared")

    # `_init` puts the defaults back, which is what tells it from `_destroy`:
    # same signature, same answer of 0, and the object left as it was found.
    assert_equal(pthread_condattr_init(attr), 0, "init puts them back")
    assert_equal(pthread_condattr_getpshared(attr, out), 0)
    assert_equal(
        out.unsafe_offset(0)[], PTHREAD_PROCESS_PRIVATE, "for one process again"
    )

    out.unsafe_free()
    _ = pthread_condattr_destroy(attr)
    attr.unsafe_free()


def _the_condition_wait_exercise() raises:
    """`pthread_cond_wait` waits until the condition is signalled. The
    only thread here is this one, so the signaller is a child — and for
    the two to be waiting on the same condition they have to be looking
    at the same bytes, which a fork does not give them: it copies the
    page, and a copy of a condition variable is a different condition
    variable. So the lock and the condition are made in a page that is
    shared (`MAP_SHARED`) and made for sharing
    (`PTHREAD_PROCESS_SHARED`), and both sides address it.

    The order is what makes the wake-up impossible to miss rather than
    merely unlikely. This process takes the lock **before** the fork,
    and a condition variable is waited on with the lock held. The child
    therefore cannot get the lock until this process is inside
    `pthread_cond_wait`, where the lock is let go — so the signal
    cannot be sent to a condition nobody is waiting on yet, and no
    sleep is standing in for the ordering that guarantees it.

    What comes back is 0, and the lock is held again on the way out,
    which is checked by unlocking it. The child leaves with 0 after
    having said the same about its own three calls, so a child that
    never signalled is a red run and not a passing one.

    The waiting is done by the child, and this process reads the
    ending rather than trusting it. A binding pointed at a call that
    takes the condition apart instead of waking it -- `destroy` takes
    the same argument and answers 0 -- leaves a waiter waiting for
    himself, and a wait with no wake-up used to be covered by ten
    seconds of `alarm`; a signal a handler elsewhere keeps to itself
    leaves the run stopped answering rather than ended. So the child
    is watched: the one that stops answering is killed and said so,
    and the one that was woken says so by leaving of its own accord.
    """
    comptime PAGE = 4096
    comptime RW: Int32 = PROT_READ | PROT_WRITE
    comptime SHARED_ANON: Int32 = MAP_SHARED | MAP_ANONYMOUS

    var page = mmap(null_ptr[UInt8](), PAGE, RW, SHARED_ANON, -1, 0)
    assert_true(
        Int(UInt(page)) > 0, "there is a page the child will also be looking at"
    )
    var mutex = page.unsafe_bitcast[pthread_mutex_t]()
    var cond = page.unsafe_offset(128).unsafe_bitcast[pthread_cond_t]()
    mutex.unsafe_offset(0)[] = pthread_mutex_t()
    cond.unsafe_offset(0)[] = pthread_cond_t()

    var mutex_attr = unsafe_alloc[pthread_mutexattr_t](1)
    mutex_attr.unsafe_offset(0)[] = pthread_mutexattr_t()
    assert_equal(pthread_mutexattr_init(mutex_attr), 0, "the lock attributes")
    assert_equal(
        pthread_mutexattr_setpshared(mutex_attr, PTHREAD_PROCESS_SHARED),
        0,
        "for a lock two processes share",
    )
    assert_equal(pthread_mutex_init(mutex, mutex_attr), 0, "and the lock")

    var cond_attr = _a_cond_attribute()
    assert_equal(
        pthread_condattr_setpshared(cond_attr, PTHREAD_PROCESS_SHARED),
        0,
        "the condition is made for sharing too",
    )
    assert_equal(pthread_cond_init(cond, cond_attr), 0, "and it is made")

    # Taken before the fork, so the child's own attempt waits for the
    # one moment this process is inside the wait.
    assert_equal(pthread_mutex_lock(mutex), 0, "this process holds the lock")

    var child = fork()
    if child == 0:
        assert_equal(
            pthread_mutex_lock(mutex),
            0,
            "the child gets it when the wait starts",
        )
        assert_equal(pthread_cond_signal(cond), 0, "and signals the condition")
        assert_equal(pthread_mutex_unlock(mutex), 0, "then lets go of the lock")
        _ = exit(0)

    assert_true(child > 0, "there is a child to be woken by")
    assert_equal(
        pthread_cond_wait(cond, mutex),
        0,
        "the wait comes back when it is signalled",
    )
    assert_equal(pthread_mutex_unlock(mutex), 0, "holding the lock again")

    var status = unsafe_alloc[Int32](1)
    status.unsafe_offset(0)[] = 0
    assert_equal(waitpid(child, status, 0), child, "the child is waited for")
    assert_true(
        WIFEXITED(status.unsafe_load()), "and it left of its own accord"
    )
    assert_equal(
        Int(WEXITSTATUS(status.unsafe_load())),
        0,
        "having locked, signalled and unlocked",
    )
    status.unsafe_free()

    # The same question asked with `pthread_cond_broadcast`, which with one
    # waiter wakes exactly the one `_signal` wakes and is a different call
    # besides: same signature, same answer of 0. A child that destroyed the
    # condition instead of broadcasting leaves this process waiting, and
    # the deadline below is what turns that into a red run.
    assert_equal(pthread_mutex_lock(mutex), 0, "the lock is taken again")
    var second = fork()
    if second == 0:
        assert_equal(pthread_mutex_lock(mutex), 0, "the second child gets it")
        assert_equal(
            pthread_cond_broadcast(cond),
            0,
            "and wakes everybody who is waiting",
        )
        assert_equal(pthread_mutex_unlock(mutex), 0, "then lets go of the lock")
        _ = exit(0)

    assert_true(second > 0, "there is a second child to be woken by")
    # A time ten seconds out rather than `_wait`, and not the `alarm` the round
    # above uses: a signal that a handler elsewhere in the suite catches leaves
    # this waiting rather than ending it, and a wake-up that never comes should
    # be an `ETIMEDOUT` this file can read rather than a run that hangs.
    var when = unsafe_alloc[timespec](1)
    when.unsafe_offset(0)[] = timespec()
    assert_equal(clock_gettime(CLOCK_REALTIME, when), 0)
    when.unsafe_offset(0)[] = timespec(
        when.unsafe_offset(0)[].tv_sec + 10, when.unsafe_offset(0)[].tv_nsec
    )
    assert_equal(
        pthread_cond_timedwait(cond, mutex, when),
        0,
        "the wait comes back when everybody is woken",
    )
    when.unsafe_free()
    assert_equal(pthread_mutex_unlock(mutex), 0, "holding the lock again")

    var second_status = unsafe_alloc[Int32](1)
    second_status.unsafe_offset(0)[] = 0
    assert_equal(
        waitpid(second, second_status, 0),
        second,
        "the second child is waited for",
    )
    assert_true(
        WIFEXITED(second_status.unsafe_load()), "and it left of its own accord"
    )
    assert_equal(
        Int(WEXITSTATUS(second_status.unsafe_load())),
        0,
        "having locked, broadcast and unlocked",
    )
    second_status.unsafe_free()

    _ = pthread_cond_destroy(cond)
    _ = pthread_mutex_destroy(mutex)
    _ = pthread_condattr_destroy(cond_attr)
    _ = munmap(page, PAGE)
    cond_attr.unsafe_free()
    mutex_attr.unsafe_free()


def test_a_condition_wait_is_woken_by_the_process_that_holds_the_lock() raises:
    """The condition exercise, run where a stop answering can be
    harvested.

    The waiting, the lock and the fork that wakes it are as the
    exercise above describes. The whole round runs in a child of this
    one, because a binding pointed at a call that takes the condition
    apart instead of waking it -- `destroy` takes the same argument and
    answers 0 -- leaves the waiter waiting for himself, and a wait with
    no wake-up used to be covered by ten seconds of `alarm`; a signal a
    handler elsewhere keeps to itself leaves the run stopped answering
    rather than ended. Here the stop is survivable: the child that
    stops answering is killed and said so, and the one that was woken
    says so by leaving of its own accord.
    """
    var child = fork()
    if child == 0:
        _the_condition_wait_exercise()
        _ = exit(0)

    assert_true(child > 0, "there is a child to run the round in")
    watch_the_child(child, "the condition exercise")


def watch_the_child(pid: Int32, what: String) raises:
    """Waits four seconds for a forked child and reads its ending.

    The exercises this runs in the child are ones where a call that
    goes wrong does not answer wrongly but stops answering -- a lock
    that was destroyed being waited on does exactly that. In the child
    that is survivable; the parent kills it and says so, which turns a
    stop answering into something the suite can catch.

    Args:
        pid: The child to wait for.
        what: What to call it in the failure message.
    """
    var status = unsafe_alloc[Int32](1)
    var done = False
    for i in range(400):
        if waitpid(pid, status, WNOHANG) == pid:
            done = True
            break
        _ = usleep(10000)
    if not done:
        _ = kill(pid, SIGKILL)
        _ = waitpid(pid, status, 0)
        status.unsafe_free()
        assert_true(False, what + " stopped answering and had to be killed")
    assert_true(WIFEXITED(status.unsafe_offset(0)[]), what + " ended by itself")
    assert_equal(
        WEXITSTATUS(status.unsafe_offset(0)[]), 0, "and ended saying it passed"
    )
    status.unsafe_free()


def _the_read_write_lock_exercise() raises:
    """A `pthread_rwlock_t` taken to read and to write, one at a
    time.

    `rdlock`, `wrlock`, `tryrdlock` and `trywrlock`, each given the
    whole lock to itself. With one thread there is no writer to wait
    for and no reader to share with, so all four say 0.
    """
    var rwlock = unsafe_alloc[pthread_rwlock_t](1)
    rwlock.unsafe_offset(0)[] = pthread_rwlock_t()
    assert_equal(
        pthread_rwlock_init(rwlock, null_ptr[pthread_rwlockattr_t]()),
        0,
        "the lock initialises",
    )

    # To read.
    assert_equal(pthread_rwlock_rdlock(rwlock), 0, "it takes to read")
    assert_equal(pthread_rwlock_unlock(rwlock), 0, "and gives up")

    # To write.
    assert_equal(pthread_rwlock_wrlock(rwlock), 0, "it takes to write")
    assert_equal(pthread_rwlock_unlock(rwlock), 0, "and gives up")

    # The same two, without waiting.
    assert_equal(pthread_rwlock_tryrdlock(rwlock), 0, "it takes to read")
    assert_equal(pthread_rwlock_unlock(rwlock), 0, "and gives up")
    assert_equal(pthread_rwlock_trywrlock(rwlock), 0, "it takes to write")
    # Which is what a writer holds: a read taken now waits for it. Without
    # this, `trywrlock` and `_destroy` -- the two calls with no arguments and
    # the same answer of 0 -- are the same call in a process with one thread.
    # What it answers is the platform's to say: glibc answers EBUSY and
    # Darwin answers EDEADLK, having noticed that the thread asking is the
    # one holding it. Either is the same answer to the question -- no -- and
    # both are a different answer from the 0 that a destroyed lock gives.
    comptime WRITER_IS_IN: Int32 = (
        Int32(EDEADLK) if CompilationTarget.is_macos() else Int32(EBUSY)
    )
    assert_equal(
        pthread_rwlock_tryrdlock(rwlock),
        WRITER_IS_IN,
        "and a reader cannot get in while it is held",
    )
    assert_equal(pthread_rwlock_unlock(rwlock), 0, "and gives up")

    assert_equal(pthread_rwlock_destroy(rwlock), 0, "and it goes away")
    rwlock.unsafe_free()


def test_the_condition_attributes_choose_a_clock() raises:
    """`pthread_condattr_getclock` and `pthread_condattr_setclock` choose
    which clock a condition counts time by. A new attribute counts
    real time; choosing monotonic time changes the answer to the clock
    question and leaves the process-sharing answer alone. Darwin's
    libSystem has no symbols for either call.
    """
    comptime if not CompilationTarget.is_macos():
        var attr = _a_cond_attribute()
        var out = unsafe_alloc[Int32](1)
        assert_equal(
            pthread_condattr_getclock(attr, out), 0, "the clock reads back"
        )
        assert_equal(
            out.unsafe_offset(0)[],
            CLOCK_REALTIME,
            "and a new one counts real time",
        )
        assert_equal(
            pthread_condattr_setclock(attr, CLOCK_MONOTONIC),
            0,
            "monotonic time is chosen",
        )
        assert_equal(pthread_condattr_getclock(attr, out), 0, "and reads back")
        assert_equal(
            out.unsafe_offset(0)[],
            CLOCK_MONOTONIC,
            "as monotonic time",
        )
        assert_equal(
            pthread_condattr_getpshared(attr, out),
            0,
            "the sharing answer still reads",
        )
        assert_equal(
            out.unsafe_offset(0)[],
            PTHREAD_PROCESS_PRIVATE,
            "and the clock did not change it",
        )
        assert_equal(
            pthread_condattr_setclock(attr, CLOCK_REALTIME),
            0,
            "real time goes back",
        )
        assert_equal(pthread_condattr_getclock(attr, out), 0, "and reads back")
        assert_equal(
            out.unsafe_offset(0)[],
            CLOCK_REALTIME,
            "as real time again",
        )
        out.unsafe_free()
        _ = pthread_condattr_destroy(attr)
        attr.unsafe_free()


def test_a_read_write_lock_takes_for_reading_and_writing() raises:
    """The lock exercise, run where a stop answering can be harvested.

    `rdlock` and `unlock` are calls a binding pointed at a sibling can
    turn into a call that takes the lock apart instead of taking it --
    and a thread that then waits on what is left waits for itself, so
    the exercise asks its questions in a child: the child that stops
    answering is killed and said so, and the one that passes says so by
    leaving of its own accord.
    """
    var child = fork()
    if child == 0:
        _the_read_write_lock_exercise()
        _ = exit(0)

    assert_true(child > 0, "there is a child to take the lock in")
    watch_the_child(child, "the read-write lock exercise")


def test_a_read_write_lock_can_be_made_from_attributes() raises:
    """`pthread_rwlockattr_init`, `_setpshared`, `_getpshared` and
    `_destroy`, and a lock made from the result.

    The attribute object is the one whose size the two platforms
    disagree about most: 8 bytes on glibc, 24 here.
    """
    var attr = unsafe_alloc[pthread_rwlockattr_t](1)
    attr.unsafe_offset(0)[] = pthread_rwlockattr_t()
    assert_equal(pthread_rwlockattr_init(attr), 0, "attributes initialise")

    var out = unsafe_alloc[Int32](1)
    assert_equal(pthread_rwlockattr_getpshared(attr, out), 0, "it reads back")
    assert_equal(
        out.unsafe_offset(0)[],
        PTHREAD_PROCESS_PRIVATE,
        "and a new one is for one process",
    )
    assert_equal(
        pthread_rwlockattr_setpshared(attr, PTHREAD_PROCESS_SHARED),
        0,
        "sharing across processes is allowed",
    )
    assert_equal(pthread_rwlockattr_getpshared(attr, out), 0, "and reads back")
    assert_equal(out.unsafe_offset(0)[], PTHREAD_PROCESS_SHARED, "as shared")

    # As with the condition's: `_init` puts the default back, and `_destroy`
    # leaves it there, so the reset is the only thing that tells the two
    # apart. Done before the lock is made, since the lock is to be private.
    assert_equal(pthread_rwlockattr_init(attr), 0, "init puts it back")
    assert_equal(pthread_rwlockattr_getpshared(attr, out), 0)
    assert_equal(
        out.unsafe_offset(0)[], PTHREAD_PROCESS_PRIVATE, "for one process again"
    )
    assert_equal(
        pthread_rwlockattr_setpshared(attr, PTHREAD_PROCESS_SHARED),
        0,
        "and shareable again, for the lock below",
    )
    out.unsafe_free()

    var rwlock = unsafe_alloc[pthread_rwlock_t](1)
    rwlock.unsafe_offset(0)[] = pthread_rwlock_t()
    assert_equal(pthread_rwlock_init(rwlock, attr), 0, "the lock takes them")
    assert_equal(pthread_rwlock_destroy(rwlock), 0, "and goes away")
    # What a destroyed lock answers depends on the platform and both answers
    # are honest: glibc leaves the object unlocked and a write is taken at
    # once, and Darwin has taken the lock's own storage away and refuses with
    # EINVAL. Either is a different answer from the EBUSY that a read lock
    # still held would give, which is what tells `_destroy` from `_rdlock` --
    # the two have the same signature and the same answer of 0.
    comptime AFTER_DESTROY: Int32 = (
        Int32(EINVAL) if CompilationTarget.is_macos() else 0
    )
    assert_equal(
        pthread_rwlock_trywrlock(rwlock),
        AFTER_DESTROY,
        "and nothing is held on it any more",
    )
    # Not unlocked again: on the platform that took the write there is nothing
    # to give back, and on the other the object is gone.
    rwlock.unsafe_free()

    _ = pthread_rwlockattr_destroy(attr)
    attr.unsafe_free()


def test_the_rwlock_attribute_object_is_the_size_it_has_to_be() raises:
    """The read-write lock attribute object is 8 bytes on glibc and
    24 here, so the one this package hands over has to hold 24.

    It is the same claim the layout check makes, asked from the Mojo
    side rather than from C, which is the only place it can be asked
    from once the package has been compiled — and it is the object
    most likely to be got wrong, being four times the size on one
    platform of what it is on the other.
    """
    assert_equal(
        size_of[pthread_rwlockattr_t](),
        24,
        "the attribute object holds the larger of the two",
    )
    assert_equal(
        size_of[pthread_rwlock_t](),
        200,
        "and so does the lock: 56 on glibc, 200 here",
    )
    assert_equal(
        size_of[pthread_cond_t](),
        48,
        "the condition variable is 48 on both, which is the one they agree on",
    )


comptime TIMED_LOCK_MODE_OFFSET: Int = 0
comptime TIMED_LOCK_READY_OFFSET: Int = 4
comptime TIMED_LOCK_RELEASE_OFFSET: Int = 8
comptime TIMED_LOCK_TOOK_OFFSET: Int = 12
comptime TIMED_LOCK_UNLOCKED_OFFSET: Int = 16
comptime TIMED_LOCK_OBJECT_OFFSET: Int = 32


def _moment_after_on(clock: c_int, ms: c_long) -> timespec:
    """A deadline `ms` from now, by the clock named.

    Args:
        clock: The clock to read, such as `CLOCK_REALTIME` or
            `CLOCK_MONOTONIC`.
        ms: How far ahead, in milliseconds.

    Returns:
        The deadline as a `timespec`.
    """
    var stamp = unsafe_alloc[timespec](1)
    stamp.unsafe_offset(0)[] = timespec()
    _ = clock_gettime(clock, stamp)
    var when = stamp.unsafe_offset(0)[]
    when.tv_nsec += ms * 1000000
    if when.tv_nsec > 999_999_999:
        when.tv_sec += 1
        when.tv_nsec -= 1_000_000_000
    stamp.unsafe_free()
    return when


def _moment_gone_on(clock: c_int) -> timespec:
    """A moment ten seconds before now, by the clock named.

    Args:
        clock: The clock to read.

    Returns:
        The moment as a `timespec`.
    """
    var stamp = unsafe_alloc[timespec](1)
    stamp.unsafe_offset(0)[] = timespec()
    _ = clock_gettime(clock, stamp)
    var when = stamp.unsafe_offset(0)[]
    when.tv_sec -= 10
    stamp.unsafe_free()
    return when


def _ms_from_now(ms: c_long) -> timespec:
    """A deadline `ms` from now on the wall clock, which is what the
    timed read-write lock calls ask for: an absolute moment, not a
    wait.

    Args:
        ms: How far ahead, in milliseconds.

    Returns:
        The deadline as a `timespec`.
    """
    return _moment_after_on(CLOCK_REALTIME, ms)


def _the_timed_lock_holder(arg: c_ptr[c_void]) -> c_ptr[c_void]:
    """What the second thread runs: it takes the read-write lock the
    way the block says -- 1 for reading, 2 for writing -- writes what
    that answered at offset 12, raises the ready flag at offset 4,
    holds the lock until the release flag at offset 8 is raised, and
    then lets go, writing what that answered at offset 16.

    Nothing is asserted here: a function handed to `pthread_create`
    has no room for that. The answers are read back after the join.

    Args:
        arg: The block, as a `void *`, with the lock at offset 32.

    Returns:
        The same pointer, which is what `pthread_join` hands back.
    """
    var block = arg.unsafe_bitcast[UInt8]()
    var ready = arg.unsafe_offset(TIMED_LOCK_READY_OFFSET).unsafe_bitcast[
        Int32
    ]()
    var release = arg.unsafe_offset(TIMED_LOCK_RELEASE_OFFSET).unsafe_bitcast[
        Int32
    ]()
    var took = arg.unsafe_offset(TIMED_LOCK_TOOK_OFFSET).unsafe_bitcast[Int32]()
    var unlocked_ptr = arg.unsafe_offset(
        TIMED_LOCK_UNLOCKED_OFFSET
    ).unsafe_bitcast[Int32]()
    var rwlock = arg.unsafe_offset(TIMED_LOCK_OBJECT_OFFSET).unsafe_bitcast[
        pthread_rwlock_t
    ]()
    if block.unsafe_offset(TIMED_LOCK_MODE_OFFSET)[] == 1:
        took.unsafe_offset(0)[] = pthread_rwlock_rdlock(rwlock)
    else:
        took.unsafe_offset(0)[] = pthread_rwlock_wrlock(rwlock)
    ready.unsafe_offset(0)[] = 1
    var spins = 0
    while release.unsafe_offset(0)[] == 0 and spins < 10000:
        _ = usleep(1000)
        spins += 1
    unlocked_ptr.unsafe_offset(0)[] = pthread_rwlock_unlock(rwlock)
    return arg


comptime MUTEX_HOLD_READY_OFFSET: Int = 4
comptime MUTEX_HOLD_RELEASE_OFFSET: Int = 8
comptime MUTEX_HOLD_TOOK_OFFSET: Int = 12
comptime MUTEX_HOLD_UNLOCKED_OFFSET: Int = 16
comptime MUTEX_HOLD_OBJECT_OFFSET: Int = 32
comptime COND_SIGNAL_MUTEX_OFFSET: Int = 0
comptime COND_SIGNAL_COND_OFFSET: Int = 128


def _the_mutex_holder(arg: c_ptr[c_void]) -> c_ptr[c_void]:
    """What the second thread runs: it takes the mutex at offset 32,
    writes what that answered at offset 12, raises the ready flag at
    offset 4, holds the mutex until the release flag at offset 8 is
    raised, and then lets go, writing what that answered at offset 16.

    Nothing is asserted here: a function handed to `pthread_create`
    has no room for that. The answers are read back after the join.

    Args:
        arg: The block, as a `void *`, with the mutex at offset 32.

    Returns:
        The same pointer, which is what `pthread_join` hands back.
    """
    var ready = arg.unsafe_offset(MUTEX_HOLD_READY_OFFSET).unsafe_bitcast[
        Int32
    ]()
    var release = arg.unsafe_offset(MUTEX_HOLD_RELEASE_OFFSET).unsafe_bitcast[
        Int32
    ]()
    var took = arg.unsafe_offset(MUTEX_HOLD_TOOK_OFFSET).unsafe_bitcast[Int32]()
    var unlocked = arg.unsafe_offset(MUTEX_HOLD_UNLOCKED_OFFSET).unsafe_bitcast[
        Int32
    ]()
    var mutex = arg.unsafe_offset(MUTEX_HOLD_OBJECT_OFFSET).unsafe_bitcast[
        pthread_mutex_t
    ]()
    took.unsafe_offset(0)[] = pthread_mutex_lock(mutex)
    ready.unsafe_offset(0)[] = 1
    var spins = 0
    while release.unsafe_offset(0)[] == 0 and spins < 10000:
        _ = usleep(1000)
        spins += 1
    unlocked.unsafe_offset(0)[] = pthread_mutex_unlock(mutex)
    return arg


def _the_mutex_owner_that_leaves(arg: c_ptr[c_void]) -> c_ptr[c_void]:
    """What the second thread runs: it takes the mutex at offset 32,
    writes what that answered at offset 12, and ends still holding it.

    Args:
        arg: The block, as a `void *`, with the mutex at offset 32.

    Returns:
        The same pointer, which is what `pthread_join` hands back.
    """
    var took = arg.unsafe_offset(MUTEX_HOLD_TOOK_OFFSET).unsafe_bitcast[Int32]()
    var mutex = arg.unsafe_offset(MUTEX_HOLD_OBJECT_OFFSET).unsafe_bitcast[
        pthread_mutex_t
    ]()
    took.unsafe_offset(0)[] = pthread_mutex_lock(mutex)
    return arg


def _the_cond_signaller(arg: c_ptr[c_void]) -> c_ptr[c_void]:
    """What the second thread runs: after a moment it takes the mutex
    at offset 0, signals the condition variable at offset 128, and
    lets the mutex go.

    Args:
        arg: The block, as a `void *`, with the mutex at offset 0 and
            the condition variable at offset 128.

    Returns:
        The same pointer, which is what `pthread_join` hands back.
    """
    _ = usleep(30000)
    var mutex = arg.unsafe_offset(COND_SIGNAL_MUTEX_OFFSET).unsafe_bitcast[
        pthread_mutex_t
    ]()
    var cond = arg.unsafe_offset(COND_SIGNAL_COND_OFFSET).unsafe_bitcast[
        pthread_cond_t
    ]()
    _ = pthread_mutex_lock(mutex)
    _ = pthread_cond_signal(cond)
    _ = pthread_mutex_unlock(mutex)
    return arg


def test_the_read_write_lock_takes_a_deadline() raises:
    """`pthread_rwlock_timedrdlock` and `pthread_rwlock_timedwrlock`
    take the lock, or give up at the moment they are handed.

    A free lock is taken at once whatever the moment says, so a moment
    already gone still answers 0. While a reader holds the lock another
    reader gets in -- at a moment a tenth of a second away -- while a
    writer waits the same deadline out and answers `ETIMEDOUT`. While a
    writer holds it both wait it out. Darwin's libSystem has no symbols
    for either call.
    """
    comptime if not CompilationTarget.is_macos():
        var room_size = TIMED_LOCK_OBJECT_OFFSET + size_of[pthread_rwlock_t]()
        var room = unsafe_alloc[UInt8](room_size)
        for i in range(room_size):
            room.unsafe_offset(i)[] = 0
        var rwlock = room.unsafe_offset(
            TIMED_LOCK_OBJECT_OFFSET
        ).unsafe_bitcast[pthread_rwlock_t]()
        assert_equal(
            pthread_rwlock_init(rwlock, null_ptr[pthread_rwlockattr_t]()),
            0,
            "the lock initialises",
        )
        var past = unsafe_alloc[timespec](1)
        past.unsafe_offset(0)[] = timespec(0, 0)
        assert_equal(
            pthread_rwlock_timedrdlock(rwlock, past),
            0,
            "a free lock is taken to read at a moment that has gone",
        )
        assert_equal(pthread_rwlock_unlock(rwlock), 0, "and given up")
        assert_equal(
            pthread_rwlock_timedwrlock(rwlock, past),
            0,
            "a free lock is taken to write at a moment that has gone",
        )
        assert_equal(pthread_rwlock_unlock(rwlock), 0, "and given up")
        var id = unsafe_alloc[pthread_t](1)
        var answer = unsafe_alloc[c_ptr[c_void]](1)
        var holder: def(c_ptr[c_void]) thin -> c_ptr[
            c_void
        ] = _the_timed_lock_holder
        var ready = room.unsafe_offset(TIMED_LOCK_READY_OFFSET).unsafe_bitcast[
            Int32
        ]()
        var release = room.unsafe_offset(
            TIMED_LOCK_RELEASE_OFFSET
        ).unsafe_bitcast[Int32]()
        var moment = unsafe_alloc[timespec](1)
        room.unsafe_offset(TIMED_LOCK_MODE_OFFSET)[] = 1
        assert_equal(
            pthread_create(
                id,
                null_ptr[pthread_attr_t](),
                holder,
                room.unsafe_bitcast[c_void](),
            ),
            0,
            "a reader is started",
        )
        var spins = 0
        while ready.unsafe_offset(0)[] == 0 and spins < 10000:
            _ = usleep(1000)
            spins += 1
        assert_equal(ready.unsafe_offset(0)[], 1, "the reader holds the lock")
        moment.unsafe_offset(0)[] = _ms_from_now(100)
        assert_equal(
            pthread_rwlock_timedrdlock(rwlock, moment),
            0,
            "another reader gets in while a reader holds it",
        )
        assert_equal(pthread_rwlock_unlock(rwlock), 0, "and gives up")
        moment.unsafe_offset(0)[] = _ms_from_now(100)
        assert_equal(
            pthread_rwlock_timedwrlock(rwlock, moment),
            Int32(ETIMEDOUT),
            "a writer waits the moment out while a reader holds it",
        )
        release.unsafe_offset(0)[] = 1
        assert_equal(
            pthread_join(id.unsafe_offset(0)[], answer),
            0,
            "the reader is joined",
        )
        assert_equal(
            room.unsafe_offset(TIMED_LOCK_TOOK_OFFSET)
            .unsafe_bitcast[Int32]()
            .unsafe_offset(0)[],
            0,
            "the reader took the lock it said it did",
        )
        assert_equal(
            room.unsafe_offset(TIMED_LOCK_UNLOCKED_OFFSET)
            .unsafe_bitcast[Int32]()
            .unsafe_offset(0)[],
            0,
            "and let go of it",
        )
        ready.unsafe_offset(0)[] = 0
        release.unsafe_offset(0)[] = 0
        room.unsafe_offset(TIMED_LOCK_TOOK_OFFSET).unsafe_bitcast[
            Int32
        ]().unsafe_offset(0)[] = 0
        room.unsafe_offset(TIMED_LOCK_UNLOCKED_OFFSET).unsafe_bitcast[
            Int32
        ]().unsafe_offset(0)[] = 0
        room.unsafe_offset(TIMED_LOCK_MODE_OFFSET)[] = 2
        assert_equal(
            pthread_create(
                id,
                null_ptr[pthread_attr_t](),
                holder,
                room.unsafe_bitcast[c_void](),
            ),
            0,
            "a writer is started",
        )
        spins = 0
        while ready.unsafe_offset(0)[] == 0 and spins < 10000:
            _ = usleep(1000)
            spins += 1
        assert_equal(ready.unsafe_offset(0)[], 1, "the writer holds the lock")
        moment.unsafe_offset(0)[] = _ms_from_now(100)
        assert_equal(
            pthread_rwlock_timedrdlock(rwlock, moment),
            Int32(ETIMEDOUT),
            "a reader waits the moment out while a writer holds it",
        )
        moment.unsafe_offset(0)[] = _ms_from_now(100)
        assert_equal(
            pthread_rwlock_timedwrlock(rwlock, moment),
            Int32(ETIMEDOUT),
            "and so does a writer",
        )
        release.unsafe_offset(0)[] = 1
        assert_equal(
            pthread_join(id.unsafe_offset(0)[], answer),
            0,
            "the writer is joined",
        )
        assert_equal(
            room.unsafe_offset(TIMED_LOCK_TOOK_OFFSET)
            .unsafe_bitcast[Int32]()
            .unsafe_offset(0)[],
            0,
            "the writer took the lock it said it did",
        )
        assert_equal(
            room.unsafe_offset(TIMED_LOCK_UNLOCKED_OFFSET)
            .unsafe_bitcast[Int32]()
            .unsafe_offset(0)[],
            0,
            "and let go of it",
        )
        assert_equal(
            pthread_rwlock_destroy(rwlock), 0, "and the lock goes away"
        )
        moment.unsafe_free()
        answer.unsafe_free()
        id.unsafe_free()
        past.unsafe_free()
        room.unsafe_free()


def test_the_mutex_takes_a_deadline() raises:
    """`pthread_mutex_timedlock` and `pthread_mutex_clocklock` take a
    mutex, or give up at the moment they are handed.

    A free mutex is taken at once whatever the moment says, so a moment
    already gone still answers 0. While another thread holds it, a wait
    on either clock ends at the moment with `ETIMEDOUT`, and a timespec
    whose nanoseconds are out of range is refused with `EINVAL` once
    there is a wait to make. Darwin's libSystem has no symbols for
    either call.
    """
    comptime if not CompilationTarget.is_macos():
        var room_size = MUTEX_HOLD_OBJECT_OFFSET + size_of[pthread_mutex_t]()
        var room = unsafe_alloc[UInt8](room_size)
        for i in range(room_size):
            room.unsafe_offset(i)[] = 0
        var mutex = room.unsafe_offset(MUTEX_HOLD_OBJECT_OFFSET).unsafe_bitcast[
            pthread_mutex_t
        ]()
        assert_equal(
            pthread_mutex_init(mutex, null_ptr[pthread_mutexattr_t]()),
            0,
            "the mutex is ready",
        )
        var past = unsafe_alloc[timespec](1)
        past.unsafe_offset(0)[] = timespec(0, 0)
        assert_equal(
            pthread_mutex_timedlock(mutex, past),
            0,
            "a free mutex is taken at a moment that has gone",
        )
        assert_equal(pthread_mutex_unlock(mutex), 0, "and given up")
        var gone = unsafe_alloc[timespec](1)
        gone.unsafe_offset(0)[] = _moment_gone_on(CLOCK_MONOTONIC)
        assert_equal(
            pthread_mutex_clocklock(mutex, CLOCK_MONOTONIC, gone),
            0,
            "and the same on the monotonic clock",
        )
        assert_equal(pthread_mutex_unlock(mutex), 0, "and given up")
        var future = unsafe_alloc[timespec](1)
        future.unsafe_offset(0)[] = _moment_after_on(CLOCK_MONOTONIC, 100)
        assert_equal(
            pthread_mutex_clocklock(mutex, Int32(12345), future),
            Int32(EINVAL),
            "a clock the system does not keep is refused",
        )
        var id = unsafe_alloc[pthread_t](1)
        var answer = unsafe_alloc[c_ptr[c_void]](1)
        var holder: def(c_ptr[c_void]) thin -> c_ptr[c_void] = _the_mutex_holder
        var ready = room.unsafe_offset(MUTEX_HOLD_READY_OFFSET).unsafe_bitcast[
            Int32
        ]()
        var release = room.unsafe_offset(
            MUTEX_HOLD_RELEASE_OFFSET
        ).unsafe_bitcast[Int32]()
        assert_equal(
            pthread_create(
                id,
                null_ptr[pthread_attr_t](),
                holder,
                room.unsafe_bitcast[c_void](),
            ),
            0,
            "a thread is started",
        )
        var spins = 0
        while ready.unsafe_offset(0)[] == 0 and spins < 10000:
            _ = usleep(1000)
            spins += 1
        assert_equal(
            ready.unsafe_offset(0)[], 1, "the other thread holds the mutex"
        )
        future.unsafe_offset(0)[] = _moment_after_on(CLOCK_REALTIME, 100)
        assert_equal(
            pthread_mutex_timedlock(mutex, future),
            Int32(ETIMEDOUT),
            "a wait on the wall clock ends at the moment",
        )
        future.unsafe_offset(0)[] = _moment_after_on(CLOCK_MONOTONIC, 100)
        assert_equal(
            pthread_mutex_clocklock(mutex, CLOCK_MONOTONIC, future),
            Int32(ETIMEDOUT),
            "and so does a wait on the monotonic clock",
        )
        var bad = unsafe_alloc[timespec](1)
        bad.unsafe_offset(0)[] = timespec(0, 1_000_000_000)
        assert_equal(
            pthread_mutex_clocklock(mutex, CLOCK_MONOTONIC, bad),
            Int32(EINVAL),
            "nanoseconds past the second are refused",
        )
        release.unsafe_offset(0)[] = 1
        assert_equal(
            pthread_join(id.unsafe_offset(0)[], answer),
            0,
            "the holder is joined",
        )
        assert_equal(
            room.unsafe_offset(MUTEX_HOLD_TOOK_OFFSET)
            .unsafe_bitcast[Int32]()
            .unsafe_offset(0)[],
            0,
            "its lock was taken",
        )
        assert_equal(
            room.unsafe_offset(MUTEX_HOLD_UNLOCKED_OFFSET)
            .unsafe_bitcast[Int32]()
            .unsafe_offset(0)[],
            0,
            "and given up",
        )
        assert_equal(pthread_mutex_destroy(mutex), 0, "and the mutex goes away")
        bad.unsafe_free()
        future.unsafe_free()
        gone.unsafe_free()
        past.unsafe_free()
        answer.unsafe_free()
        id.unsafe_free()
        room.unsafe_free()


def test_the_condition_wait_counts_an_explicit_clock() raises:
    """`pthread_cond_clockwait` waits on a condition variable and gives
    up at a moment counted by the clock it is handed.

    A moment already gone comes straight back with `ETIMEDOUT`, a
    timespec whose nanoseconds are out of range or a clock the system
    does not keep is refused with `EINVAL`, and a signal from another
    thread wakes the waiting and answers 0 with the mutex held again.
    Darwin's libSystem has no symbol for this call.
    """
    comptime if not CompilationTarget.is_macos():
        var block_size = COND_SIGNAL_COND_OFFSET + size_of[pthread_cond_t]()
        var block = unsafe_alloc[UInt8](block_size)
        for i in range(block_size):
            block.unsafe_offset(i)[] = 0
        var mutex = block.unsafe_offset(
            COND_SIGNAL_MUTEX_OFFSET
        ).unsafe_bitcast[pthread_mutex_t]()
        var cond = block.unsafe_offset(COND_SIGNAL_COND_OFFSET).unsafe_bitcast[
            pthread_cond_t
        ]()
        assert_equal(
            pthread_mutex_init(mutex, null_ptr[pthread_mutexattr_t]()),
            0,
            "the mutex is ready",
        )
        assert_equal(
            pthread_cond_init(cond, null_ptr[pthread_condattr_t]()),
            0,
            "and the condition",
        )
        var gone = unsafe_alloc[timespec](1)
        gone.unsafe_offset(0)[] = _moment_gone_on(CLOCK_MONOTONIC)
        var bad = unsafe_alloc[timespec](1)
        bad.unsafe_offset(0)[] = timespec(0, 1_000_000_000)
        var future = unsafe_alloc[timespec](1)
        future.unsafe_offset(0)[] = _moment_after_on(CLOCK_MONOTONIC, 1000)
        assert_equal(pthread_mutex_lock(mutex), 0, "the lock is taken")
        assert_equal(
            pthread_cond_clockwait(cond, mutex, CLOCK_MONOTONIC, gone),
            Int32(ETIMEDOUT),
            "a moment that has gone comes straight back",
        )
        assert_equal(
            pthread_cond_clockwait(cond, mutex, CLOCK_MONOTONIC, bad),
            Int32(EINVAL),
            "nanoseconds past the second are refused",
        )
        assert_equal(
            pthread_cond_clockwait(cond, mutex, Int32(12345), future),
            Int32(EINVAL),
            "a clock the system does not keep is refused",
        )
        var id = unsafe_alloc[pthread_t](1)
        var answer = unsafe_alloc[c_ptr[c_void]](1)
        var signaller: def(c_ptr[c_void]) thin -> c_ptr[
            c_void
        ] = _the_cond_signaller
        assert_equal(
            pthread_create(
                id,
                null_ptr[pthread_attr_t](),
                signaller,
                block.unsafe_bitcast[c_void](),
            ),
            0,
            "a thread is started",
        )
        assert_equal(
            pthread_cond_clockwait(cond, mutex, CLOCK_MONOTONIC, future),
            0,
            "the waiting is woken by the signal",
        )
        assert_equal(
            pthread_mutex_unlock(mutex), 0, "and the lock is held again"
        )
        assert_equal(
            pthread_join(id.unsafe_offset(0)[], answer),
            0,
            "the signaller is joined",
        )
        assert_equal(pthread_cond_destroy(cond), 0, "the condition goes away")
        assert_equal(pthread_mutex_destroy(mutex), 0, "and the mutex")
        future.unsafe_free()
        bad.unsafe_free()
        gone.unsafe_free()
        answer.unsafe_free()
        id.unsafe_free()
        block.unsafe_free()


def test_the_robust_mutex_says_when_its_owner_ended() raises:
    """`pthread_mutexattr_getrobust`, `pthread_mutexattr_setrobust` and
    `pthread_mutex_consistent` choose robust mutexes and repair one
    whose owner ended holding it.

    The attributes say STALLED by default, take ROBUST and read it
    back, refuse a third number with `EINVAL`, and take STALLED again.
    A lock made robust and taken by a thread that ends still holding it
    answers `EOWNERDEAD` to the next asker, `pthread_mutex_consistent`
    on it answers 0 and unlocking leaves a lock that works again --
    and the same call on an ordinary mutex is refused with `EINVAL`.
    Darwin's libSystem has no symbols for the robust mutex calls.
    """
    comptime if not CompilationTarget.is_macos():
        var attr = unsafe_alloc[pthread_mutexattr_t](1)
        attr.unsafe_offset(0)[] = pthread_mutexattr_t()
        assert_equal(
            pthread_mutexattr_init(attr), 0, "the attributes are ready"
        )
        var kind = unsafe_alloc[Int32](1)
        kind.unsafe_offset(0)[] = -1
        assert_equal(
            pthread_mutexattr_getrobust(attr, kind),
            0,
            "the robust kind is read",
        )
        assert_equal(
            kind.unsafe_offset(0)[],
            PTHREAD_MUTEX_STALLED,
            "and it starts stalled",
        )
        assert_equal(
            pthread_mutexattr_setrobust(attr, 7),
            Int32(EINVAL),
            "a third kind is refused",
        )
        assert_equal(
            pthread_mutexattr_setrobust(attr, PTHREAD_MUTEX_ROBUST),
            0,
            "the robust kind is chosen",
        )
        kind.unsafe_offset(0)[] = -1
        assert_equal(
            pthread_mutexattr_getrobust(attr, kind),
            0,
            "and read back",
        )
        assert_equal(
            kind.unsafe_offset(0)[],
            PTHREAD_MUTEX_ROBUST,
            "saying robust",
        )
        assert_equal(
            pthread_mutexattr_setrobust(attr, PTHREAD_MUTEX_STALLED),
            0,
            "and stalled is chosen again",
        )
        kind.unsafe_offset(0)[] = -1
        assert_equal(
            pthread_mutexattr_getrobust(attr, kind),
            0,
            "and read back again",
        )
        assert_equal(
            kind.unsafe_offset(0)[],
            PTHREAD_MUTEX_STALLED,
            "saying stalled",
        )
        assert_equal(
            pthread_mutexattr_setrobust(attr, PTHREAD_MUTEX_ROBUST),
            0,
            "and robust once more for the lock below",
        )
        var room_size = MUTEX_HOLD_OBJECT_OFFSET + size_of[pthread_mutex_t]()
        var room = unsafe_alloc[UInt8](room_size)
        for i in range(room_size):
            room.unsafe_offset(i)[] = 0
        var mutex = room.unsafe_offset(MUTEX_HOLD_OBJECT_OFFSET).unsafe_bitcast[
            pthread_mutex_t
        ]()
        assert_equal(
            pthread_mutex_init(mutex, attr), 0, "a robust mutex is made"
        )
        assert_equal(
            pthread_mutexattr_destroy(attr), 0, "and the attributes go"
        )
        assert_equal(pthread_mutex_lock(mutex), 0, "the mutex is taken")
        assert_equal(
            pthread_mutex_consistent(mutex),
            Int32(EINVAL),
            "consistent is refused where nobody ended",
        )
        assert_equal(pthread_mutex_unlock(mutex), 0, "and given up")
        var id = unsafe_alloc[pthread_t](1)
        var answer = unsafe_alloc[c_ptr[c_void]](1)
        var owner: def(c_ptr[c_void]) thin -> c_ptr[
            c_void
        ] = _the_mutex_owner_that_leaves
        assert_equal(
            pthread_create(
                id,
                null_ptr[pthread_attr_t](),
                owner,
                room.unsafe_bitcast[c_void](),
            ),
            0,
            "a thread is started",
        )
        assert_equal(pthread_join(id.unsafe_offset(0)[], answer), 0, "and ends")
        assert_equal(
            room.unsafe_offset(MUTEX_HOLD_TOOK_OFFSET)
            .unsafe_bitcast[Int32]()
            .unsafe_offset(0)[],
            0,
            "having taken the mutex",
        )
        assert_equal(
            pthread_mutex_lock(mutex),
            Int32(EOWNERDEAD),
            "the next takers are told the owner ended",
        )
        assert_equal(
            pthread_mutex_consistent(mutex),
            0,
            "and the state is said whole again",
        )
        assert_equal(pthread_mutex_unlock(mutex), 0, "the mutex is given up")
        assert_equal(
            pthread_mutex_lock(mutex), 0, "and it is an ordinary lock again"
        )
        assert_equal(pthread_mutex_unlock(mutex), 0, "and given up")
        assert_equal(pthread_mutex_destroy(mutex), 0, "and the mutex goes away")
        var plain = unsafe_alloc[pthread_mutex_t](1)
        plain.unsafe_offset(0)[] = pthread_mutex_t()
        assert_equal(
            pthread_mutex_init(plain, null_ptr[pthread_mutexattr_t]()),
            0,
            "a plain mutex is made",
        )
        assert_equal(pthread_mutex_lock(plain), 0, "and taken")
        assert_equal(
            pthread_mutex_consistent(plain),
            Int32(EINVAL),
            "consistent is refused on a lock that is not robust",
        )
        assert_equal(pthread_mutex_unlock(plain), 0, "and given up")
        assert_equal(pthread_mutex_destroy(plain), 0, "and it goes away")
        plain.unsafe_free()
        answer.unsafe_free()
        id.unsafe_free()
        room.unsafe_free()
        attr.unsafe_free()


def test_the_gnu_robust_mutex_spellings() raises:
    """`pthread_mutex_consistent_np`, `pthread_mutexattr_setrobust_np`
    and `pthread_mutexattr_getrobust_np` say the same things the POSIX
    spellings do, and agree with them on the same objects.

    The GNU spellings refuse a third robustness number with `EINVAL`,
    choose and read back ROBUST and STALLED, refuse `consistent` on a
    lock whose owner is still there, and repair a robust lock taken
    with `EOWNERDEAD` after its owner ended. The POSIX spellings read
    back the same attributes on the same object. Darwin's libSystem
    has no robust mutex calls.
    """
    comptime if not CompilationTarget.is_macos():
        var attr = unsafe_alloc[pthread_mutexattr_t](1)
        attr.unsafe_offset(0)[] = pthread_mutexattr_t()
        assert_equal(
            pthread_mutexattr_init(attr), 0, "the attributes are ready"
        )
        var kind = unsafe_alloc[Int32](1)
        kind.unsafe_offset(0)[] = -1
        assert_equal(
            pthread_mutexattr_getrobust_np(attr, kind),
            0,
            "the GNU spelling reads the starting kind",
        )
        assert_equal(
            kind.unsafe_offset(0)[],
            PTHREAD_MUTEX_STALLED,
            "and it starts stalled",
        )
        assert_equal(
            pthread_mutexattr_setrobust_np(attr, 7),
            Int32(EINVAL),
            "a third kind is refused",
        )
        assert_equal(
            pthread_mutexattr_setrobust_np(attr, PTHREAD_MUTEX_ROBUST),
            0,
            "the GNU spelling chooses robust",
        )
        kind.unsafe_offset(0)[] = -1
        assert_equal(
            pthread_mutexattr_getrobust_np(attr, kind),
            0,
            "and reads it back",
        )
        assert_equal(
            kind.unsafe_offset(0)[],
            PTHREAD_MUTEX_ROBUST,
            "saying robust",
        )
        assert_equal(
            pthread_mutexattr_getrobust(attr, kind),
            0,
            "the POSIX spelling agrees on the same attributes",
        )
        assert_equal(
            kind.unsafe_offset(0)[],
            PTHREAD_MUTEX_ROBUST,
            "saying robust too",
        )
        assert_equal(
            pthread_mutexattr_setrobust(attr, PTHREAD_MUTEX_STALLED),
            0,
            "the POSIX spelling chooses stalled",
        )
        kind.unsafe_offset(0)[] = -1
        assert_equal(
            pthread_mutexattr_getrobust_np(attr, kind),
            0,
            "and the GNU spelling sees it",
        )
        assert_equal(
            kind.unsafe_offset(0)[],
            PTHREAD_MUTEX_STALLED,
            "saying stalled",
        )
        assert_equal(
            pthread_mutexattr_setrobust_np(attr, PTHREAD_MUTEX_ROBUST),
            0,
            "and robust once more for the lock below",
        )
        var room_size = MUTEX_HOLD_OBJECT_OFFSET + size_of[pthread_mutex_t]()
        var room = unsafe_alloc[UInt8](room_size)
        for i in range(room_size):
            room.unsafe_offset(i)[] = 0
        var mutex = room.unsafe_offset(MUTEX_HOLD_OBJECT_OFFSET).unsafe_bitcast[
            pthread_mutex_t
        ]()
        assert_equal(
            pthread_mutex_init(mutex, attr), 0, "a robust mutex is made"
        )
        assert_equal(
            pthread_mutexattr_destroy(attr), 0, "and the attributes go"
        )
        assert_equal(pthread_mutex_lock(mutex), 0, "the mutex is taken")
        assert_equal(
            pthread_mutex_consistent_np(mutex),
            Int32(EINVAL),
            "the GNU spelling is refused where nobody ended",
        )
        assert_equal(pthread_mutex_unlock(mutex), 0, "and given up")
        var id = unsafe_alloc[pthread_t](1)
        var answer = unsafe_alloc[c_ptr[c_void]](1)
        var owner: def(c_ptr[c_void]) thin -> c_ptr[
            c_void
        ] = _the_mutex_owner_that_leaves
        assert_equal(
            pthread_create(
                id,
                null_ptr[pthread_attr_t](),
                owner,
                room.unsafe_bitcast[c_void](),
            ),
            0,
            "a thread is started",
        )
        assert_equal(pthread_join(id.unsafe_offset(0)[], answer), 0, "and ends")
        assert_equal(
            pthread_mutex_lock(mutex),
            Int32(EOWNERDEAD),
            "the next taker is told the owner ended",
        )
        assert_equal(
            pthread_mutex_consistent_np(mutex),
            0,
            "and the GNU spelling says the state is whole again",
        )
        assert_equal(pthread_mutex_unlock(mutex), 0, "the mutex is given up")
        assert_equal(
            pthread_mutex_lock(mutex), 0, "and it is an ordinary lock again"
        )
        assert_equal(
            pthread_mutex_consistent_np(mutex),
            Int32(EINVAL),
            "and is refused where nobody ended",
        )
        assert_equal(pthread_mutex_unlock(mutex), 0, "and given up")
        assert_equal(pthread_mutex_destroy(mutex), 0, "and the mutex goes away")
        answer.unsafe_free()
        id.unsafe_free()
        room.unsafe_free()
        attr.unsafe_free()


def test_the_clock_read_write_lock_takes_a_deadline() raises:
    """`pthread_rwlock_clockrdlock` and `pthread_rwlock_clockwrlock`
    take the lock, or give up at a moment on the clock they are handed.

    A free lock is taken at once whatever the moment says, though the
    moment itself is checked first: out-of-range nanoseconds or a clock
    the system does not keep are refused even where the lock is free,
    unlike `pthread_mutex_clocklock`. While a reader holds the lock
    another reader gets in at a moment a tenth of a second away while
    a writer waits it out; while a writer holds it both wait it out.
    Darwin's libSystem has no symbols for either call.
    """
    comptime if not CompilationTarget.is_macos():
        var room_size = TIMED_LOCK_OBJECT_OFFSET + size_of[pthread_rwlock_t]()
        var room = unsafe_alloc[UInt8](room_size)
        for i in range(room_size):
            room.unsafe_offset(i)[] = 0
        var rwlock = room.unsafe_offset(
            TIMED_LOCK_OBJECT_OFFSET
        ).unsafe_bitcast[pthread_rwlock_t]()
        assert_equal(
            pthread_rwlock_init(rwlock, null_ptr[pthread_rwlockattr_t]()),
            0,
            "the lock initialises",
        )
        var gone = unsafe_alloc[timespec](1)
        gone.unsafe_offset(0)[] = _moment_gone_on(CLOCK_MONOTONIC)
        assert_equal(
            pthread_rwlock_clockrdlock(rwlock, CLOCK_MONOTONIC, gone),
            0,
            "a free lock is taken to read at a moment that has gone",
        )
        assert_equal(pthread_rwlock_unlock(rwlock), 0, "and given up")
        assert_equal(
            pthread_rwlock_clockwrlock(rwlock, CLOCK_MONOTONIC, gone),
            0,
            "a free lock is taken to write at a moment that has gone",
        )
        assert_equal(pthread_rwlock_unlock(rwlock), 0, "and given up")
        var moment = unsafe_alloc[timespec](1)
        moment.unsafe_offset(0)[] = _moment_after_on(CLOCK_MONOTONIC, 100)
        assert_equal(
            pthread_rwlock_clockrdlock(rwlock, Int32(12345), moment),
            Int32(EINVAL),
            "a clock the system does not keep is refused for a reader",
        )
        assert_equal(
            pthread_rwlock_clockwrlock(rwlock, Int32(12345), moment),
            Int32(EINVAL),
            "and for a writer",
        )
        var bad = unsafe_alloc[timespec](1)
        bad.unsafe_offset(0)[] = timespec(0, 1_000_000_000)
        assert_equal(
            pthread_rwlock_clockrdlock(rwlock, CLOCK_MONOTONIC, bad),
            Int32(EINVAL),
            "nanoseconds past the second are refused even on a free lock",
        )
        assert_equal(
            pthread_rwlock_clockwrlock(rwlock, CLOCK_MONOTONIC, bad),
            Int32(EINVAL),
            "for a writer too",
        )
        var id = unsafe_alloc[pthread_t](1)
        var answer = unsafe_alloc[c_ptr[c_void]](1)
        var holder: def(c_ptr[c_void]) thin -> c_ptr[
            c_void
        ] = _the_timed_lock_holder
        var ready = room.unsafe_offset(TIMED_LOCK_READY_OFFSET).unsafe_bitcast[
            Int32
        ]()
        var release = room.unsafe_offset(
            TIMED_LOCK_RELEASE_OFFSET
        ).unsafe_bitcast[Int32]()
        room.unsafe_offset(TIMED_LOCK_MODE_OFFSET)[] = 1
        assert_equal(
            pthread_create(
                id,
                null_ptr[pthread_attr_t](),
                holder,
                room.unsafe_bitcast[c_void](),
            ),
            0,
            "a reader is started",
        )
        var spins = 0
        while ready.unsafe_offset(0)[] == 0 and spins < 10000:
            _ = usleep(1000)
            spins += 1
        assert_equal(ready.unsafe_offset(0)[], 1, "the reader holds the lock")
        moment.unsafe_offset(0)[] = _moment_after_on(CLOCK_MONOTONIC, 100)
        assert_equal(
            pthread_rwlock_clockrdlock(rwlock, CLOCK_MONOTONIC, moment),
            0,
            "another reader gets in while a reader holds it",
        )
        assert_equal(pthread_rwlock_unlock(rwlock), 0, "and gives up")
        moment.unsafe_offset(0)[] = _moment_after_on(CLOCK_MONOTONIC, 100)
        assert_equal(
            pthread_rwlock_clockwrlock(rwlock, CLOCK_MONOTONIC, moment),
            Int32(ETIMEDOUT),
            "a writer waits the moment out while a reader holds it",
        )
        assert_equal(
            pthread_rwlock_clockwrlock(rwlock, CLOCK_MONOTONIC, bad),
            Int32(EINVAL),
            "and a bad moment is refused while it waits",
        )
        release.unsafe_offset(0)[] = 1
        assert_equal(
            pthread_join(id.unsafe_offset(0)[], answer),
            0,
            "the reader is joined",
        )
        assert_equal(
            room.unsafe_offset(TIMED_LOCK_TOOK_OFFSET)
            .unsafe_bitcast[Int32]()
            .unsafe_offset(0)[],
            0,
            "the reader took the lock it said it did",
        )
        assert_equal(
            room.unsafe_offset(TIMED_LOCK_UNLOCKED_OFFSET)
            .unsafe_bitcast[Int32]()
            .unsafe_offset(0)[],
            0,
            "and let go of it",
        )
        ready.unsafe_offset(0)[] = 0
        release.unsafe_offset(0)[] = 0
        room.unsafe_offset(TIMED_LOCK_TOOK_OFFSET).unsafe_bitcast[
            Int32
        ]().unsafe_offset(0)[] = 0
        room.unsafe_offset(TIMED_LOCK_UNLOCKED_OFFSET).unsafe_bitcast[
            Int32
        ]().unsafe_offset(0)[] = 0
        room.unsafe_offset(TIMED_LOCK_MODE_OFFSET)[] = 2
        assert_equal(
            pthread_create(
                id,
                null_ptr[pthread_attr_t](),
                holder,
                room.unsafe_bitcast[c_void](),
            ),
            0,
            "a writer is started",
        )
        spins = 0
        while ready.unsafe_offset(0)[] == 0 and spins < 10000:
            _ = usleep(1000)
            spins += 1
        assert_equal(ready.unsafe_offset(0)[], 1, "the writer holds the lock")
        moment.unsafe_offset(0)[] = _moment_after_on(CLOCK_MONOTONIC, 100)
        assert_equal(
            pthread_rwlock_clockrdlock(rwlock, CLOCK_MONOTONIC, moment),
            Int32(ETIMEDOUT),
            "a reader waits the moment out while a writer holds it",
        )
        moment.unsafe_offset(0)[] = _moment_after_on(CLOCK_MONOTONIC, 100)
        assert_equal(
            pthread_rwlock_clockwrlock(rwlock, CLOCK_MONOTONIC, moment),
            Int32(ETIMEDOUT),
            "and so does a writer",
        )
        release.unsafe_offset(0)[] = 1
        assert_equal(
            pthread_join(id.unsafe_offset(0)[], answer),
            0,
            "the writer is joined",
        )
        assert_equal(
            room.unsafe_offset(TIMED_LOCK_TOOK_OFFSET)
            .unsafe_bitcast[Int32]()
            .unsafe_offset(0)[],
            0,
            "the writer took the lock it said it did",
        )
        assert_equal(
            room.unsafe_offset(TIMED_LOCK_UNLOCKED_OFFSET)
            .unsafe_bitcast[Int32]()
            .unsafe_offset(0)[],
            0,
            "and let go of it",
        )
        assert_equal(
            pthread_rwlock_destroy(rwlock), 0, "and the lock goes away"
        )
        bad.unsafe_free()
        moment.unsafe_free()
        gone.unsafe_free()
        answer.unsafe_free()
        id.unsafe_free()
        room.unsafe_free()


def test_the_read_write_lock_attributes_prefer_a_kind() raises:
    """`pthread_rwlockattr_getkind_np` and `pthread_rwlockattr_setkind_np`
    read and choose what a read-write lock prefers where readers and a
    writer both wait.

    The attributes start at the default, which is readers. Writer and
    non-recursive writer are taken and read back, a kind neither the
    call knows nor the constants name is refused with `EINVAL` and
    leaves the attributes as they were, and readers is chosen again.
    Darwin's libSystem has no symbols for either call.
    """
    comptime if not CompilationTarget.is_macos():
        var attr = unsafe_alloc[pthread_rwlockattr_t](1)
        attr.unsafe_offset(0)[] = pthread_rwlockattr_t()
        assert_equal(
            pthread_rwlockattr_init(attr), 0, "the attributes are ready"
        )
        var kind = unsafe_alloc[Int32](1)
        kind.unsafe_offset(0)[] = -1
        assert_equal(
            pthread_rwlockattr_getkind_np(attr, kind),
            0,
            "the kind is read",
        )
        assert_equal(
            kind.unsafe_offset(0)[],
            PTHREAD_RWLOCK_DEFAULT_NP,
            "and starts at the default",
        )
        assert_equal(
            kind.unsafe_offset(0)[],
            PTHREAD_RWLOCK_PREFER_READER_NP,
            "which is preferring readers",
        )
        assert_equal(
            pthread_rwlockattr_setkind_np(
                attr, PTHREAD_RWLOCK_PREFER_WRITER_NP
            ),
            0,
            "preferring writers is chosen",
        )
        kind.unsafe_offset(0)[] = -1
        assert_equal(
            pthread_rwlockattr_getkind_np(attr, kind),
            0,
            "and read back",
        )
        assert_equal(
            kind.unsafe_offset(0)[],
            PTHREAD_RWLOCK_PREFER_WRITER_NP,
            "saying writers",
        )
        assert_equal(
            pthread_rwlockattr_setkind_np(attr, 7),
            Int32(EINVAL),
            "a kind none of the names is is refused",
        )
        kind.unsafe_offset(0)[] = -1
        assert_equal(
            pthread_rwlockattr_getkind_np(attr, kind),
            0,
            "and reads back again",
        )
        assert_equal(
            kind.unsafe_offset(0)[],
            PTHREAD_RWLOCK_PREFER_WRITER_NP,
            "leaving what was there before",
        )
        assert_equal(
            pthread_rwlockattr_setkind_np(
                attr, PTHREAD_RWLOCK_PREFER_WRITER_NONRECURSIVE_NP
            ),
            0,
            "preferring writers without recursive readers is chosen",
        )
        kind.unsafe_offset(0)[] = -1
        assert_equal(
            pthread_rwlockattr_getkind_np(attr, kind),
            0,
            "and read back",
        )
        assert_equal(
            kind.unsafe_offset(0)[],
            PTHREAD_RWLOCK_PREFER_WRITER_NONRECURSIVE_NP,
            "saying writers without recursive readers",
        )
        assert_equal(
            pthread_rwlockattr_setkind_np(
                attr, PTHREAD_RWLOCK_PREFER_READER_NP
            ),
            0,
            "preferring readers is chosen again",
        )
        kind.unsafe_offset(0)[] = -1
        assert_equal(
            pthread_rwlockattr_getkind_np(attr, kind),
            0,
            "and read back",
        )
        assert_equal(
            kind.unsafe_offset(0)[],
            PTHREAD_RWLOCK_PREFER_READER_NP,
            "saying readers",
        )
        assert_equal(
            pthread_rwlockattr_destroy(attr), 0, "and the attributes go"
        )
        kind.unsafe_free()
        attr.unsafe_free()


def main() raises:
    test_a_condition_makes_and_goes_away()
    test_a_condition_wait_is_woken_by_the_process_that_holds_the_lock()
    test_a_condition_can_be_made_from_attributes()
    test_waking_nobody_is_not_an_error()
    test_waiting_for_a_time_that_has_gone()
    test_the_condition_attributes_go_both_ways()
    test_the_condition_attributes_choose_a_clock()
    test_a_read_write_lock_takes_for_reading_and_writing()
    test_a_read_write_lock_can_be_made_from_attributes()
    test_the_rwlock_attribute_object_is_the_size_it_has_to_be()
    test_the_read_write_lock_takes_a_deadline()
    test_the_clock_read_write_lock_takes_a_deadline()
    test_the_read_write_lock_attributes_prefer_a_kind()
    test_the_mutex_takes_a_deadline()
    test_the_condition_wait_counts_an_explicit_clock()
    test_the_robust_mutex_says_when_its_owner_ended()
    test_the_gnu_robust_mutex_spellings()
    print("test_sync: ok")
