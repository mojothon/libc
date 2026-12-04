from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal, assert_true

from libc.constant import c_ptr, c_uint, c_void

from libc.fcntl import O_APPEND, O_CREAT, O_RDONLY, O_WRONLY, open as c_open
from libc.stdlib import exit, on_exit
from libc.string import strlen
from libc.sys.wait import WEXITSTATUS, WIFEXITED, waitpid
from libc.unistd import close, fork, read, unlink, write
from libc.utils import char_ptr_to_string, null_ptr, string_to_char_ptr


comptime GOING_WITH = 42


def when_the_process_goes(status: Int32, said: c_ptr[c_void]) -> None:
    """What is said when the process goes: the number it goes with
    and what was said beside the saying, written into the file the
    saying named -- but only when the number is the one the process
    was given.
    """
    if status != GOING_WITH:
        return
    var fd = c_open(
        string_to_char_ptr("/tmp/libc_onexit_proof"),
        O_APPEND | O_CREAT | O_WRONLY,
        0o600,
    )
    if fd >= 0:
        _ = write(fd, said, c_uint(strlen(said) + 1))
        _ = close(fd)


def test_what_the_process_says_when_it_goes() raises:
    """`on_exit` -- says what the
    process is to do when it goes,
    and says what to say then: the
    function said here is called with
    the number the process goes
    with, and with what was said
    beside it when the saying was
    made. What it says is said where
    the saying names, and the number
    the process goes with is the one
    it was given.
    """
    _ = unlink(string_to_char_ptr("/tmp/libc_onexit_proof"))

    var child = fork()
    assert_true(child >= 0, "the saying is said by one of its own")
    # The word is GNU's own, and Darwin's library has no call that says it,
    # so there the saying is refused with a number that is not 0, and the
    # asking goes with the number it was given regardless.
    comptime if not CompilationTarget.is_macos():
        if child == 0:
            var said = on_exit(
                when_the_process_goes,
                string_to_char_ptr("kept"),
            )
            if said != 0:
                _ = exit(9)
            _ = exit(GOING_WITH)
    else:
        # where the word is not, there is nothing the asking can be said
        # to prove: the word is refused before any of this can be said
        return

    # the process goes with the number it was given, and the one it
    # left behind says so where the saying named
    var status = unsafe_alloc[Int32](1)
    status.unsafe_offset(0)[] = 0
    assert_equal(
        waitpid(child, status, 0), child, "the one that goes is waited for"
    )
    assert_true(
        WIFEXITED(status.unsafe_load()), "and it went of its own accord"
    )
    assert_equal(
        Int(WEXITSTATUS(status.unsafe_load())),
        GOING_WITH,
        "and it went with the number it was given",
    )
    status.unsafe_free()

    # what the function said when the process went is said where the
    # saying named: the file the saying named has the word in it, and
    # the word is the one that was said beside the saying
    var fd = c_open(string_to_char_ptr("/tmp/libc_onexit_proof"), O_RDONLY, 0)
    assert_true(
        fd >= 0, "what was said when it went was said where the saying named"
    )
    var room = unsafe_alloc[UInt8](16)
    for i in range(16):
        room.unsafe_offset(i)[] = 0
    var said = Int(read(fd, room, 15))
    _ = close(fd)
    assert_true(said == 5, "and the word the function said is in it")
    assert_equal(
        char_ptr_to_string(room),
        "kept",
        "the word is the one that was said beside the saying",
    )
    _ = unlink(string_to_char_ptr("/tmp/libc_onexit_proof"))
    room.unsafe_free()


def main() raises:
    test_what_the_process_says_when_it_goes()
    print("test_on_exit: ok")
