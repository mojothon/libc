from std.memory.alloc import unsafe_alloc
from std.testing import assert_equal, assert_true

from libc.errno import get_errno, set_errno
from libc.unistd import acct
from libc.utils import null_ptr


def test_the_account_the_machine_keeps() raises:
    """`acct` -- the account the machine keeps of
    itself: what every saying on the machine ran
    is laid in the file the asking names, and a
    null name says the account stops being kept.
    The word the kernel only says for the keeper
    of the machine, so every asking this suite
    makes is refused, and `errno` says so -- the
    keeper of the machine is not what runs a
    test.
    """
    var path = unsafe_alloc[UInt8](24)
    # the name "/tmp/no_such_acct_file", laid in bytes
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
    path.unsafe_offset(13)[] = 0x61
    path.unsafe_offset(14)[] = 0x63
    path.unsafe_offset(15)[] = 0x63
    path.unsafe_offset(16)[] = 0x74
    path.unsafe_offset(17)[] = 0x5F
    path.unsafe_offset(18)[] = 0x66
    path.unsafe_offset(19)[] = 0x69
    path.unsafe_offset(20)[] = 0x6C
    path.unsafe_offset(21)[] = 0x65

    set_errno(0)
    assert_equal(
        acct(path),
        -1,
        "the account being kept is refused",
    )
    var why = get_errno()
    assert_true(why > 0, "and errno says why")
    set_errno(0)
    assert_equal(
        acct(null_ptr[UInt8]()),
        -1,
        "the account stopping is refused too",
    )
    why = get_errno()
    assert_true(why > 0, "and errno says so here as well")
    path.unsafe_free()


def main() raises:
    test_the_account_the_machine_keeps()
