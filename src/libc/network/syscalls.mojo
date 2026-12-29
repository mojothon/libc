from std.sys import CompilationTarget
from libc.constant import c_int, c_ptr, c_void
from libc.utils import null_ptr
from libc.utils import null_ptr

# -----------------------------------
# author: llango
# email: rontomai@gmail.com
# github: github.com/llango
# ----------------------------------
from std.ffi import external_call
from libc.constant import *
from libc.constant import c_ushort
from libc.sys.socket import socketaddr


def htonl(hostlong: c_uint) -> c_uint:
    """Libc POSIX `htonl` function.

    Reference: https://man7.org/linux/man-pages/man3/htonl.3p.html
    Fn signature: uint32_t htonl(uint32_t hostlong)

    Args: hostlong: A 32-bit unsigned integer in host byte order.
    Returns: A 32-bit unsigned integer in network byte order."""
    return external_call["htonl", c_uint, c_uint](hostlong)


def htons(hostshort: c_ushort) -> c_ushort:
    """Libc POSIX `htons` function.

    Reference: https://man7.org/linux/man-pages/man3/htonl.3p.html
    Fn signature: uint16_t htons(uint16_t hostshort)

    Args:
        hostshort: A 16-bit unsigned integer in host byte order.
    Returns: A 16-bit unsigned integer in network byte order.
    """
    return external_call["htons", c_ushort, c_ushort](hostshort)


def ntohl(netlong: c_uint) -> c_uint:
    """Libc POSIX `ntohl` function.

    Reference: https://man7.org/linux/man-pages/man3/htonl.3p.html
    Fn signature: uint32_t ntohl(uint32_t netlong)

    Args:
        netlong: A 32-bit unsigned integer in network byte order.
    Returns: A 32-bit unsigned integer in host byte order.
    """
    return external_call["ntohl", c_uint, c_uint](netlong)


def ntohs(netshort: c_ushort) -> c_ushort:
    """Libc POSIX `ntohs` function.

    Reference: https://man7.org/linux/man-pages/man3/htonl.3p.html
    Fn signature: uint16_t ntohs(uint16_t netshort)

    Args:
        netshort: A 16-bit unsigned integer in network byte order.
    Returns: A 16-bit unsigned integer in host byte order.
    """
    return external_call["ntohs", c_ushort, c_ushort](netshort)


def inet_pton(af: Int32, src: c_ptr[UInt8], dst: c_ptr[UInt8]) -> Int32:
    """Libc POSIX `inet_pton` function.

    Reference:
        https://man7.org/linux/man-pages/man3/inet_pton.3.html

    Description:
        Converts a printable address into the binary form a `socketaddr`
        carries, which is the other half of the byte-order dance the four
        functions above only do half of: `htons` puts the port in network
        order, and this is what puts the address there.

    Args:
        af: The address family, `AF_INET` or `AF_INET6`.
        src: The printable form, NUL terminated.
        dst: Where the binary form goes. `AF_INET` writes 4 bytes and
            `AF_INET6` writes 16, so it has to be at least that big.

    Returns:
        1 when the address was valid, 0 when it was not, and -1 when `af`
        is not a family this knows about.

    Notes:
        Fn signature:
        `int inet_pton(int af, const char *restrict src, void *restrict dst)`.

        Unlike `inet_aton`, which it replaces, this refuses the sloppy
        forms — a leading zero is not octal and a bare number is not a
        packed address — so a string that reads back the same is the only
        kind that converts.
    """
    return external_call["inet_pton", Int32, Int32, c_ptr[UInt8], c_ptr[UInt8]](
        af, src, dst
    )


def inet_ntop(
    af: Int32, src: c_ptr[UInt8], dst: c_ptr[UInt8], size: c_size_t
) -> c_ptr[UInt8]:
    """Libc POSIX `inet_ntop` function.

    Reference:
        https://man7.org/linux/man-pages/man3/inet_ntop.3.html

    Description:
        Converts the binary form a `socketaddr` carries back into the
        printable one, the inverse of `inet_pton`.

    Args:
        af: The address family, `AF_INET` or `AF_INET6`.
        src: The binary form, 4 bytes for `AF_INET` and 16 for `AF_INET6`.
        dst: Where the printable form goes, NUL terminated.
        size: How many bytes `dst` holds.

    Returns:
        `dst`, or NULL when `size` was too small for the answer — in
        which case `errno` says `ENOSPC`. NULL here is `Int(p) == 0`,
        since `c_ptr` cannot itself be null.

    Notes:
        Fn signature:
        `const char *inet_ntop(int af, const void *restrict src, char *restrict dst, socklen_t size)`.

        Unlike `inet_ntoa`, which it replaces, this takes the family as an
        argument rather than assuming `AF_INET`, and a buffer rather than
        a single static one that every call would overwrite.
    """
    return external_call[
        "inet_ntop", c_ptr[UInt8], Int32, c_ptr[UInt8], c_ptr[UInt8], c_size_t
    ](af, src, dst, size)


struct in_addr(TrivialRegisterPassable):
    """A C `struct in_addr`: one IPv4 address, as it goes on the wire.

    One member and nothing to disagree about: a single four-byte
    `s_addr`, four bytes and four-aligned on glibc and on Darwin both.
    It is the whole of the struct, which is what makes it the one
    address in `netdb.h`'s world small enough to be handed about by
    value rather than pointed at.

    The bytes are in network order, which is the order they go on the
    wire in and not the order this machine counts in: 127.0.0.1 is
    `0x0100007f` here and not `0x7f000001`. `inet_addr` is what makes
    a printable address into one of these, and `inet_ntoa` what makes
    one printable again.
    """

    var s_addr: UInt32

    def __init__(out self):
        """Zeroes the address, which is the one written 0.0.0.0."""
        self.s_addr = 0


def inet_addr(cp: c_ptr[UInt8]) -> UInt32:
    """Libc POSIX `inet_addr` function.

    Description:
        Makes a printable IPv4 address into the four bytes that go on
        the wire.

    Args:
        cp: The address in numbers-and-dots, which is `127.0.0.1` and
            the rest of them.

    Returns:
        The address in network order, or the same number as the
        address 255.255.255.255 where it could not be read.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/inet_addr.3.html).
        Fn signature: `in_addr_t inet_addr(const char *cp)`.

        The bytes come back in the order they go on the wire in, which
        is not the order this machine counts in: 127.0.0.1 is the
        number 16777343 here, and not the 2130706433 it is after
        `ntohl` has been over it. `inet_network` is the same address
        with the bytes the other way round, and having both is what
        tells the two orders apart.

        Where the address could not be read this hands back the same
        number as the address 255.255.255.255, which is to say a
        failure looks like an answer, and which is why `inet_aton` is
        the one to call: it says no in a number of its own.
    """
    return external_call["inet_addr", UInt32, c_ptr[UInt8]](cp)


def inet_network(cp: c_ptr[UInt8]) -> UInt32:
    """Libc BSD `inet_network` function.

    Description:
        Makes a printable IPv4 address into a number, with the bytes
        in the order this machine counts in.

    Args:
        cp: The address in numbers-and-dots.

    Returns:
        The address in host order, or -1 where it could not be read.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/inet_network.3.html).
        Fn signature: `in_addr_t inet_network(const char *cp)`.

        This is `inet_addr` with the bytes the other way round: 127.0.0.1
        is the number 2130706433 here and the number 16777343 there.
        Which of the two a caller wants is which question it is
        asking — one wants the bytes to hand to a socket, which is
        `inet_addr`, and one wants a number to count with, which is
        this.

        It is on both platforms, though not in POSIX. Where the
        address could not be read this answers -1.
    """
    return external_call["inet_network", UInt32, c_ptr[UInt8]](cp)


def inet_aton(cp: c_ptr[UInt8], inp: c_ptr[in_addr]) -> Int32:
    """Libc BSD `inet_aton` function.

    Description:
        Makes a printable IPv4 address into the four bytes that go on
        the wire, putting them where the caller says.

    Args:
        cp: The address in numbers-and-dots.
        inp: Where to put the four bytes, which is written to.

    Returns:
        Non-zero where the address was read and zero where it could
        not be.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/inet_addr.3.html).
        Fn signature: `int inet_aton(const char *cp, struct in_addr *inp)`.

        This is `inet_addr` that says no in a number of its own rather
        than in a number that is also an address, which is the fix
        for that one's trouble:
        it cannot hand back an answer that is also an address. The
        bytes it puts down are the same bytes, in the same order.

        `inet_pton` is what came after it and is what new code is
        written with, being the one that speaks `AF_INET6` as well.
        This one is asked for `AF_INET` only, and is on both platforms
        though not in POSIX.
    """
    return external_call["inet_aton", Int32, c_ptr[UInt8], c_ptr[in_addr]](
        cp, inp
    )


def inet_ntoa(address: in_addr) -> c_ptr[UInt8]:
    """Libc POSIX `inet_ntoa` function.

    Description:
        Makes the four bytes of an IPv4 address printable again.

    Args:
        address: The address itself, by value and not pointed at.

    Returns:
        The address in numbers-and-dots, in a string libc owns, which
        is not freed and is overwritten by the next call.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/inet_addr.3.html).
        Fn signature: `char *inet_ntoa(struct in_addr in)`.

        This is `inet_addr` going the other way, and the round trip is
        what says the two of them agree: an address made printable and
        read back again is the address it was.

        What comes back is in storage libc holds, and every caller is
        handed the same place, so two answers cannot be held at once.
        `inet_ntop` is the one that takes a buffer of the caller's
        own, and is the one that speaks `AF_INET6` as well.
    """
    return external_call["inet_ntoa", c_ptr[UInt8], in_addr](address)


def inet_makeaddr(net: UInt32, host: UInt32) -> in_addr:
    """Libc BSD `inet_makeaddr` function.

    Description:
        Puts a network number and a host number together into one
        address, the old classful way.

    Args:
        net: The network part.
        host: The host part within it.

    Returns:
        The address, by value.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/inet_netof.3.html).
        Fn signature: `struct in_addr inet_makeaddr(in_addr_t net,
            in_addr_t host)`.

        This is the other end of `inet_netof` and `inet_lnaof`, which
        take an address apart into the same two numbers it is made
        of: `inet_makeaddr` puts them back together. All three are of
        the classful network's own reckoning, where how much of an
        address is network and how much is host is told by its first
        bits rather than by a mask, and all three are on both
        platforms though not in POSIX.

        `inet_addr` is what makes an address out of the whole of it
        written down, which is the way addresses are written now.
    """
    return external_call["inet_makeaddr", in_addr, UInt32, UInt32](net, host)


def inet_netof(address: in_addr) -> UInt32:
    """Libc BSD `inet_netof` function.

    Description:
        Takes the network part out of an address, the old classful
        way.

    Args:
        address: The address itself, by value and not pointed at.

    Returns:
        The network part, in the order this machine counts in.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/inet_netof.3.html).
        Fn signature: `in_addr_t inet_netof(struct in_addr in)`.

        `inet_lnaof` is the host part out of the same address and
        `inet_makeaddr` is the two parts put back together. Which
        bits are which is told by the address's own first bits —
        a class A address gives up eight, a class B sixteen, a class C
        twenty-four — which is why these are the classful network's
        own and not the way addresses are taken apart now.

        It is on both platforms, though not in POSIX.
    """
    return external_call["inet_netof", UInt32, in_addr](address)


def inet_lnaof(address: in_addr) -> UInt32:
    """Libc BSD `inet_lnaof` function.

    Description:
        Takes the host part out of an address, the old classful way.

    Args:
        address: The address itself, by value and not pointed at.

    Returns:
        The host part, in the order this machine counts in.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/inet_netof.3.html).
        Fn signature: `in_addr_t inet_lnaof(struct in_addr in)`.

        `inet_netof` is the network part out of the same address and
        `inet_makeaddr` is the two parts put back together, which is
        what makes these three a round trip: an address taken apart
        and put back is the address it was.

        Which bits are which is told by the address's own first bits,
        so what this answers for one address says nothing about what
        it answers for another. It is on both platforms, though not
        in POSIX.
    """
    return external_call["inet_lnaof", UInt32, in_addr](address)


def inet_nsap_addr(
    cp: c_ptr[UInt8], buf: c_ptr[UInt8], buflen: Int32
) -> c_uint:
    """Libc POSIX `inet_nsap_addr` function.

    Reference:
        https://man7.org/linux/man-pages/man3/inet_nsap_addr.3.html

    Description:
        Reads an OSI NSAP address written as hexadecimal digits and
        writes its bytes into `buf`. `inet_nsap_ntoa` is the other
        direction, and the pair is how an address is checked without
        writing down the spelling either platform chooses.

    Args:
        cp: The address as NUL-terminated hexadecimal text.
        buf: Where the bytes go. It has to have room for `buflen` of them.
        buflen: How many bytes `buf` holds.

    Returns:
        How many bytes the address took, or 0 when the text was not
        hexadecimal or would not fit.

    Notes:
        Fn signature:
        `unsigned int inet_nsap_addr(const char *cp, unsigned char *buf, int len)`.

        Unlike `inet_pton`, this one is about NSAP addresses and not
        IP ones. The two platforms do not agree on the text: one wants
        a `0x` prefix and dots between pairs of bytes, the other
        wants bare hex digits. So no test here writes an address down
        by hand. Feeding `inet_nsap_ntoa`'s answer back to this call
        is the question, and it is the same question on both.
    """
    return external_call[
        "inet_nsap_addr", c_uint, c_ptr[UInt8], c_ptr[UInt8], Int32
    ](cp, buf, buflen)


def inet_nsap_ntoa(
    nbytes: Int32, cp: c_ptr[UInt8], buf: c_ptr[UInt8]
) -> c_ptr[UInt8]:
    """Libc POSIX `inet_nsap_ntoa` function.

    Reference:
        https://man7.org/linux/man-pages/man3/inet_nsap_ntoa.3.html

    Description:
        Writes `nbytes` bytes of an OSI NSAP address out as
        hexadecimal text with dots between groups, the inverse of
        `inet_nsap_addr`.

    Args:
        nbytes: How many bytes to write out.
        cp: The bytes, as `inet_nsap_addr` produced them.
        buf: Where the text goes, NUL terminated. The longest form
            takes a little over twice `nbytes` bytes, with the dots.

    Returns:
        `buf`, or NULL where it could not be written.

    Notes:
        Fn signature:
        `char *inet_nsap_ntoa(int len, const unsigned char *cp, char *buf)`.

        The spelling is up to the platform, including whether a `0x`
        prefix is written and where the dots go, so no test here
        writes it down: feeding whatever this produces back to
        `inet_nsap_addr` has to give the same bytes, which is a
        stronger question than asking for one particular spelling.
    """
    return external_call[
        "inet_nsap_ntoa", c_ptr[UInt8], Int32, c_ptr[UInt8], c_ptr[UInt8]
    ](nbytes, cp, buf)


struct in6_addr:
    """A C `struct in6_addr`: the 16 bytes of an IPv6 address."""

    var _words: Array[UInt32, 4]

    def __init__(out self):
        self._words = Array[UInt32, 4](fill=0)


struct cmsghdr:
    """A C `struct cmsghdr`: the header on an ancillary message."""

    var _slots: Array[UInt64, 2]

    def __init__(out self):
        self._slots = Array[UInt64, 2](fill=0)


struct sockaddr_in:
    """A C `struct sockaddr_in`: an IPv4 socket address."""

    var _slots: Array[UInt64, 2]

    def __init__(out self):
        self._slots = Array[UInt64, 2](fill=0)


struct sockaddr_in6:
    """A C `struct sockaddr_in6`: an IPv6 socket address."""

    var _slots: Array[UInt64, 4]

    def __init__(out self):
        self._slots = Array[UInt64, 4](fill=0)


def inet6_opt_append(
    p0: c_ptr[c_void],
    p1: UInt32,
    p2: c_int,
    p3: UInt8,
    p4: UInt32,
    p5: UInt8,
    p6: c_ptr[c_ptr[c_void]],
) -> c_int:
    """Libc C function `inet6_opt_append`.

    Prototype:
        int inet6_opt_append(void *, socklen_t, int, uint8_t, socklen_t, uint8_t, void **)

    Description:
        An IPv6 extension-header or routing-header operation from the socket options interface.

    Args:
        p0: The void * C takes.
        p1: The socklen_t C takes.
        p2: The int C takes.
        p3: The uint8_t C takes.
        p4: The socklen_t C takes.
        p5: The uint8_t C takes.
        p6: The void ** C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "inet6_opt_append",
            c_int,
            c_ptr[c_void],
            UInt32,
            c_int,
            UInt8,
            UInt32,
            UInt8,
            c_ptr[c_ptr[c_void]],
        ](p0, p1, p2, p3, p4, p5, p6)
    else:
        return Int32(-1)


def inet6_opt_find(
    p0: c_ptr[c_void],
    p1: UInt32,
    p2: c_int,
    p3: UInt8,
    p4: c_ptr[UInt32],
    p5: c_ptr[c_ptr[c_void]],
) -> c_int:
    """Libc C function `inet6_opt_find`.

    Prototype:
        int inet6_opt_find(void *, socklen_t, int, uint8_t, socklen_t *, void **)

    Description:
        An IPv6 extension-header or routing-header operation from the socket options interface.

    Args:
        p0: The void * C takes.
        p1: The socklen_t C takes.
        p2: The int C takes.
        p3: The uint8_t C takes.
        p4: The socklen_t * C takes.
        p5: The void ** C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "inet6_opt_find",
            c_int,
            c_ptr[c_void],
            UInt32,
            c_int,
            UInt8,
            c_ptr[UInt32],
            c_ptr[c_ptr[c_void]],
        ](p0, p1, p2, p3, p4, p5)
    else:
        return Int32(-1)


def inet6_opt_finish(p0: c_ptr[c_void], p1: UInt32, p2: c_int) -> c_int:
    """Libc C function `inet6_opt_finish`.

    Prototype:
        int inet6_opt_finish(void *, socklen_t, int)

    Description:
        An IPv6 extension-header or routing-header operation from the socket options interface.

    Args:
        p0: The void * C takes.
        p1: The socklen_t C takes.
        p2: The int C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "inet6_opt_finish", c_int, c_ptr[c_void], UInt32, c_int
        ](p0, p1, p2)
    else:
        return Int32(-1)


def inet6_opt_get_val(
    p0: c_ptr[c_void], p1: c_int, p2: c_ptr[c_void], p3: UInt32
) -> c_int:
    """Libc C function `inet6_opt_get_val`.

    Prototype:
        int inet6_opt_get_val(void *, int, void *, socklen_t)

    Description:
        An IPv6 extension-header or routing-header operation from the socket options interface.

    Args:
        p0: The void * C takes.
        p1: The int C takes.
        p2: The void * C takes.
        p3: The socklen_t C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "inet6_opt_get_val",
            c_int,
            c_ptr[c_void],
            c_int,
            c_ptr[c_void],
            UInt32,
        ](p0, p1, p2, p3)
    else:
        return Int32(-1)


def inet6_opt_init(p0: c_ptr[c_void], p1: UInt32) -> c_int:
    """Libc C function `inet6_opt_init`.

    Prototype:
        int inet6_opt_init(void *, socklen_t)

    Description:
        An IPv6 extension-header or routing-header operation from the socket options interface.

    Args:
        p0: The void * C takes.
        p1: The socklen_t C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["inet6_opt_init", c_int, c_ptr[c_void], UInt32](
            p0, p1
        )
    else:
        return Int32(-1)


def inet6_opt_next(
    p0: c_ptr[c_void],
    p1: UInt32,
    p2: c_int,
    p3: c_ptr[UInt8],
    p4: c_ptr[UInt32],
    p5: c_ptr[c_ptr[c_void]],
) -> c_int:
    """Libc C function `inet6_opt_next`.

    Prototype:
        int inet6_opt_next(void *, socklen_t, int, uint8_t *, socklen_t *, void **)

    Description:
        An IPv6 extension-header or routing-header operation from the socket options interface.

    Args:
        p0: The void * C takes.
        p1: The socklen_t C takes.
        p2: The int C takes.
        p3: The uint8_t * C takes.
        p4: The socklen_t * C takes.
        p5: The void ** C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "inet6_opt_next",
            c_int,
            c_ptr[c_void],
            UInt32,
            c_int,
            c_ptr[UInt8],
            c_ptr[UInt32],
            c_ptr[c_ptr[c_void]],
        ](p0, p1, p2, p3, p4, p5)
    else:
        return Int32(-1)


def inet6_opt_set_val(
    p0: c_ptr[c_void], p1: c_int, p2: c_ptr[c_void], p3: UInt32
) -> c_int:
    """Libc C function `inet6_opt_set_val`.

    Prototype:
        int inet6_opt_set_val(void *, int, void *, socklen_t)

    Description:
        An IPv6 extension-header or routing-header operation from the socket options interface.

    Args:
        p0: The void * C takes.
        p1: The int C takes.
        p2: The void * C takes.
        p3: The socklen_t C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "inet6_opt_set_val",
            c_int,
            c_ptr[c_void],
            c_int,
            c_ptr[c_void],
            UInt32,
        ](p0, p1, p2, p3)
    else:
        return Int32(-1)


def inet6_option_alloc(
    p0: c_ptr[cmsghdr], p1: c_int, p2: c_int, p3: c_int
) -> c_ptr[UInt8]:
    """Libc C function `inet6_option_alloc`.

    Prototype:
        uint8_t * inet6_option_alloc(struct cmsghdr *, int, int, int)

    Description:
        An IPv6 extension-header or routing-header operation from the socket options interface.

    Args:
        p0: The struct cmsghdr * C takes.
        p1: The int C takes.
        p2: The int C takes.
        p3: The int C takes.

    Returns:
        The room C wrote into, or null on error.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with null_ptr[UInt8]() and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "inet6_option_alloc",
            c_ptr[UInt8],
            c_ptr[cmsghdr],
            c_int,
            c_int,
            c_int,
        ](p0, p1, p2, p3)
    else:
        return null_ptr[UInt8]()


def inet6_option_append(
    p0: c_ptr[cmsghdr], p1: c_ptr[UInt8], p2: c_int, p3: c_int
) -> c_int:
    """Libc C function `inet6_option_append`.

    Prototype:
        int inet6_option_append(struct cmsghdr *, const uint8_t *, int, int)

    Description:
        An IPv6 extension-header or routing-header operation from the socket options interface.

    Args:
        p0: The struct cmsghdr * C takes.
        p1: The const uint8_t * C takes.
        p2: The int C takes.
        p3: The int C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "inet6_option_append",
            c_int,
            c_ptr[cmsghdr],
            c_ptr[UInt8],
            c_int,
            c_int,
        ](p0, p1, p2, p3)
    else:
        return Int32(-1)


def inet6_option_find(
    p0: c_ptr[cmsghdr], p1: c_ptr[c_ptr[UInt8]], p2: c_int
) -> c_int:
    """Libc C function `inet6_option_find`.

    Prototype:
        int inet6_option_find(const struct cmsghdr *, uint8_t **, int)

    Description:
        An IPv6 extension-header or routing-header operation from the socket options interface.

    Args:
        p0: The const struct cmsghdr * C takes.
        p1: The uint8_t ** C takes.
        p2: The int C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "inet6_option_find",
            c_int,
            c_ptr[cmsghdr],
            c_ptr[c_ptr[UInt8]],
            c_int,
        ](p0, p1, p2)
    else:
        return Int32(-1)


def inet6_option_init(
    p0: c_ptr[c_void], p1: c_ptr[c_ptr[cmsghdr]], p2: c_int
) -> c_int:
    """Libc C function `inet6_option_init`.

    Prototype:
        int inet6_option_init(void *, struct cmsghdr **, int)

    Description:
        An IPv6 extension-header or routing-header operation from the socket options interface.

    Args:
        p0: The void * C takes.
        p1: The struct cmsghdr ** C takes.
        p2: The int C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "inet6_option_init",
            c_int,
            c_ptr[c_void],
            c_ptr[c_ptr[cmsghdr]],
            c_int,
        ](p0, p1, p2)
    else:
        return Int32(-1)


def inet6_option_next(p0: c_ptr[cmsghdr], p1: c_ptr[c_ptr[UInt8]]) -> c_int:
    """Libc C function `inet6_option_next`.

    Prototype:
        int inet6_option_next(const struct cmsghdr *, uint8_t **)

    Description:
        An IPv6 extension-header or routing-header operation from the socket options interface.

    Args:
        p0: The const struct cmsghdr * C takes.
        p1: The uint8_t ** C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "inet6_option_next", c_int, c_ptr[cmsghdr], c_ptr[c_ptr[UInt8]]
        ](p0, p1)
    else:
        return Int32(-1)


def inet6_option_space(p0: c_int) -> c_int:
    """Libc C function `inet6_option_space`.

    Prototype:
        int inet6_option_space(int)

    Description:
        An IPv6 extension-header or routing-header operation from the socket options interface.

    Args:
        p0: The int C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["inet6_option_space", c_int, c_int](p0)
    else:
        return Int32(-1)


def inet6_rth_add(p0: c_ptr[c_void], p1: c_ptr[in6_addr]) -> c_int:
    """Libc C function `inet6_rth_add`.

    Prototype:
        int inet6_rth_add(void *, const struct in6_addr *)

    Description:
        An IPv6 extension-header or routing-header operation from the socket options interface.

    Args:
        p0: The void * C takes.
        p1: The const struct in6_addr * C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "inet6_rth_add", c_int, c_ptr[c_void], c_ptr[in6_addr]
        ](p0, p1)
    else:
        return Int32(-1)


def inet6_rth_getaddr(p0: c_ptr[c_void], p1: c_int) -> c_ptr[in6_addr]:
    """Libc C function `inet6_rth_getaddr`.

    Prototype:
        struct in6_addr * inet6_rth_getaddr(const void *, int)

    Description:
        An IPv6 extension-header or routing-header operation from the socket options interface.

    Args:
        p0: The const void * C takes.
        p1: The int C takes.

    Returns:
        The room C wrote into, or null on error.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with null_ptr[in6_addr]() and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "inet6_rth_getaddr", c_ptr[in6_addr], c_ptr[c_void], c_int
        ](p0, p1)
    else:
        return null_ptr[in6_addr]()


def inet6_rth_init(
    p0: c_ptr[c_void], p1: UInt32, p2: c_int, p3: c_int
) -> c_ptr[c_void]:
    """Libc C function `inet6_rth_init`.

    Prototype:
        void * inet6_rth_init(void *, socklen_t, int, int)

    Description:
        An IPv6 extension-header or routing-header operation from the socket options interface.

    Args:
        p0: The void * C takes.
        p1: The socklen_t C takes.
        p2: The int C takes.
        p3: The int C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with null_ptr[c_void]() and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "inet6_rth_init", c_ptr[c_void], c_ptr[c_void], UInt32, c_int, c_int
        ](p0, p1, p2, p3)
    else:
        return null_ptr[c_void]()


def inet6_rth_reverse(p0: c_ptr[c_void], p1: c_ptr[c_void]) -> c_int:
    """Libc C function `inet6_rth_reverse`.

    Prototype:
        int inet6_rth_reverse(const void *, void *)

    Description:
        An IPv6 extension-header or routing-header operation from the socket options interface.

    Args:
        p0: The const void * C takes.
        p1: The void * C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "inet6_rth_reverse", c_int, c_ptr[c_void], c_ptr[c_void]
        ](p0, p1)
    else:
        return Int32(-1)


def inet6_rth_segments(p0: c_ptr[c_void]) -> c_int:
    """Libc C function `inet6_rth_segments`.

    Prototype:
        int inet6_rth_segments(const void *)

    Description:
        An IPv6 extension-header or routing-header operation from the socket options interface.

    Args:
        p0: The const void * C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["inet6_rth_segments", c_int, c_ptr[c_void]](p0)
    else:
        return Int32(-1)


def inet6_rth_space(p0: c_int, p1: c_int) -> UInt32:
    """Libc C function `inet6_rth_space`.

    Prototype:
        socklen_t inet6_rth_space(int, int)

    Description:
        An IPv6 extension-header or routing-header operation from the socket options interface.

    Args:
        p0: The int C takes.
        p1: The int C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with UInt32(0) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["inet6_rth_space", UInt32, c_int, c_int](p0, p1)
    else:
        return UInt32(0)


def bindresvport(p0: c_int, p1: c_ptr[sockaddr_in]) -> c_int:
    """Libc C function `bindresvport`.

    Prototype:
        int bindresvport(int, struct sockaddr_in *)

    Description:
        Binds a socket to a privileged port.

    Args:
        p0: The int C takes.
        p1: The struct sockaddr_in * C takes.

    Returns:
        Zero on success, -1 on error.

    """
    return external_call["bindresvport", c_int, c_int, c_ptr[sockaddr_in]](
        p0, p1
    )


def isfdtype(p0: c_int, p1: c_int) -> c_int:
    """Libc C function `isfdtype`.

    Prototype:
        int isfdtype(int, int)

    Description:
        Says whether a descriptor is of the given file type.

    Args:
        p0: The int C takes.
        p1: The int C takes.

    Returns:
        Non-zero when it is, zero otherwise.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["isfdtype", c_int, c_int, c_int](p0, p1)
    else:
        return Int32(-1)


def getsourcefilter(
    p0: c_int,
    p1: UInt32,
    p2: c_ptr[socketaddr],
    p3: UInt32,
    p4: c_ptr[UInt32],
    p5: c_ptr[UInt32],
    p6: c_ptr[sockaddr_storage],
) -> c_int:
    """Libc C function `getsourcefilter`.

    Prototype:
        int getsourcefilter(int, uint32_t, const struct sockaddr *, socklen_t, uint32_t *, uint32_t *, struct sockaddr_storage *)

    Description:
        Reads the multicast source filter of a socket.

    Args:
        p0: The int C takes.
        p1: The uint32_t C takes.
        p2: The const struct sockaddr * C takes.
        p3: The socklen_t C takes.
        p4: The uint32_t * C takes.
        p5: The uint32_t * C takes.
        p6: The struct sockaddr_storage * C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "getsourcefilter",
            c_int,
            c_int,
            UInt32,
            c_ptr[socketaddr],
            UInt32,
            c_ptr[UInt32],
            c_ptr[UInt32],
            c_ptr[sockaddr_storage],
        ](p0, p1, p2, p3, p4, p5, p6)
    else:
        return Int32(-1)


struct sockaddr_storage:
    """A C `struct sockaddr_storage`: room for any socket address."""

    var _slots: Array[UInt64, 16]

    def __init__(out self):
        self._slots = Array[UInt64, 16](fill=0)


def setsourcefilter(
    p0: c_int,
    p1: UInt32,
    p2: c_ptr[socketaddr],
    p3: UInt32,
    p4: UInt32,
    p5: UInt32,
    p6: c_ptr[sockaddr_storage],
) -> c_int:
    """Libc C function `setsourcefilter`.

    Prototype:
        int setsourcefilter(int, uint32_t, const struct sockaddr *, socklen_t, uint32_t, uint32_t, const struct sockaddr_storage *)

    Description:
        Sets the multicast source filter of a socket.

    Args:
        p0: The int C takes.
        p1: The uint32_t C takes.
        p2: The const struct sockaddr * C takes.
        p3: The socklen_t C takes.
        p4: The uint32_t C takes.
        p5: The uint32_t C takes.
        p6: The const struct sockaddr_storage * C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "setsourcefilter",
            c_int,
            c_int,
            UInt32,
            c_ptr[socketaddr],
            UInt32,
            UInt32,
            UInt32,
            c_ptr[sockaddr_storage],
        ](p0, p1, p2, p3, p4, p5, p6)
    else:
        return Int32(-1)


def rcmd(
    p0: c_ptr[c_ptr[UInt8]],
    p1: c_ushort,
    p2: c_ptr[UInt8],
    p3: c_ptr[UInt8],
    p4: c_ptr[UInt8],
    p5: c_ptr[c_int],
) -> c_int:
    """Libc C function `rcmd`.

    Prototype:
        int rcmd(char **, short unsigned int, const char *, const char *, const char *, int *)

    Description:
        Executes a command on a remote host.

    Args:
        p0: The char ** C takes.
        p1: The short unsigned int C takes.
        p2: The const char * C takes.
        p3: The const char * C takes.
        p4: The const char * C takes.
        p5: The int * C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "rcmd",
            c_int,
            c_ptr[c_ptr[UInt8]],
            c_ushort,
            c_ptr[UInt8],
            c_ptr[UInt8],
            c_ptr[UInt8],
            c_ptr[c_int],
        ](p0, p1, p2, p3, p4, p5)
    else:
        return Int32(-1)


def rcmd_af(
    p0: c_ptr[c_ptr[UInt8]],
    p1: c_ushort,
    p2: c_ptr[UInt8],
    p3: c_ptr[UInt8],
    p4: c_ptr[UInt8],
    p5: c_ptr[c_int],
    p6: UInt16,
) -> c_int:
    """Libc C function `rcmd_af`.

    Prototype:
        int rcmd_af(char **, short unsigned int, const char *, const char *, const char *, int *, sa_family_t)

    Description:
        Executes a command on a remote host with an address family.

    Args:
        p0: The char ** C takes.
        p1: The short unsigned int C takes.
        p2: The const char * C takes.
        p3: The const char * C takes.
        p4: The const char * C takes.
        p5: The int * C takes.
        p6: The sa_family_t C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "rcmd_af",
            c_int,
            c_ptr[c_ptr[UInt8]],
            c_ushort,
            c_ptr[UInt8],
            c_ptr[UInt8],
            c_ptr[UInt8],
            c_ptr[c_int],
            UInt16,
        ](p0, p1, p2, p3, p4, p5, p6)
    else:
        return Int32(-1)


def rexec(
    p0: c_ptr[c_ptr[UInt8]],
    p1: c_int,
    p2: c_ptr[UInt8],
    p3: c_ptr[UInt8],
    p4: c_ptr[UInt8],
    p5: c_ptr[c_int],
) -> c_int:
    """Libc C function `rexec`.

    Prototype:
        int rexec(char **, int, const char *, const char *, const char *, int *)

    Description:
        Executes a command on a remote host with authentication.

    Args:
        p0: The char ** C takes.
        p1: The int C takes.
        p2: The const char * C takes.
        p3: The const char * C takes.
        p4: The const char * C takes.
        p5: The int * C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "rexec",
            c_int,
            c_ptr[c_ptr[UInt8]],
            c_int,
            c_ptr[UInt8],
            c_ptr[UInt8],
            c_ptr[UInt8],
            c_ptr[c_int],
        ](p0, p1, p2, p3, p4, p5)
    else:
        return Int32(-1)


def rexec_af(
    p0: c_ptr[c_ptr[UInt8]],
    p1: c_int,
    p2: c_ptr[UInt8],
    p3: c_ptr[UInt8],
    p4: c_ptr[UInt8],
    p5: c_ptr[c_int],
    p6: UInt16,
) -> c_int:
    """Libc C function `rexec_af`.

    Prototype:
        int rexec_af(char **, int, const char *, const char *, const char *, int *, sa_family_t)

    Description:
        Executes a command on a remote host with authentication and an address family.

    Args:
        p0: The char ** C takes.
        p1: The int C takes.
        p2: The const char * C takes.
        p3: The const char * C takes.
        p4: The const char * C takes.
        p5: The int * C takes.
        p6: The sa_family_t C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "rexec_af",
            c_int,
            c_ptr[c_ptr[UInt8]],
            c_int,
            c_ptr[UInt8],
            c_ptr[UInt8],
            c_ptr[UInt8],
            c_ptr[c_int],
            UInt16,
        ](p0, p1, p2, p3, p4, p5, p6)
    else:
        return Int32(-1)


def iruserok(
    p0: UInt32, p1: c_int, p2: c_ptr[UInt8], p3: c_ptr[UInt8]
) -> c_int:
    """Libc C function `iruserok`.

    Prototype:
        int iruserok(uint32_t, int, const char *, const char *)

    Description:
        Checks a remote host's IPv4 address against the local trust file.

    Args:
        p0: The uint32_t C takes.
        p1: The int C takes.
        p2: The const char * C takes.
        p3: The const char * C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "iruserok", c_int, UInt32, c_int, c_ptr[UInt8], c_ptr[UInt8]
        ](p0, p1, p2, p3)
    else:
        return Int32(-1)


def iruserok_af(
    p0: c_ptr[c_void], p1: c_int, p2: c_ptr[UInt8], p3: c_ptr[UInt8], p4: UInt16
) -> c_int:
    """Libc C function `iruserok_af`.

    Prototype:
        int iruserok_af(const void *, int, const char *, const char *, sa_family_t)

    Description:
        Checks a remote host's address against the local trust file.

    Args:
        p0: The const void * C takes.
        p1: The int C takes.
        p2: The const char * C takes.
        p3: The const char * C takes.
        p4: The sa_family_t C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "iruserok_af",
            c_int,
            c_ptr[c_void],
            c_int,
            c_ptr[UInt8],
            c_ptr[UInt8],
            UInt16,
        ](p0, p1, p2, p3, p4)
    else:
        return Int32(-1)


def ruserok(
    p0: c_ptr[UInt8], p1: c_int, p2: c_ptr[UInt8], p3: c_ptr[UInt8]
) -> c_int:
    """Libc C function `ruserok`.

    Prototype:
        int ruserok(const char *, int, const char *, const char *)

    Description:
        Checks a remote host name against the local trust file.

    Args:
        p0: The const char * C takes.
        p1: The int C takes.
        p2: The const char * C takes.
        p3: The const char * C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "ruserok", c_int, c_ptr[UInt8], c_int, c_ptr[UInt8], c_ptr[UInt8]
        ](p0, p1, p2, p3)
    else:
        return Int32(-1)


def ruserok_af(
    p0: c_ptr[UInt8], p1: c_int, p2: c_ptr[UInt8], p3: c_ptr[UInt8], p4: UInt16
) -> c_int:
    """Libc C function `ruserok_af`.

    Prototype:
        int ruserok_af(const char *, int, const char *, const char *, sa_family_t)

    Description:
        Checks a remote host name against the local trust file with an address family.

    Args:
        p0: The const char * C takes.
        p1: The int C takes.
        p2: The const char * C takes.
        p3: The const char * C takes.
        p4: The sa_family_t C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "ruserok_af",
            c_int,
            c_ptr[UInt8],
            c_int,
            c_ptr[UInt8],
            c_ptr[UInt8],
            UInt16,
        ](p0, p1, p2, p3, p4)
    else:
        return Int32(-1)


def rresvport(p0: c_ptr[c_int]) -> c_int:
    """Libc C function `rresvport`.

    Prototype:
        int rresvport(int *)

    Description:
        Obtains a socket bound to a privileged port.

    Args:
        p0: The int * C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["rresvport", c_int, c_ptr[c_int]](p0)
    else:
        return Int32(-1)


def rresvport_af(p0: c_ptr[c_int], p1: UInt16) -> c_int:
    """Libc C function `rresvport_af`.

    Prototype:
        int rresvport_af(int *, sa_family_t)

    Description:
        Obtains a socket bound to a privileged port in an address family.

    Args:
        p0: The int * C takes.
        p1: The sa_family_t C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["rresvport_af", c_int, c_ptr[c_int], UInt16](
            p0, p1
        )
    else:
        return Int32(-1)
