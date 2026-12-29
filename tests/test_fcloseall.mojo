from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal, assert_true

from libc.constant import c_int
from libc.errno import errno_name, get_errno
from libc.file import fgetc, fclose, fcloseall, fopen, fputs
from libc.sys.wait import WEXITSTATUS, waitpid
from libc.stdlib import exit
from libc.unistd import fork, readlink
from libc.utils import char_ptr_to_string, string_to_char_ptr


def _show_inherited_descriptors(label: String) -> None:
    """Diagnostic: name the descriptors still open in this process."""
    var fd = 3
    while fd < 64:
        var target = unsafe_alloc[UInt8](256)
        var path = "/proc/self/fd/" + String(fd)
        var n = readlink(string_to_char_ptr(path), target, 256)
        if n > 0:
            print(label, fd, char_ptr_to_string(target))
        target.unsafe_free()
        fd += 1


def _first_word(path: String) -> Int:
    """The first word of what a room said,
    read back after its door has shut.
    """
    var room = fopen(string_to_char_ptr(path), string_to_char_ptr("r"))
    var first = fgetc(room)
    _ = fclose(room)
    return Int(first)


def test_the_doors_shut_and_what_was_held_is_said() raises:
    """`fcloseall` -- the word that closes the
    doors the asking has opened and lets the
    rooms say what was held in them before the
    doors shut: every room the asking opened
    is closed, and what was held in them is
    said first. The word is GNU's own, and
    Darwin's library has no call that says it.
    The word closes every door the asking has
    open, so it is said in a room of its own --
    one made by forking, where what is shut
    there is not what the suite holds.
    """
    comptime if not CompilationTarget.is_macos():
        var status = unsafe_alloc[c_int](1)
        var said = fork()
        assert_equal(
            said >= 0,
            True,
            "the room of its own is made",
        )
        if said == 0:
            _show_inherited_descriptors("diagnostic inherited:")
            # the child: open two doors, say into them, shut them all
            var a = fopen(
                string_to_char_ptr("/tmp/libc_fcloseall_a.txt"),
                string_to_char_ptr("w"),
            )
            var b = fopen(
                string_to_char_ptr("/tmp/libc_fcloseall_b.txt"),
                string_to_char_ptr("w"),
            )
            _ = fputs(string_to_char_ptr("one"), a)
            _ = fputs(string_to_char_ptr("two"), b)
            var closed = fcloseall()
            if closed != 0:
                print(
                    "diagnostic fcloseall:",
                    closed,
                    errno_name(get_errno()),
                )
                _show_inherited_descriptors("diagnostic after:")
            # what the rooms held is said before the doors shut
            var said_one = _first_word("/tmp/libc_fcloseall_a.txt") == Int(0x6F)
            var said_two = _first_word("/tmp/libc_fcloseall_b.txt") == Int(0x74)
            # the child says the verdict in its own exit: 0 when the
            # doors shut and both rooms said what they held
            var verdict: Int32 = 0
            if closed != 0:
                verdict += 1
            if not said_one:
                verdict += 2
            if not said_two:
                verdict += 4
            _ = exit(verdict)
        assert_equal(
            waitpid(said, status, 0),
            said,
            "the room of its own is waited on",
        )
        assert_equal(
            WEXITSTATUS(status.unsafe_offset(0)[]),
            0,
            "the doors shut, and both rooms said what they held (verdict "
            + String(WEXITSTATUS(status.unsafe_offset(0)[]))
            + ")",
        )
        status.unsafe_free()


def main() raises:
    test_the_doors_shut_and_what_was_held_is_said()
