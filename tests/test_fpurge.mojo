from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal, assert_true

from libc.constant import c_int
from libc.file import fgetc, fclose, fopen, fpurge, fputs
from libc.sys.wait import WEXITSTATUS, waitpid
from libc.stdlib import exit
from libc.unistd import fork
from libc.utils import string_to_char_ptr


def _the_word_said(path: String) -> Int:
    """How many bytes the room said, read
    back after its door has shut.
    """
    var room = fopen(string_to_char_ptr(path), string_to_char_ptr("r"))
    var count = 0
    var ch = fgetc(room)
    while ch != -1:
        count += 1
        ch = fgetc(room)
    _ = fclose(room)
    return count


def test_the_room_emptied_without_saying() raises:
    """`fpurge` -- the word that empties the
    room without saying what was held in it:
    what was buffered and not yet said is
    dropped, and the room is said as if nothing
    had been held. What was held is not said
    anywhere, and the word answers nothing. The
    word is had on both, said by GNU with two
    underscores and by Darwin under its own
    name.
    """
    var status = unsafe_alloc[c_int](1)
    var said = fork()
    assert_equal(
        said >= 0,
        True,
        "the room of its own is made",
    )
    if said == 0:
        var word = fopen(
            string_to_char_ptr("/tmp/libc_fpurge.txt"),
            string_to_char_ptr("w"),
        )
        _ = fputs(string_to_char_ptr("kept"), word)
        # the word is said: what was held is dropped, and nothing
        # comes back to be read
        _ = fpurge(word)
        _ = fclose(word)
        var kept = _the_word_said("/tmp/libc_fpurge.txt")
        # the child says the verdict in its own exit: 0 when the
        # room said nothing, which is what emptying means
        var verdict: Int32 = 0
        if kept != 0:
            verdict = 1
        _ = exit(verdict)
    assert_equal(
        waitpid(said, status, 0),
        said,
        "the room of its own is waited on",
    )
    assert_equal(
        WEXITSTATUS(status.unsafe_offset(0)[]),
        0,
        "the room emptied says nothing at all",
    )
    status.unsafe_free()


def main() raises:
    test_the_room_emptied_without_saying()
