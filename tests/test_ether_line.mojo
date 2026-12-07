"""Tests for `libc.netif`, the words
about what the asking's cards
answer by.
"""
from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal, assert_true

from libc.netif import (
    EtherAddr,
    ether_aton,
    ether_hostton,
    ether_line,
    ether_ntoa,
    ether_ntohost,
)
from libc.utils import char_ptr_to_string, is_null, string_to_char_ptr


def test_the_line_the_ethers_file_says() raises:
    """`ether_line` -- the word
    that reads one of the sayings
    the ethers file keeps -- what
    a card answers by, and the
    name the file calls it by --
    and puts what it read where
    the asking points. What is
    read is what `ether_ntoa`
    says back, and a line that
    says nothing of either is
    refused.
    """
    # The word answers a line that says nothing differently on Darwin: the
    # saying of why is the library's own, so the refusing is not a question
    # both platforms answer the same way.
    comptime if not CompilationTarget.is_macos():
        var room = unsafe_alloc[UInt8](64)
        for i in range(64):
            room.unsafe_offset(i)[] = 0
        var card = unsafe_alloc[EtherAddr](1)
        # the line the ethers file says: what the card answers by, and
        # the name the file calls it by
        var said = ether_line(
            string_to_char_ptr("8:0:20:f:14:d7 therack"),
            card,
            room,
        )
        assert_equal(Int(said), 0, "the line is read and nothing is said back")
        assert_equal(
            char_ptr_to_string(room),
            "therack",
            "and the name is where the asking pointed",
        )
        # what was read is what the word that says it says back
        var back = ether_ntoa(card)
        assert_equal(
            char_ptr_to_string(back),
            "8:0:20:f:14:d7",
            "and the card answers by what was read",
        )
        # the same card the word that reads the saying puts where
        # `ether_aton` puts it
        var byhand = ether_aton(string_to_char_ptr("8:0:20:f:14:d7"))
        for i in range(6):
            assert_equal(
                Int(card[0].ether_addr_octet[i]),
                Int(byhand[0].ether_addr_octet[i]),
                "byte for byte, what the line said",
            )
        # a line that says nothing of either is refused, and nothing is
        # put anywhere
        for i in range(64):
            room.unsafe_offset(i)[] = 0
        said = ether_line(
            string_to_char_ptr("not an ethers line"),
            card,
            room,
        )
        assert_equal(Int(said), -1, "the line that says nothing is refused")
        assert_equal(
            char_ptr_to_string(room),
            "",
            "and nothing was put where the name goes",
        )
        room.unsafe_free()
        card.unsafe_free()
        _ = is_null(back)


def test_the_file_knows_the_name_and_the_card() raises:
    """`ether_hostton` and
    `ether_ntohost` -- the words
    that ask the ethers file for
    the card a name stands for,
    and for the name a card is
    called by, each putting what
    it found where the asking
    points. A name, and an
    address, that the file has
    nothing to say about are
    refused, and nothing is put
    anywhere.
    """
    # The words ask a file this environment does not keep: what the
    # refusal is said by is what both words answer when the file has
    # nothing to say about what was asked.
    comptime if not CompilationTarget.is_macos():
        var card = unsafe_alloc[EtherAddr](1)
        var room = unsafe_alloc[UInt8](128)
        for i in range(128):
            room.unsafe_offset(i)[] = 0
        # a name the file has nothing to say about is refused, and
        # nothing is put anywhere
        var asked = ether_hostton(string_to_char_ptr("no_such_host_here"), card)
        assert_equal(
            Int(asked), -1, "a name the file says nothing of is refused"
        )
        # an address the file has nothing to say about is refused too,
        # and the name is not put anywhere
        var zero = unsafe_alloc[EtherAddr](1)
        for i in range(6):
            zero[0].ether_addr_octet[i] = 0
        var said = ether_ntohost(zero, room)
        assert_equal(
            Int(said), -1, "an address the file says nothing of is refused"
        )
        assert_equal(
            char_ptr_to_string(room),
            "",
            "and nothing was put where the name goes",
        )
        zero.unsafe_free()
        room.unsafe_free()
        card.unsafe_free()


def main() raises:
    test_the_line_the_ethers_file_says()
    test_the_file_knows_the_name_and_the_card()
    print("test_ether_line: ok")
