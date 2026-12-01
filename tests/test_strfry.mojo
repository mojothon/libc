from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal

from libc.constant import c_ptr
from libc.string import strfry, strlen


def _counted(room: c_ptr[UInt8], n: Int, counts: c_ptr[Int], m: Int):
    """What the saying is made of, counted:
    every letter weighed by how many times it
    is said, which is what shuffling does not
    change.
    """
    for i in range(m):
        counts.unsafe_offset(i)[] = 0
    for i in range(n):
        var which = Int(room.unsafe_offset(i)[]) - Int(0x61)
        if which >= 0 and which < m:
            counts.unsafe_offset(which)[] += 1


def test_the_saying_said_as_chance_gives_it() raises:
    """`strfry` -- a saying said in the order
    chance gives it: the same letters in the
    same count, said in an order no asking
    chose. What the word shuffles stays what it
    was made of -- only the saying of it
    changes. The word is GNU's own, and
    Darwin's library has no call that says it.
    """
    comptime if not CompilationTarget.is_macos():
        var laid = unsafe_alloc[UInt8](9)
        var counts_before = unsafe_alloc[Int](26)
        var counts_after = unsafe_alloc[Int](26)
        # the saying "abcdefgh", laid in bytes
        var bytes = [0x61, 0x62, 0x63, 0x64, 0x65, 0x66, 0x67, 0x68, 0]
        for i in range(len(bytes)):
            laid.unsafe_offset(i)[] = UInt8(bytes[i])
        var before_len = Int(strlen(laid))
        _counted(laid, before_len, counts_before, 26)
        strfry(laid)
        var after_len = Int(strlen(laid))
        assert_equal(
            after_len,
            before_len,
            "the saying is the same count of letters",
        )
        _counted(laid, after_len, counts_after, 26)
        var same = True
        for i in range(26):
            if (
                counts_before.unsafe_offset(i)[]
                != counts_after.unsafe_offset(i)[]
            ):
                same = False
        assert_equal(
            same,
            True,
            "and the same letters, whatever order they are said in",
        )
        laid.unsafe_free()
        counts_before.unsafe_free()
        counts_after.unsafe_free()


def main() raises:
    test_the_saying_said_as_chance_gives_it()
