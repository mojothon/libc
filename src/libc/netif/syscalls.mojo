# -----------------------------------
# author: llango
# email: rontomai@gmail.com
# github: github.com/llango
# ----------------------------------
from std.ffi import external_call
from std.sys import CompilationTarget

from libc.constant import c_int, c_ptr, c_uint
from libc.utils import char_ptr_to_string, null_ptr, ptr_from_address


# Sixteen on both, and the longest name an interface may have.
comptime IF_NAMESIZE = 16


# Where the two members of C's `struct if_nameindex` sit: the number first,
# then the name, eight bytes apart on both platforms and nowhere near
# anything the kernel is free to move. Both are worth naming for what the
# pair means rather than for the numbers: `if_nameindex` hands back an array
# of these with a last one whose index is 0 and whose name is null, and
# that pair *is* the terminator — there is no count to go with it.
#
# Numbers from glibc's and XNU's `net/if.h`, and both are compared with
# C's `offsetof` on both platforms by `scripts/check-layouts.py`.
comptime IFNAMEINDEX_SLOTS: Int = 2
comptime IFNAMEINDEX_INDEX_OFFSET: Int = 0
comptime IFNAMEINDEX_NAME_OFFSET: Int = 8


struct IfNameindex:
    """A C `struct if_nameindex`: one interface's number and its name.

    Spelled without the underscore because `if_nameindex` the function
    takes the name the C struct would have had; the two cannot share one
    here the way `struct` lets them share one in C.

    Two members and both in the same place on glibc and on Darwin: an
    `unsigned int` index at 0 and a `char *` name at 8, sixteen bytes
    and eight-aligned either way. `if_nameindex` hands back an array of
    these with a last one whose index is 0 and whose name is null, and
    that pair is how the end is known — there is no count to go with it.

    The names are the kernel's own, `lo0` on Darwin and `lo` on glibc,
    `en0` against `eth0`, so nothing here is portable to write down.
    """

    var _bytes: Array[UInt64, IFNAMEINDEX_SLOTS]

    def __init__(out self):
        """Zeroes the block, which is the pair that ends the array."""
        self._bytes = Array[UInt64, IFNAMEINDEX_SLOTS](fill=0)

    def if_index(self) -> UInt32:
        """The number the kernel knows the interface by, counting from 1.
        Zero means the entry is the one that ends the array and not an
        interface at all.
        """
        return UInt32(
            (
                self._bytes[IFNAMEINDEX_INDEX_OFFSET // 8]
                >> UInt64((IFNAMEINDEX_INDEX_OFFSET % 8) * 8)
            )
            & 0xFFFFFFFF
        )

    def if_name(self) raises -> String:
        """The name of that interface. Null on the entry that ends the
        array, where the name is read as an empty string.
        """
        var held = self._bytes[IFNAMEINDEX_NAME_OFFSET // 8]
        if held == 0:
            return String("")
        return char_ptr_to_string(ptr_from_address[UInt8](Int(held)))


def if_nametoindex(ifname: c_ptr[UInt8]) -> c_uint:
    """C library POSIX function `if_nametoindex`.

    Reference:
        https://man7.org/linux/man-pages/man3/if_nametoindex.3.html

    Description:
        Asks for the number the kernel has given the interface called
        `ifname`. The names are the kernel's own, so this is the only
        way to ask without knowing what they are called here.

    Args:
        ifname: The name of an interface, as `if_nameindex` hands them
            out or as `getifaddrs` names them.

    Returns:
        The number of the interface, or 0 when no interface is called
        that — `errno` is `ENXIO` for the second, and never set for
        the first.
    """
    return external_call["if_nametoindex", c_uint, c_ptr[UInt8]](ifname)


def if_indextoname(ifindex: c_uint, ifname: c_ptr[UInt8]) -> c_ptr[UInt8]:
    """C library POSIX function `if_indextoname`.

    Reference:
        https://man7.org/linux/man-pages/man3/if_indextoname.3.html

    Args:
        ifindex: The number of an interface, one `if_nametoindex` or
            `if_nameindex` has given and not a number made up here.
        ifname: Where the name is written, which wants room for
            `IF_NAMESIZE`: sixteen, the longest name there is.

    Returns:
        `ifname` itself — the same pointer — with the name in it, or
        null when no interface has that number, `errno` set to `ENXIO`.

    Notes:
        Fn signature:
        `char *if_indextoname(unsigned int ifindex, char *ifname)`.

        The buffer is a C string when this comes back, so read it with
        `char_ptr_to_string`. Give it `IF_NAMESIZE` and no less, or a
        long name is cut off rather than refused.
    """
    return external_call["if_indextoname", c_ptr[UInt8], c_uint, c_ptr[UInt8]](
        ifindex, ifname
    )


def if_nameindex() -> c_ptr[IfNameindex]:
    """C library POSIX function `if_nameindex`.

    Reference:
        https://man7.org/linux/man-pages/man3/if_nameindex.3.html

    Description:
        Every interface the kernel has, as an array of `if_nameindex`:
        a number and a name each, in the kernel's own order. The one
        that ends the array has 0 for its number and a null for its
        name, and that is the only end there is — no count comes with
        it. The array is one allocation and `if_freenameindex` is the
        only thing that releases it.

    Returns:
        The array of every interface, or null with `errno` set when it
        could not be had.

    Notes:
        Fn signature: `struct if_nameindex *if_nameindex(void)`.
    """
    return external_call["if_nameindex", c_ptr[IfNameindex]]()


def if_freenameindex(ptr: c_ptr[IfNameindex]) -> None:
    """C library POSIX function `if_freenameindex`.

    Reference:
        https://man7.org/linux/man-pages/man3/if_nameindex.3.html

    Args:
        ptr: The array `if_nameindex` gave back. The whole array is one
            allocation, so this takes the first of it and nothing else
            releases these bytes — not `free`, and not once per entry.
    """
    external_call["if_freenameindex", NoneType, c_ptr[IfNameindex]](ptr)


struct EtherAddr:
    """C `struct ether_addr`, the six bytes
    a network card answers by.

    The one member is the six of them,
    in the order the card says them.
    """

    var ether_addr_octet: Array[UInt8, 6]

    def __init__(out self):
        """Zeroes the card, which is the one written 00:00:00:00:00:00."""
        self.ether_addr_octet = Array[UInt8, 6](fill=0)


def ether_aton(asc: c_ptr[UInt8]) -> c_ptr[EtherAddr]:
    """C library `ether_aton` function.

    Reference:
        https://man7.org/linux/man-pages/man3/ether_aton.3.html

    Description:
        The word that reads what a
        card answers by, said as the
        six of them between the
        colons, and hands back the
        six bytes they are. What it
        reads, it keeps of its own,
        so the answer is kept if the
        asking wants it longer than
        the word holds it. A name it
        cannot read is answered with
        nothing.

    Args:
        asc: The card, said between
            the colons.

    Returns:
        The six bytes, held by the
        word itself; or nothing when
        the name cannot be read.
    """
    return external_call["ether_aton", c_ptr[EtherAddr], c_ptr[UInt8]](asc)


def ether_ntoa(addr: c_ptr[EtherAddr]) -> c_ptr[UInt8]:
    """C library `ether_ntoa` function.

    Reference:
        https://man7.org/linux/man-pages/man3/ether_aton.3.html

    Description:
        The word that says what a
        card answers by, as the six
        of them between the colons:
        the saying is kept by the
        word itself, good until the
        word is asked again.

    Args:
        addr: The six bytes the card
            answers by.

    Returns:
        Where the saying is, kept by
        the word itself.
    """
    return external_call["ether_ntoa", c_ptr[UInt8], c_ptr[EtherAddr]](addr)


def ether_line(
    line: c_ptr[UInt8], addr: c_ptr[EtherAddr], hostname: c_ptr[UInt8]
) -> c_int:
    """C library `ether_line` function.

    Reference:
        https://man7.org/linux/man-pages/man3/ether.3.html

    Description:
        The word that reads one of
        the sayings the ethers file
        keeps -- what a card answers
        by, and the name the file
        calls it by -- and puts what
        it read where the asking
        points. A line that says
        nothing of either is refused,
        and nothing is put anywhere.

    Args:
        line: One line, said the
            way the ethers file says
            it: the address, a space,
            and the name.
        addr: Where the six bytes
            are to be put.
        hostname: Where the name is
            to be put, with room for
            it.

    Returns:
        0 when the line was read,
        or -1 when it says nothing
        the word can put anywhere.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/ether.3.html).
        Fn signature: `int ether_line(const char *line,
        struct ether_addr *addr, char *hostname)`.
    """
    return external_call[
        "ether_line", c_int, c_ptr[UInt8], c_ptr[EtherAddr], c_ptr[UInt8]
    ](line, addr, hostname)


def ether_hostton(name: c_ptr[UInt8], addr: c_ptr[EtherAddr]) -> c_int:
    """C library `ether_hostton` function.

    Reference:
        https://man7.org/linux/man-pages/man3/ether.3.html

    Description:
        The word that asks the
        ethers file for the card a
        name stands for, and puts
        the six bytes where the
        asking points. A name the
        file has nothing to say
        about is refused, and
        nothing is put anywhere.

    Args:
        name: The name the file
            calls the card by.
        addr: Where the six bytes
            are to be put.

    Returns:
        0 when the file knew the
        name, or -1 when it has
        nothing to say about it.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/ether.3.html).
        Fn signature: `int ether_hostton(const char *hostname,
        struct ether_addr *addr)`.
    """
    return external_call[
        "ether_hostton", c_int, c_ptr[UInt8], c_ptr[EtherAddr]
    ](name, addr)


def ether_ntohost(addr: c_ptr[EtherAddr], name: c_ptr[UInt8]) -> c_int:
    """C library `ether_ntohost` function.

    Reference:
        https://man7.org/linux/man-pages/man3/ether.3.html

    Description:
        The word that asks the
        ethers file for the name a
        card is called by, and
        puts it where the asking
        points. An address the
        file has nothing to say
        about is refused, and
        nothing is put anywhere.

    Args:
        addr: The six bytes that
            say the card.
        name: Where the name is to
            be put, with room for
            it.

    Returns:
        0 when the file knew the
        card, or -1 when it has
        nothing to say about it.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/ether.3.html).
        Fn signature: `int ether_ntohost(const struct ether_addr *addr,
        char *hostname)`.
    """
    return external_call[
        "ether_ntohost", c_int, c_ptr[EtherAddr], c_ptr[UInt8]
    ](addr, name)


def ether_aton_r(p0: c_ptr[UInt8], p1: c_ptr[EtherAddr]) -> c_ptr[EtherAddr]:
    """Libc C function `ether_aton_r`.

    Prototype:
        struct ether_addr * ether_aton_r(const char *, struct ether_addr *)

    Description:
        Reads a colon-separated address into the given room.

    Args:
        p0: The const char * C takes.
        p1: The struct ether_addr * C takes.

    Returns:
        The room filled in, or null when the text was not an address.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with null_ptr[EtherAddr]() and
        nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "ether_aton_r", c_ptr[EtherAddr], c_ptr[UInt8], c_ptr[EtherAddr]
        ](p0, p1)
    else:
        return null_ptr[EtherAddr]()


def ether_ntoa_r(p0: c_ptr[EtherAddr], p1: c_ptr[UInt8]) -> c_ptr[UInt8]:
    """Libc C function `ether_ntoa_r`.

    Prototype:
        char * ether_ntoa_r(const struct ether_addr *, char *)

    Description:
        Writes the printable form of an address into the given room.

    Args:
        p0: The const struct ether_addr * C takes.
        p1: The char * C takes.

    Returns:
        The room filled in, or null on error.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with null_ptr[UInt8]() and
        nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "ether_ntoa_r", c_ptr[UInt8], c_ptr[EtherAddr], c_ptr[UInt8]
        ](p0, p1)
    else:
        return null_ptr[UInt8]()
