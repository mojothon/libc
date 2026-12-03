from std.testing import assert_equal, assert_true

from libc.netif import ether_aton, ether_ntoa
from libc.utils import is_null, string_to_char_ptr


def test_the_six_bytes_a_card_answers_by() raises:
    """`ether_aton` and `ether_ntoa` --
    what a card answers by, said as
    the six of them between the
    colons, and said again: the word
    that reads one hands back the six
    bytes they are, and the word that
    says one says them again. What
    one of them says the other reads,
    and comes back the same six
    bytes; a name that cannot be read
    is answered with nothing.
    """
    var name = string_to_char_ptr("02:ba:db:ad:f0:0d")
    var card = ether_aton(name)
    assert_true(not is_null(card), "the name is read into six bytes")
    assert_equal(
        Int(card.unsafe_offset(0)[].ether_addr_octet[0]),
        0x02,
        "the first is the first said",
    )
    assert_equal(
        Int(card.unsafe_offset(0)[].ether_addr_octet[1]),
        0xBA,
        "the second is the second said",
    )
    assert_equal(
        Int(card.unsafe_offset(0)[].ether_addr_octet[2]),
        0xDB,
        "and the third is the third",
    )
    assert_equal(
        Int(card.unsafe_offset(0)[].ether_addr_octet[3]),
        0xAD,
        "the fourth is the fourth",
    )
    assert_equal(
        Int(card.unsafe_offset(0)[].ether_addr_octet[4]),
        0xF0,
        "the fifth is the fifth",
    )
    assert_equal(
        Int(card.unsafe_offset(0)[].ether_addr_octet[5]),
        0x0D,
        "and the sixth is the sixth",
    )

    # what one of them says the other reads: the round trip comes
    # back the same six bytes, whichever way each one spells them
    var said = ether_ntoa(card)
    assert_true(not is_null(said), "the six bytes are said again")
    var again = ether_aton(said)
    assert_true(not is_null(again), "and what was said is read again")
    for i in range(6):
        assert_equal(
            Int(again.unsafe_offset(0)[].ether_addr_octet[i]),
            Int(card.unsafe_offset(0)[].ether_addr_octet[i]),
            "the round trip comes back the same six bytes",
        )

    # a name the word cannot read is answered with nothing
    var short_name = string_to_char_ptr("02:ba:db")
    assert_true(is_null(ether_aton(short_name)), "a name too short is refused")
    var not_a_name = string_to_char_ptr("zz:ba:db:ad:f0:0d")
    assert_true(
        is_null(ether_aton(not_a_name)),
        "a name with nothing to read in it is refused",
    )


def main() raises:
    test_the_six_bytes_a_card_answers_by()
    print("test_ether: ok")
