"""Tests for the `libc.sched` bindings, none of which had been called.

Two of the questions are put only on Linux. Darwin numbers its policies
differently and does not answer `sched_getparam(0)` for the running
process at all, so a call about this process's policy or its time slice
would be asking a question that libc there has no answer for. What is
asked on Linux is the policy this process is already on, and the slice
the kernel gives it — neither changes anything.
"""
from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal, assert_true

from libc.constant import c_int
from libc.errno import EINVAL, get_errno
from libc.fcntl import O_RDONLY, open as c_open
from libc.stdlib import exit
from libc.sys.wait import WEXITSTATUS, WIFEXITED, waitpid
from libc.unistd import chdir, close, fork, getcwd
from libc.utils import char_ptr_to_string, string_to_char_ptr

from libc.sched import (
    SCHED_FIFO,
    SCHED_OTHER,
    sched_get_priority_max,
    sched_get_priority_min,
    sched_getaffinity,
    sched_getparam,
    sched_getscheduler,
    sched_param,
    sched_rr_get_interval,
    sched_setscheduler,
    sched_setaffinity,
    sched_setparam,
    CLONE_FILES,
    CLONE_FS,
    getcpu,
    setns,
    unshare,
    sched_getcpu,
    sched_yield,
)
from libc.sys.sysinfo import get_nprocs
from libc.time import timespec
from libc.utils import null_ptr

# `SCHED_OTHER`, the policy a process is put on when nobody asks for
# another: the ordinary one, whose only priority is zero. The number is
# not 0 on both platforms — it is 1 here — so the constant is what is
# used rather than the digit that happens to be right here.
comptime ORDINARY = SCHED_OTHER


def test_what_the_scheduler_says() raises:
    """`sched_get_priority_max` and `sched_get_priority_min` are given a
    policy and asked how far it reaches, `sched_getscheduler` which one
    this is on, and `sched_getparam` what priority it was given. Since
    the ordinary policy reaches no further than zero, those two have to
    agree here, though on another policy they would not.

    macOS does not answer the question the same way: the ordinary
    policy there is a thread policy with its own numbering, and
    `sched_get_priority_max(0)` answers an error rather than the
    flat zero Linux says. The test is skipped on the side that
    would answer a different question.
    """
    comptime if CompilationTarget.is_macos():
        return
    assert_equal(
        sched_get_priority_max(ORDINARY),
        0,
        "the ordinary policy reaches no higher",
    )
    assert_equal(
        sched_get_priority_min(ORDINARY),
        0,
        "and no lower, being the one flat number",
    )
    # The ordinary policy has one number, so the two calls answer the same one
    # and neither can be told from the other there. A policy with a range is
    # what separates them, and the range is what it is for: the highest above
    # the lowest.
    assert_true(
        Int(sched_get_priority_max(SCHED_FIFO))
        > Int(sched_get_priority_min(SCHED_FIFO)),
        "a real-time policy reaches higher than it starts",
    )
    assert_equal(
        sched_getscheduler(0), ORDINARY, "and it is the one this is on"
    )

    # Started at a priority the ordinary policy does not reach, so that a call
    # which set it rather than read it -- `sched_setparam`, which has the same
    # signature -- would either be refused or leave the impossible number
    # there for the assertion to find.
    var param = unsafe_alloc[sched_param](1)
    param.unsafe_offset(0)[].set_sched_priority(99)
    comptime if not CompilationTarget.is_macos():
        # The refusal is the part that tells setting from reading: the
        # ordinary policy has no 99 in it, and a call that reads where it
        # was asked to write would answer 0 and leave the real number there.
        assert_equal(
            sched_setparam(0, param), -1, "the ordinary policy refuses 99"
        )
    assert_equal(
        sched_getparam(0, param), 0, "sched_getparam fills in what it has"
    )
    assert_equal(
        param.unsafe_offset(0)[].sched_priority(),
        0,
        "and the priority it says is the only one there is",
    )
    # Handing back the same one it just gave is not a change, and so is
    # not a thing this process needs to be allowed to do.
    assert_equal(
        sched_setparam(0, param), 0, "sched_setparam takes the same one back"
    )
    param.unsafe_free()

    assert_equal(sched_yield(), 0, "sched_yield gives up the rest of its turn")


def test_which_processors() raises:
    """`sched_getaffinity` writes the processors this may run on into
    something it is handed, and `sched_setaffinity` is given one and
    told. These are glibc's and Darwin has no such call, so they are
    only made where they exist.
    """
    comptime if not CompilationTarget.is_macos():
        var set = unsafe_alloc[Int32](256)
        for i in range(256):
            set.unsafe_store(i, 0)
        assert_equal(
            sched_getaffinity(0, 1024, set),
            0,
            "sched_getaffinity fills in a set",
        )

        # The count is taken from the set rather than asked for: no call
        # here answers it. `sched_getcpucount` is FreeBSD's, and neither
        # glibc nor Darwin has it. What was written is counted instead.
        var any = False
        for i in range(256):
            if set.unsafe_load(i) != 0:
                any = True
        assert_true(any, "and it names a processor this may run on")

        # A set with no processor in it is what `sched_setaffinity` refuses,
        # and `sched_getaffinity` -- the call with its signature and its
        # answer of 0 -- would take it happily and write over it.
        var empty = unsafe_alloc[Int32](256)
        for i in range(256):
            empty.unsafe_store(i, 0)
        assert_equal(
            sched_setaffinity(0, 1024, empty),
            -1,
            "a set of no processors at all is refused",
        )
        empty.unsafe_free()

        # The one it was just given back again, which is not a change.
        assert_equal(
            sched_setaffinity(0, 1024, set),
            0,
            "sched_setaffinity takes the same one",
        )
        set.unsafe_free()


def test_the_slice_of_a_round_robin_turn() raises:
    """`sched_rr_get_interval` is given a `timespec` and asked to fill it
    in: 0 as the pid means this process, and what comes back is a length
    of time rather than the untouched zeroes that were put there first.

    A call that answered 0 without writing anything would pass an
    assertion about its return and be wrong, so the seconds and the
    nanoseconds are both looked at. Only on Linux: Darwin does not
    answer `sched_*` questions about the process with pid 0.
    """
    comptime if CompilationTarget.is_macos():
        return
    var slice = unsafe_alloc[timespec](1)
    slice.unsafe_offset(0)[] = timespec()
    assert_equal(
        sched_rr_get_interval(0, slice), 0, "the kernel says what a turn lasts"
    )
    assert_true(
        slice.unsafe_offset(0)[].tv_sec > 0
        or slice.unsafe_offset(0)[].tv_nsec > 0,
        "and what it wrote is a length of time, not the zeroes it was given",
    )
    slice.unsafe_free()


def test_setting_the_policy_it_is_already_on() raises:
    """`sched_setscheduler` set to the policy this process is on, with
    the priority it already has. Neither is a change, so no privilege is
    being asked for: what the call has to do is accept them, and what
    `sched_getscheduler` says afterwards is that it has not moved.

    Asking for a real-time policy would be the other question, and it
    is not one this suite can ask. Ask the no-op and the call still has
    to parse its pid, its policy and its parameter the right way round.
    """
    comptime if CompilationTarget.is_macos():
        return
    var param = unsafe_alloc[sched_param](1)
    param.unsafe_offset(0)[] = sched_param(0)
    assert_equal(
        sched_setscheduler(0, ORDINARY, param),
        0,
        "the policy it is already on is taken back",
    )
    assert_equal(
        sched_getscheduler(0), ORDINARY, "and it has not moved anywhere else"
    )
    param.unsafe_free()


def test_what_this_one_keeps_of_its_own() raises:
    """`unshare` -- the word that
    takes what the asking keeps with
    the others -- its tables, its
    files, its desks -- and gives
    this one a keeping of its own:
    what it does with them from here
    is not what the others see. The
    desk the one that keeps apart
    moves to is its own, and the one
    it came from stays where it was.
    """
    # The word is Linux's own; Darwin's library has no call that
    # says it, so there is nothing the asking can be said to prove.
    comptime if not CompilationTarget.is_macos():
        var cwd = unsafe_alloc[UInt8](512)
        for i in range(512):
            cwd.unsafe_offset(i)[] = 0
        var said = Int(getcwd(cwd, 512))
        assert_true(said > 0, "the asking knows where it is")
        var parent_desk = char_ptr_to_string(cwd)

        var child = fork()
        assert_true(child >= 0, "the word is said by one of its own")
        if child == 0:
            var r = unshare(CLONE_FILES | CLONE_FS)
            if r != 0:
                _ = exit(9)
            # the desk it keeps apart: a move here is its own, and
            # the asking's desk is where it was
            if chdir(string_to_char_ptr("/tmp")) != 0:
                _ = exit(8)
            _ = exit(0)

        var status = unsafe_alloc[Int32](1)
        status.unsafe_offset(0)[] = 0
        assert_equal(
            waitpid(child, status, 0),
            child,
            "the one that keeps apart is waited for",
        )
        assert_true(
            WIFEXITED(status.unsafe_load()), "and it went of its own accord"
        )
        assert_equal(
            Int(WEXITSTATUS(status.unsafe_load())),
            0,
            "and the keeping apart was had",
        )
        status.unsafe_free()

        # the desk the one that keeps apart moved to is not the desk
        # the asking is still at
        for i in range(512):
            cwd.unsafe_offset(i)[] = 0
        said = Int(getcwd(cwd, 512))
        assert_true(said > 0, "the asking still knows where it is")
        assert_true(
            char_ptr_to_string(cwd) != "/tmp",
            "the desk the one that keeps apart has is its own",
        )
        assert_equal(
            char_ptr_to_string(cwd),
            parent_desk,
            "and the asking's desk is where it was",
        )
        cwd.unsafe_free()

        # what the word refuses: a file that is no namespace cannot
        # bring the asking anywhere
        var fd = c_open(string_to_char_ptr("/tmp"), O_RDONLY)
        assert_true(fd >= 0, "a desk that is not a keeping is opened")
        var refused = setns(fd, 0)
        assert_equal(Int(refused), -1, "a file that is no namespace is refused")
        assert_equal(
            Int(get_errno()),
            EINVAL,
            "and the saying of why is that it is no namespace",
        )
        _ = close(fd)


def main() raises:
    test_what_the_scheduler_says()
    test_which_processors()
    test_the_slice_of_a_round_robin_turn()
    test_setting_the_policy_it_is_already_on()
    test_which_processor_and_which_node()
    test_what_this_one_keeps_of_its_own()
    test_the_one_number_of_the_same_reading()
    print("test_sched: ok")


def test_which_processor_and_which_node() raises:
    """`getcpu` and `sched_getcpu`: the pair behind the one
    number -- the processor written where it is pointed at, the
    node beside it, both inside the range the machine says it
    has. The reading that takes one half only, the other pointer
    null, is the part a binding that swapped the two pointers
    cannot survive: the buffer the caller pointed at is left
    holding what it held before, the kernel having written the
    other buffer instead.
    """
    comptime if not CompilationTarget.is_macos():
        var nprocs = Int(get_nprocs())
        assert_true(nprocs > 0, "the machine says how many processors it has")

        var cpu = unsafe_alloc[UInt32](1)
        var node = unsafe_alloc[UInt32](1)
        cpu.unsafe_offset(0)[] = 0xDEADBEEF
        node.unsafe_offset(0)[] = 0xDEADBEEF
        assert_equal(getcpu(cpu, node), 0, "the ask is answered")
        assert_true(
            Int(cpu.unsafe_offset(0)[]) < nprocs,
            "the processor is one the machine has",
        )
        assert_true(
            Int(cpu.unsafe_offset(0)[]) != 0xDEADBEEF,
            "and it was written, whatever it is",
        )

        # One half only: the other pointer is null, and the buffer
        # that is pointed at is the buffer that is written.
        cpu.unsafe_offset(0)[] = 0xDEADBEEF
        assert_equal(
            getcpu(cpu, null_ptr[UInt32]()), 0, "the half ask is answered too"
        )
        assert_true(
            Int(cpu.unsafe_offset(0)[]) < nprocs,
            "the half the caller wants is written",
        )
        assert_equal(
            getcpu(null_ptr[UInt32](), node),
            0,
            "and the node can be asked alone",
        )
        assert_true(
            Int(node.unsafe_offset(0)[]) != 0xDEADBEEF,
            "the node buffer was written this time",
        )

        cpu.unsafe_free()
        node.unsafe_free()


def test_the_one_number_of_the_same_reading() raises:
    """`sched_getcpu`: the one number of the pair, read without a
    pointer at all -- and it is inside the same range the
    machine says it has, which is what the reading and the
    affinity share.
    """
    comptime if not CompilationTarget.is_macos():
        var nprocs = Int(get_nprocs())
        var which = Int(sched_getcpu())
        assert_true(
            which >= 0 and which < nprocs,
            "the processor read without a pointer is one the machine has",
        )
        # The number is also the one the affinity says: with the process
        # pinned to a single processor -- the last, when the machine has
        # more than one -- the reading has nowhere to be but there, and
        # a call that answered something else would be told.
        if nprocs > 1:
            var held = unsafe_alloc[Int32](256)
            for i in range(256):
                held.unsafe_store(i, 0)
            assert_equal(
                sched_getaffinity(0, 1024, held),
                0,
                "the processors this may run on are taken down first",
            )
            var pinned = unsafe_alloc[Int32](256)
            for i in range(256):
                pinned.unsafe_store(i, 0)
            pinned.unsafe_store(
                (nprocs - 1) // 32, Int32(1) << Int32((nprocs - 1) % 32)
            )
            assert_equal(
                sched_setaffinity(0, 1024, pinned),
                0,
                "the process is pinned to the last processor the machine has",
            )
            assert_equal(
                Int(sched_getcpu()),
                nprocs - 1,
                "and the reading is that processor and no other",
            )
            assert_equal(
                sched_setaffinity(0, 1024, held),
                0,
                "and the processors it may run on are given back",
            )
            held.unsafe_free()
            pinned.unsafe_free()
