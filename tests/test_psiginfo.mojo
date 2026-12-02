from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal

from libc.signal import SIGCHLD, siginfo_t, psiginfo
from libc.sys.wait import CLD_EXITED, P_PID, WEXITED, waitid
from libc.stdlib import exit
from libc.unistd import fork
from libc.utils import string_to_char_ptr


def test_what_the_signal_said_is_written() raises:
    """`psiginfo` -- what a signal said happened,
    written under a line of the caller's own:
    not what the signal's number means, which
    `psignal` writes, but what the information
    the signal carried says. The information
    that reaches it is one the library filled
    in, and the asking here is the one a wait
    fills in -- who left, and why. What is
    written is each platform's own to say, so
    it is not written down here: the word is
    called because it is there, and the
    information it reads is tested by what the
    wait said it holds.
    """
    var child = fork()
    if child == 0:
        _ = exit(0)

    var info = unsafe_alloc[siginfo_t](1)
    info.unsafe_offset(0)[] = siginfo_t()
    assert_equal(
        waitid(P_PID, child, info, WEXITED),
        0,
        "the wait says what happened",
    )
    assert_equal(
        Int(info.unsafe_offset(0)[].si_signo()),
        Int(SIGCHLD),
        "and the signal it says is the child one",
    )
    assert_equal(
        Int(info.unsafe_offset(0)[].si_code()),
        Int(CLD_EXITED),
        "and the reason is one that left of its own accord",
    )
    assert_equal(
        Int(info.unsafe_offset(0)[].si_pid()),
        Int(child),
        "and it is this child it was about",
    )

    comptime if not CompilationTarget.is_macos():
        # the word is said: what it writes is the platform's own
        psiginfo(info, string_to_char_ptr("a child left"))
    info.unsafe_free()


def main() raises:
    test_what_the_signal_said_is_written()
