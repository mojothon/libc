from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_true

from libc.string import strchrnul, strlen


def test_the_word_that_ends_the_saying() raises:
    """`strchrnul` -- the word `strchr` says,
    said so that it never comes back with
    nothing: where the byte is looked for is
    found, the saying answers where it is, and
    where it is not, the saying answers with
    the word that ends the saying -- the asking
    need not ask again whether an answer is an
    answer. The word is GNU's own, and Darwin's
    library has no call that says it.
    """
    comptime if not CompilationTarget.is_macos():
        var word = unsafe_alloc[UInt8](8)
        # the saying "hello", laid in bytes
        var bytes = [0x68, 0x65, 0x6C, 0x6C, 0x6F, 0]
        for i in range(len(bytes)):
            word.unsafe_offset(i)[] = UInt8(bytes[i])
        var found = strchrnul(word, 0x6C)
        assert_true(
            Int(found) == Int(word) + 2,
            "the first of the letters looked for is where the saying answers",
        )
        var missing = strchrnul(word, 0x7A)
        assert_true(
            Int(missing) == Int(word) + Int(strlen(word)),
            "a byte the saying has not is answered with the word that ends it",
        )
        var end = strchrnul(word, 0)
        assert_true(
            Int(end) == Int(word) + 5,
            "and the word that ends it is where the saying answers of itself",
        )
        word.unsafe_free()


def main() raises:
    test_the_word_that_ends_the_saying()
