from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal, assert_true

from libc.errno import get_errno, set_errno
from libc.sys.swap import (
    swapoff,
    swapon,
)


def test_the_places_the_machine_swaps_to() raises:
    """`swapon` and `swapoff` -- the places the
    machine swaps to: what the asking names joins
    the places the kernel keeps pages it does not
    hold in memory, and stops being one again when
    the word is said the other way. The words the
    kernel only says for the keeper of the
    machine, so every asking this suite makes is
    refused, and `errno` says so -- the keeper of
    the machine is not what runs a test, and no
    swap place is what a test would say a name of
    anyway.
    """
    comptime if not CompilationTarget.is_macos():
        var path = unsafe_alloc[UInt8](16)
        # the name "/tmp/no_such_swap", laid in bytes
        path.unsafe_offset(0)[] = 0x2F
        path.unsafe_offset(1)[] = 0x74
        path.unsafe_offset(2)[] = 0x6D
        path.unsafe_offset(3)[] = 0x70
        path.unsafe_offset(4)[] = 0x2F
        path.unsafe_offset(5)[] = 0x6E
        path.unsafe_offset(6)[] = 0x6F
        path.unsafe_offset(7)[] = 0x5F
        path.unsafe_offset(8)[] = 0x73
        path.unsafe_offset(9)[] = 0x75
        path.unsafe_offset(10)[] = 0x63
        path.unsafe_offset(11)[] = 0x68
        path.unsafe_offset(12)[] = 0x5F
        path.unsafe_offset(13)[] = 0x73
        path.unsafe_offset(14)[] = 0x77
        path.unsafe_offset(15)[] = 0x61
        set_errno(0)
        assert_equal(
            swapon(path, 0),
            -1,
            "the asking to swap on is refused",
        )
        var why = get_errno()
        assert_true(why > 0, "and errno says why")
        set_errno(0)
        assert_equal(
            swapoff(path),
            -1,
            "the saying it is taken away is refused too",
        )
        why = get_errno()
        assert_true(why > 0, "and errno says so here as well")
        path.unsafe_free()


def main() raises:
    test_the_places_the_machine_swaps_to()
