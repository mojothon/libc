from std.sys import CompilationTarget
from std.testing import assert_true

from libc.constant import c_size_t
from libc.stdlib import free, memalign


def test_the_room_where_it_begins() raises:
    """`memalign` -- the word `malloc` says,
    said again of where the room begins: the
    room is the asking's to keep, and it begins
    at an address the alignment divides. What
    the word gives is given back by `free`, as
    `malloc`'s is. The word is the saying's
    keeping: Darwin's library has no call that
    says it.
    """
    comptime if not CompilationTarget.is_macos():
        for words in [1, 2, 4, 16, 64]:
            var room = memalign(c_size_t(words), 128)
            var address = Int(room)
            assert_true(
                address % words == 0,
                "the room begins where the alignment divides",
            )
            _ = free(room)


def main() raises:
    test_the_room_where_it_begins()
