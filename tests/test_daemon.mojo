from std.memory.alloc import unsafe_alloc
from std.testing import assert_equal, assert_true

from libc.fcntl import O_CREAT, O_RDONLY, O_TRUNC, O_WRONLY, open as c_open
from libc.stdlib import exit
from libc.sys.wait import WEXITSTATUS, WIFEXITED, waitpid
from libc.time import nanosleep, timespec
from libc.unistd import close, daemon, fork, getsid, read, unlink, write
from libc.utils import char_ptr_to_string, null_ptr, string_to_char_ptr


def test_the_asking_goes_away_and_one_goes_on() raises:
    """`daemon` -- a process cut loose
    from the asking that started it:
    the asking goes away, and the one
    that goes on has a session of its
    own. The word is said by one that
    goes away -- the asking is the one
    `fork` hands back -- so what the
    one that goes on is, is said into
    a file and read from it: the
    session is its own, and the word
    the asking was given came back 0.
    """
    # the session the asking holds, before any of it
    var asking_sid = getsid(0)
    assert_true(asking_sid > 0, "the asking has a session of its own")

    # the proof file: what goes on says whether its session is its own
    var proof = string_to_char_ptr("/tmp/libc_daemon_proof")
    _ = unlink(proof)

    var child = fork()
    assert_true(child >= 0, "the asking is said twice")
    if child == 0:
        # the asking's own: the word cuts loose, and the one that goes
        # on is the one the word left behind
        var said = daemon(1, 0)
        var fd = c_open(proof, O_CREAT | O_TRUNC | O_WRONLY, 0o600)
        if said != 0:
            # the word refused: say so, and leave as the asking's own
            _ = write(fd, string_to_char_ptr("refused"), 7)
            _ = close(fd)
            _ = exit(1)
        if getsid(0) == asking_sid:
            # still in the asking's session: say so too
            _ = write(fd, string_to_char_ptr("same"), 4)
            _ = close(fd)
            _ = exit(2)
        # the session is its own, and the desk is where it was
        _ = write(fd, string_to_char_ptr("own"), 3)
        _ = close(fd)
        _ = exit(0)

    # the asking's own is waited for, and its answer is the word's own
    # leaving -- the one that goes on is not waited for by the asking,
    # which has gone away by then
    var status = unsafe_alloc[Int32](1)
    status.unsafe_offset(0)[] = 0
    assert_equal(
        waitpid(child, status, 0), child, "the asking's own is waited for"
    )
    assert_true(
        WIFEXITED(status.unsafe_load()), "and it went away of its own accord"
    )
    assert_equal(
        Int(WEXITSTATUS(status.unsafe_load())), 0, "having said the word"
    )
    status.unsafe_free()

    # the one that goes on says what it is: give it a moment, then
    # read what it said
    var waited = unsafe_alloc[timespec](1)
    waited.unsafe_offset(0)[] = timespec(0, 200_000_000)
    _ = nanosleep(waited, null_ptr[timespec]())
    var fd = c_open(proof, O_RDONLY, 0)
    assert_true(fd >= 0, "the one that goes on says what it is")
    var room = unsafe_alloc[UInt8](16)
    for i in range(16):
        room.unsafe_offset(i)[] = 0
    var said = Int(read(fd, room, 15))
    assert_true(said > 0, "and it says what it is")
    assert_equal(
        char_ptr_to_string(room),
        "own",
        "the session is its own, not the asking's",
    )
    _ = close(fd)
    _ = unlink(proof)
    room.unsafe_free()
    waited.unsafe_free()


def main() raises:
    test_the_asking_goes_away_and_one_goes_on()
