from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal

from libc.stdlib import addseverity, fmtmsg


def test_the_saying_of_trouble() raises:
    """`fmtmsg` -- a saying of trouble, said
    the way the saying says trouble: who it
    comes from, how bad it is, what it says,
    what it is called, and what to do about it
    -- each part said where the asking says the
    saying goes. The saying is had on the
    asking's own answer: said whole, refused,
    or said to nowhere. The word is the
    saying's own, and Darwin's library has no
    call that says it.
    """
    comptime if not CompilationTarget.is_macos():
        var label = unsafe_alloc[UInt8](12)
        var label_bytes = [
            0x6C,
            0x69,
            0x62,
            0x63,
            0x3A,
            0x70,
            0x72,
            0x6F,
            0x62,
            0x65,
            0,
        ]
        for i in range(len(label_bytes)):
            label.unsafe_offset(i)[] = UInt8(label_bytes[i])
        var text = unsafe_alloc[UInt8](11)
        var text_bytes = [
            0x74,
            0x68,
            0x65,
            0x20,
            0x73,
            0x61,
            0x79,
            0x69,
            0x6E,
            0x67,
            0,
        ]
        for i in range(len(text_bytes)):
            text.unsafe_offset(i)[] = UInt8(text_bytes[i])
        var tag = unsafe_alloc[UInt8](15)
        var tag_bytes = [
            0x6C,
            0x69,
            0x62,
            0x63,
            0x2E,
            0x70,
            0x72,
            0x6F,
            0x62,
            0x65,
            0x3A,
            0x30,
            0x30,
            0x31,
            0,
        ]
        for i in range(len(tag_bytes)):
            tag.unsafe_offset(i)[] = UInt8(tag_bytes[i])
        var action = unsafe_alloc[UInt8](15)
        var action_bytes = [
            0x74,
            0x68,
            0x65,
            0x20,
            0x77,
            0x6F,
            0x72,
            0x64,
            0x20,
            0x6F,
            0x66,
            0x20,
            0x69,
            0x74,
            0,
        ]
        for i in range(len(action_bytes)):
            action.unsafe_offset(i)[] = UInt8(action_bytes[i])
        # a way of saying how bad it is, of the asking's own:
        # a number is given a name, and a saying at that number
        # is said under the name
        var name = unsafe_alloc[UInt8](5)
        var name_bytes = [0x4D, 0x49, 0x4C, 0x44, 0]
        for i in range(len(name_bytes)):
            name.unsafe_offset(i)[] = UInt8(name_bytes[i])
        assert_equal(
            addseverity(7, name),
            0,
            "the number is given a name",
        )
        # MM_PRINT is 0x100 and MM_INFO is 0, said as the header says them
        assert_equal(
            fmtmsg(0x100, label, 0, text, tag, action),
            0,
            "the saying is said whole",
        )
        # MM_ERROR is 3 -- the same saying, said as trouble
        assert_equal(
            fmtmsg(0x100, label, 3, text, tag, action),
            0,
            "and said whole again, as trouble",
        )
        # the number that was given a name is said under it
        assert_equal(
            fmtmsg(0x100, label, 7, text, tag, action),
            0,
            "and a saying at that number is said whole",
        )
        # Said without the word of where -- the asking's answer is still
        # that the saying was had on.
        assert_equal(
            fmtmsg(0, label, 0, text, tag, action),
            0,
            "said without where is still had on, which is the answer",
        )
        label.unsafe_free()
        text.unsafe_free()
        tag.unsafe_free()
        action.unsafe_free()
        # a number that is not a level to be had cannot be named
        assert_equal(
            addseverity(-1, name),
            -1,
            "and a number that is not a level is refused",
        )
        name.unsafe_free()


def main() raises:
    test_the_saying_of_trouble()
