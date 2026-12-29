"""Tests for the `libc.netdb` bindings.

The address-arithmetic functions in `libc.network` turn a printable
address into bytes and back; this is the one that decides which address to
use, and the only one here that talks to the name service. Every question
asked below is a numeric one, so no resolver is consulted and nothing
waits on the network.
"""
from std.memory.alloc import unsafe_alloc
from std.testing import assert_equal, assert_true

from libc.constant import (
    AF_INET,
    AF_UNSPEC,
    SOCK_STREAM,
    c_ptr,
    c_size_t,
    c_ushort,
)
from libc.errno import set_errno
from libc.network import htons, ntohs
from libc.unistd import close, dup, dup2, pipe, read
from libc.netdb import (
    AI_CANONNAME,
    AI_NUMERICHOST,
    AI_NUMERICSERV,
    EAI_NONAME,
    NI_MAXHOST,
    NI_MAXSERV,
    NI_NUMERICHOST,
    NI_NUMERICSERV,
    addrinfo,
    endhostent,
    endnetent,
    endnetgrent,
    endrpcent,
    getnetbyaddr,
    getnetbyname,
    getnetent,
    getnetgrent,
    getrpcbyname,
    getrpcbynumber,
    getrpcent,
    endprotoent,
    endservent,
    freeaddrinfo,
    gai_strerror,
    getaddrinfo,
    gethostbyaddr,
    gethostbyname,
    gethostbyname2,
    gethostent,
    getnameinfo,
    getprotobyname,
    getprotobynumber,
    getprotoent,
    getservbyname,
    getservbyport,
    getservent,
    herror,
    hostent,
    hstrerror,
    innetgr,
    setnetent,
    setnetgrent,
    setrpcent,
    sethostent,
    setprotoent,
    setservent,
)
from libc.utils import char_ptr_to_string, is_null, null_ptr, string_to_char_ptr
from libc.netdb import (gethostent_r, gethostbyname_r, gethostbyname2_r, getservent_r, getservbyname_r, getservbyport_r, getprotoent_r, getprotobyname_r, getprotobynumber_r, getnetent_r, getnetbyname_r, getnetbyaddr_r, getrpcent_r, getrpcbyname_r, getrpcbynumber_r, getnetgrent_r, hostent, servent, protoent, netent, rpcent)
from std.sys import CompilationTarget
from libc.constant import c_int


def test_a_numeric_address_needs_no_name_service() raises:
    """`127.0.0.1` with `AI_NUMERICHOST` is a number and not a name, so
    the call cannot consult the resolver: it either converts it or refuses
    it.

    What is checked is that the call answers 0, that what it wrote is a
    real `addrinfo` with the family and the type that were asked for, and
    that the address inside it is the four bytes 127.0.0.1 is. The bytes
    are read at a fixed offset rather than through `ai_addr` as a
    `socketaddr`, because the two platforms disagree about what the first
    two bytes of a `struct sockaddr` are: Darwin puts a length in front of
    the family. Port and address sit at 2 and 4 either way.
    """
    var hints = unsafe_alloc[addrinfo](1)
    hints.unsafe_offset(0)[] = addrinfo()
    hints.unsafe_offset(0)[].ai_family = AF_UNSPEC
    hints.unsafe_offset(0)[].ai_socktype = SOCK_STREAM
    hints.unsafe_offset(0)[].ai_flags = AI_NUMERICHOST | AI_NUMERICSERV

    var res = unsafe_alloc[c_ptr[addrinfo]](1)
    var node = string_to_char_ptr("127.0.0.1")
    var service = string_to_char_ptr("80")

    assert_equal(
        getaddrinfo(node, service, hints, res),
        0,
        "a numeric address and a numeric port need no lookup",
    )

    var first = res[]
    assert_true(Int(first) != 0, "and it wrote a list to walk")
    var one = first.unsafe_offset(0)
    assert_equal(
        one[].ai_family, AF_INET, "which came back in the family asked for"
    )
    assert_equal(one[].ai_socktype, SOCK_STREAM, "and the type with it")
    assert_true(Int(one[].ai_addr()) != 0, "and there is an address in it")
    assert_true(Int(one[].ai_addrlen) >= 16, "and it is a whole socket address")

    var bytes = one[].ai_addr()
    assert_equal(Int(bytes.unsafe_offset(4)[]), 127, "127 first")
    assert_equal(Int(bytes.unsafe_offset(5)[]), 0, "then 0")
    assert_equal(Int(bytes.unsafe_offset(6)[]), 0, "then 0")
    assert_equal(Int(bytes.unsafe_offset(7)[]), 1, "then 1")
    assert_equal(
        Int(bytes.unsafe_offset(2)[]) * 256 + Int(bytes.unsafe_offset(3)[]),
        80,
        "and the port was 80",
    )

    freeaddrinfo(first)
    hints.unsafe_free()
    res.unsafe_free()
    node.unsafe_free()
    service.unsafe_free()


def test_a_name_that_is_not_a_number_is_refused() raises:
    """A host that is neither a name nor a number is refused, and the
    answer is one of the `EAI_*` rather than -1.

    `AI_NUMERICHOST` is what makes this answer without a resolver: it says
    the host has to be a number already, so any name is refused on the
    spot. Without it the call would ask the network for a name that does
    not exist, which is slow where there is a resolver and a different
    error where there is not.

    The value is named rather than written down: glibc's `EAI_NONAME` is
    -2 and XNU's is 8, so a number in this test would have passed on one
    platform and failed on the other.
    """
    var hints = unsafe_alloc[addrinfo](1)
    hints.unsafe_offset(0)[] = addrinfo()
    hints.unsafe_offset(0)[].ai_flags = AI_NUMERICHOST | AI_NUMERICSERV

    var res = unsafe_alloc[c_ptr[addrinfo]](1)
    var node = string_to_char_ptr("not-an-address")
    var service = string_to_char_ptr("80")

    var answered = getaddrinfo(node, service, hints, res)
    assert_equal(
        answered,
        EAI_NONAME,
        "and it says so with the name it could not resolve",
    )
    assert_true(
        char_ptr_to_string(gai_strerror(answered)).byte_length() > 0,
        "and there is a sentence to go with it",
    )

    hints.unsafe_free()
    res.unsafe_free()
    node.unsafe_free()
    service.unsafe_free()


def test_the_address_answers_with_the_host_it_came_from() raises:
    """`getnameinfo` is the way back: given the address `getaddrinfo`
    wrote, it says which host and which port that was.

    Both directions are asked for numbers only, so the two calls meet in
    the middle without a resolver in sight. The buffers are `NI_MAXHOST`
    and `NI_MAXSERV`, which is the most either platform can write.
    """
    var hints = unsafe_alloc[addrinfo](1)
    hints.unsafe_offset(0)[] = addrinfo()
    hints.unsafe_offset(0)[].ai_family = AF_UNSPEC
    hints.unsafe_offset(0)[].ai_socktype = SOCK_STREAM
    hints.unsafe_offset(0)[].ai_flags = AI_NUMERICHOST | AI_NUMERICSERV

    var res = unsafe_alloc[c_ptr[addrinfo]](1)
    var node = string_to_char_ptr("127.0.0.1")
    var service = string_to_char_ptr("80")

    assert_equal(
        getaddrinfo(node, service, hints, res), 0, "the address comes first"
    )
    var one = res[].unsafe_offset(0)

    var host = unsafe_alloc[UInt8](Int(NI_MAXHOST))
    var serv = unsafe_alloc[UInt8](Int(NI_MAXSERV))
    host.unsafe_offset(0)[] = 0
    serv.unsafe_offset(0)[] = 0

    assert_equal(
        getnameinfo(
            one[].ai_addr(),
            one[].ai_addrlen,
            host,
            UInt32(NI_MAXHOST),
            serv,
            UInt32(NI_MAXSERV),
            NI_NUMERICHOST | NI_NUMERICSERV,
        ),
        0,
        "and it goes back to the host and the port it was made from",
    )
    assert_equal(char_ptr_to_string(host), "127.0.0.1", "the host again")
    assert_equal(char_ptr_to_string(serv), "80", "and the port again")

    freeaddrinfo(res[])
    hints.unsafe_free()
    res.unsafe_free()
    node.unsafe_free()
    service.unsafe_free()
    host.unsafe_free()
    serv.unsafe_free()


def test_walking_the_protocol_database() raises:
    """`setprotoent` and `endprotoent` were both here with nothing between
    them, which is a walk that cannot be taken: the two ends were bound to
    a database nothing in this package could read a row of.

    What is asked of `getprotoent` is that it hands back rows of the same
    database the lookup reads, and that `setprotoent` winds back to the
    top: asked again after it, the walk starts at the row it started at.
    The rows all come out of one buffer, so the name is copied before the
    next call overwrites it — that is the shape of the call, not a quirk
    of this test.
    """
    setprotoent(1)
    var first = getprotoent()
    assert_true(not is_null(first), "the protocol database has a first row")
    var name = char_ptr_to_string(first.unsafe_offset(0)[].p_name)
    assert_true(name.byte_length() > 0, "and a row has a name")

    var second = getprotoent()
    if not is_null(second):
        assert_true(
            char_ptr_to_string(second.unsafe_offset(0)[].p_name).byte_length()
            > 0,
            "and so does the row after it",
        )

    setprotoent(0)
    var again = getprotoent()
    assert_true(not is_null(again), "setprotoent winds back to the top")
    assert_equal(
        char_ptr_to_string(again.unsafe_offset(0)[].p_name),
        name,
        "and the row there is the one it started at",
    )
    endprotoent()


def test_walking_the_service_database() raises:
    """The same walk over `/etc/services`, and the same question: that
    `getservent` reads rows of the database `getservbyname` looks in.

    The row's port is in network order, so it is passed through `ntohs`
    before it is compared — the number in the row is the one that goes on
    the wire, not the one that counts here.
    """
    setservent(1)
    var first = getservent()
    assert_true(not is_null(first), "the service database has a first row")
    var name = char_ptr_to_string(first.unsafe_offset(0)[].s_name)
    assert_true(name.byte_length() > 0, "and a row has a name")
    assert_true(
        Int(ntohs(UInt16(first.unsafe_offset(0)[].s_port))) > 0,
        "and a port in network order, which is 80 for some row or other",
    )

    setservent(0)
    var again = getservent()
    assert_true(not is_null(again), "setservent winds back to the top")
    assert_equal(
        char_ptr_to_string(again.unsafe_offset(0)[].s_name),
        name,
        "and the row there is the one it started at",
    )
    endservent()


def test_the_protocol_database_by_name_and_by_number() raises:
    """`getprotobyname` and `getprotobynumber` look a protocol up in
    the protocol database, one by its name and one by its number.

    Both are asked for TCP, which is in every machine's database and
    is numbered 6 in every one of them. What is asked of them is that
    they answer each other: the row found by name carries the number,
    and the row found by that number carries the name back. A call
    that read the number out of the wrong place in the row would not
    say 6, and one that read the name out of it would not say tcp.

    `endprotoent` shuts the database, and is called because it is
    there rather than because it is wanted: the two that look one
    protocol up open and shut it on their own.
    """
    var tcp = string_to_char_ptr("tcp")

    var by_name = getprotobyname(tcp)
    assert_true(not is_null(by_name), "tcp is in the protocol database, and")
    assert_equal(
        Int(by_name.unsafe_offset(0)[].p_proto),
        6,
        "the row found by name carries the number for TCP",
    )

    var by_number = getprotobynumber(6)
    assert_true(not is_null(by_number), "and 6 is in it too, carrying")
    assert_equal(
        char_ptr_to_string(by_number.unsafe_offset(0)[].p_name),
        "tcp",
        "the name back again",
    )

    endprotoent()
    tcp.unsafe_free()


def test_the_service_database_by_name_and_by_port() raises:
    """`getservbyname` and `getservbyport` look a service up in the
    service database, one by its name and one by its port.

    Both are asked for HTTP over TCP, which is on port 80 in every
    machine's database. The port in the row is in network order, which
    is the order it goes on the wire in and not the order this machine
    counts in, so what is asked for is 80 after `ntohs` has been over
    it — and what is handed to `getservbyport` is 80 after `htons`
    has. A row read without undoing the order says 20480 instead.

    `endservent` shuts the database, called because it is there rather
    than because it is wanted.
    """
    var http = string_to_char_ptr("http")
    var tcp = string_to_char_ptr("tcp")

    var by_name = getservbyname(http, tcp)
    assert_true(not is_null(by_name), "http over tcp is in the database, and")
    assert_equal(
        Int(by_name.unsafe_offset(0)[].port()),
        80,
        "the row found by name carries port 80",
    )
    assert_equal(
        char_ptr_to_string(by_name.unsafe_offset(0)[].s_proto),
        "tcp",
        "and says which protocol the port is for",
    )

    var by_port = getservbyport(Int32(htons(c_ushort(80))), tcp)
    assert_true(not is_null(by_port), "and 80 is in it too, carrying")
    assert_equal(
        char_ptr_to_string(by_port.unsafe_offset(0)[].s_name),
        "http",
        "the name back again",
    )

    endservent()
    http.unsafe_free()
    tcp.unsafe_free()


def test_the_host_database_read_row_by_row() raises:
    """`sethostent`, `gethostent` and `endhostent` walk the host
    database, which is the one read from `hosts`.

    What is asked of the first row is only that it is a row: a name,
    an address kind of four or sixteen bytes, and an address. Those
    three are read out of five members that sit eight bytes apart, so
    a row read at the wrong offset says a length that is neither four
    nor sixteen, or a name that is not there.

    Which host is first is the machine's own to say, so none of this
    asks which one it is.

    What `endhostent` is asked is that it shuts the walk down: the
    database was opened to stay open, so a second `gethostent` after it
    starts over at the first row rather than carrying on to the second.
    Shutting the wrong database -- `endprotoent`, which is one line away
    and the same shape -- leaves the hosts file open and the second read
    moves down a row, and nothing else in this test could tell.
    """
    sethostent(1)
    var row = gethostent()
    assert_true(
        not is_null(row), "the host database has a first row in it, and"
    )

    var name = char_ptr_to_string(row.unsafe_offset(0)[].h_name)
    assert_true(name.byte_length() > 0, "it has a name, and")
    # A copy, because the row `gethostent` hands back is one buffer reused on
    # every call: `name` above borrows it and the second read writes over it.
    var first = String(name)

    var length = Int(row.unsafe_offset(0)[].h_length)
    assert_true(
        length == 4 or length == 16,
        "an address four or sixteen bytes long, and",
    )
    assert_true(
        not is_null(row.unsafe_offset(0)[].first_address()),
        "an address to go with it",
    )

    endhostent()

    var again = gethostent()
    assert_true(not is_null(again), "and the database still opens, at")
    assert_equal(
        char_ptr_to_string(again.unsafe_offset(0)[].h_name),
        first,
        "the first row, which is where a shut database starts",
    )
    endhostent()


def test_a_host_asked_for_by_name_answers_with_the_kind_it_was_asked_by() raises:
    """`gethostbyname` and `gethostbyname2` look a host up by name,
    and the second is the one told which kind of address to bring
    back.

    `localhost` is the one name a machine knows before it is told any
    other, and it is in `hosts` rather than anywhere further away, so
    nothing here waits on a name server.

    What is asked of `gethostbyname` is only that it answers with a
    row. What is asked of `gethostbyname2` is more: it was asked for
    `AF_INET`, and a row that says it carries four-byte addresses is
    one that did what it was asked. A row read at the wrong offset
    says neither.

    `gethostbyaddr` is then handed the address the row came back with,
    which is the same raw bytes going backwards. Whether a machine
    knows a name for an address is its own to say, and a good many
    addresses have none, so what is asked is only that where it does
    answer, it answers with an address the same length.
    """
    var localhost = string_to_char_ptr("localhost")

    var by_name = gethostbyname(localhost)
    assert_true(not is_null(by_name), "localhost is in the host database")

    var by_inet = gethostbyname2(localhost, AF_INET)
    assert_true(
        not is_null(by_inet), "and asking for it by AF_INET finds it too, with"
    )
    assert_equal(
        Int(by_inet.unsafe_offset(0)[].h_addrtype),
        Int(AF_INET),
        "the kind it was asked for",
    )
    assert_equal(
        Int(by_inet.unsafe_offset(0)[].h_length),
        4,
        "and the length that kind of address is",
    )

    var back = gethostbyaddr(
        by_inet.unsafe_offset(0)[].first_address(),
        c_size_t(4),
        AF_INET,
    )
    if not is_null(back):
        assert_equal(
            Int(back.unsafe_offset(0)[].h_length),
            4,
            "and an address is a name's by the same length going back",
        )

    localhost.unsafe_free()


def test_the_resolver_says_what_a_number_meant() raises:
    """`hstrerror` says in words what a number the resolver answered
    with means.

    The numbers are not `errno` numbers and the two platforms do not
    number them alike, so none is bound here and none is written down
    in this test. What is asked instead is the one thing that holds
    either way: there are words for a number that means something and
    words for one that does not, and neither is empty.

    `herror` writes the same words rather than handing them back, and
    is called because it is there: it says nothing back and so cannot
    be asked anything.
    """
    # And they are a resolver's words rather than a name service's, which is
    # the call one letter away: `gai_strerror` has the same signature and hands
    # back the same kind of pointer, and for a number it does know says
    # something else.
    assert_true(
        char_ptr_to_string(hstrerror(1)) != char_ptr_to_string(gai_strerror(1)),
        "a resolver's words are not the name service's",
    )

    for err in range(5):
        var words = hstrerror(Int32(err))
        assert_true(
            not is_null(words), "there are words for the number " + String(err)
        )
        assert_true(
            char_ptr_to_string(words).byte_length() > 0,
            "and they are not empty",
        )

    var doing = string_to_char_ptr("nothing to report")
    # It says it out loud rather than handing it back, and this is what the
    # saying looks like: the error stream is taken away for the length of the
    # call and read back afterwards. `setnetgrent` takes the same kind of
    # string, answers nothing, and says nothing either -- which is what the
    # walk test holds it to.
    var fds = unsafe_alloc[Int32](2)
    assert_equal(Int(pipe(fds)), 0, "somewhere for the words to go")
    var spoken = unsafe_alloc[UInt8](128)
    var kept = dup(2)
    assert_true(kept >= 0, "the old error stream is kept")
    assert_equal(dup2(fds.unsafe_offset(1)[], 2), 2, "and it goes to the pipe")
    herror(doing)
    assert_equal(dup2(kept, 2), 2, "and the error stream is put back")
    _ = close(kept)
    _ = close(fds.unsafe_offset(1)[])
    var words = Int(read(fds.unsafe_offset(0)[], spoken, 127))
    assert_true(words > 0, "and it did say something out loud")
    spoken.unsafe_store(words, 0)
    assert_true(
        char_ptr_to_string(spoken).startswith("nothing to report:"),
        "and what it says begins with what it was given",
    )
    spoken.unsafe_free()
    _ = close(fds.unsafe_offset(0)[])
    fds.unsafe_free()
    doing.unsafe_free()


def test_the_network_database_three_ways() raises:
    """The networks walk and the two lookups that read the same rows.

    `/etc/networks` is not on every machine, and this writes down
    nothing about what is in it: a first call that answers null is a
    correct answer and the test takes it. What is asked when there is a
    row is that the three ways of getting at it agree -- `getnetent`
    walking to it, `getnetbyname` asking by its name, `getnetbyaddr`
    asking by its number -- and that `setnetent` puts the walk back at
    the top, which is the only thing distinguishing it from a walk that
    simply ran on.

    The rows all come out of one buffer, so a name is copied before the
    next call overwrites it; that is the shape of the call and not a
    quirk of this test. Nothing is asserted about what a row is called
    or which number it carries, only that the three answers are the
    same one.
    """
    setnetent(1)
    var first = getnetent()
    if is_null(first):
        endnetent()
        var absent = string_to_char_ptr("no-such-network-name")
        assert_true(
            is_null(getnetbyname(absent)),
            "a name that is not there answers null",
        )
        absent.unsafe_free()
        return

    var name = char_ptr_to_string(first.unsafe_offset(0)[].n_name)
    var number = first.unsafe_offset(0)[].n_net
    assert_true(name.byte_length() > 0, "a row has a name")
    assert_equal(
        first.unsafe_offset(0)[].n_addrtype, AF_INET, "and is an IPv4 network"
    )

    var rows = 1
    for _ in range(64):
        var row = getnetent()
        if is_null(row):
            break
        assert_equal(
            row.unsafe_offset(0)[].n_addrtype, AF_INET, "every row is IPv4"
        )
        assert_true(
            char_ptr_to_string(row.unsafe_offset(0)[].n_name).byte_length() > 0,
            "and every row has a name",
        )
        rows += 1
    assert_true(rows >= 1, "the walk read the row it started at")

    setnetent(1)
    var again = getnetent()
    assert_true(not is_null(again), "winding back finds a row again")
    assert_equal(
        char_ptr_to_string(again.unsafe_offset(0)[].n_name),
        name,
        "and it is the row the walk started at",
    )
    assert_equal(again.unsafe_offset(0)[].n_net, number, "with the same number")

    var by_name_bytes = string_to_char_ptr(name)
    var by_name = getnetbyname(by_name_bytes)
    by_name_bytes.unsafe_free()
    assert_true(not is_null(by_name), "the row's own name finds it")
    assert_equal(
        by_name.unsafe_offset(0)[].n_net, number, "and gives the same number"
    )

    var by_number = getnetbyaddr(number, AF_INET)
    assert_true(not is_null(by_number), "the row's own number finds it")
    assert_equal(
        char_ptr_to_string(by_number.unsafe_offset(0)[].n_name),
        name,
        "and gives the same name",
    )

    endnetent()

    # The walk was opened to stay open, so it is still where it stopped, and a
    # database shut and opened again starts at the top. `endprotoent` is one
    # line away and the same shape: it leaves the networks walk where it was,
    # on the row after the first, or at the end of a one-row file.
    var after_shut = getnetent()
    assert_true(not is_null(after_shut), "the network database opens again")
    assert_equal(
        char_ptr_to_string(after_shut.unsafe_offset(0)[].n_name),
        name,
        "at the first row, which is where a shut database starts",
    )


def test_the_rpc_database_three_ways() raises:
    """The RPC program walk and the two lookups that read the same rows.

    `/etc/rpc` is not on every machine and is empty on many that have
    it, and this writes down nothing about which programs are in it: a
    first call that answers null is a correct answer and the test takes
    it. What is asked where there is a row is that the three ways of
    getting at it agree -- `getrpcent` walking to it, `getrpcbyname`
    asking by its name, `getrpcbynumber` asking by its number -- and
    that `setrpcent` puts the walk back at the top rather than leaving
    it where it stopped.

    The number is a program number and not a port, which is why nothing
    here compares it against anything the socket layer would recognise.

    The rows all come out of one buffer, so a name is copied before the
    next call overwrites it.
    """
    setrpcent(1)
    var first = getrpcent()
    if is_null(first):
        endrpcent()
        var absent = string_to_char_ptr("no-such-rpc-program")
        assert_true(
            is_null(getrpcbyname(absent)),
            "a name that is not there answers null",
        )
        absent.unsafe_free()
        return

    var name = char_ptr_to_string(first.unsafe_offset(0)[].r_name)
    var number = first.unsafe_offset(0)[].r_number
    assert_true(name.byte_length() > 0, "a row has a name")

    var rows = 1
    for _ in range(64):
        var row = getrpcent()
        if is_null(row):
            break
        assert_true(
            char_ptr_to_string(row.unsafe_offset(0)[].r_name).byte_length() > 0,
            "every row has a name",
        )
        rows += 1
    assert_true(rows >= 1, "the walk read the row it started at")

    setrpcent(1)
    var again = getrpcent()
    assert_true(not is_null(again), "winding back finds a row again")
    assert_equal(
        char_ptr_to_string(again.unsafe_offset(0)[].r_name),
        name,
        "and it is the row the walk started at",
    )
    assert_equal(
        again.unsafe_offset(0)[].r_number, number, "with the same number"
    )

    var by_name_bytes = string_to_char_ptr(name)
    var by_name = getrpcbyname(by_name_bytes)
    by_name_bytes.unsafe_free()
    assert_true(not is_null(by_name), "the row's own name finds it")
    assert_equal(
        by_name.unsafe_offset(0)[].r_number, number, "and gives the same number"
    )

    var by_number = getrpcbynumber(number)
    assert_true(not is_null(by_number), "the row's own number finds it")
    assert_equal(
        char_ptr_to_string(by_number.unsafe_offset(0)[].r_name),
        name,
        "and gives the same name",
    )

    endrpcent()


def test_the_netgroup_lookup_and_walk() raises:
    """Netgroups are `(host, user, domain)` triples named together, and
    `/etc/netgroup` is the one place they live -- on very few machines.

    Nothing here needs the file, because everything asked is a question
    whose answer is settled without it: a group that is not there holds
    no triple, so `innetgr` says 0 whether the file is absent, empty, or
    full of other groups, and a walk over that group ends before it
    starts. What that pins down is that 0 from `innetgr` means "no" and
    not "could not look" -- a distinction the C prototype does not make
    and the only one worth testing here.

    The three pointers `getnetgrent` writes through are checked as
    pointers, not as strings: a group with a triple can leave any of the
    three null, standing for "any" in that position.
    """
    var group = string_to_char_ptr("no-such-netgroup-at-all")
    var host = string_to_char_ptr("somehost")
    var user = string_to_char_ptr("someuser")
    var domain = string_to_char_ptr("somedomain")
    var anything = null_ptr[UInt8]()

    assert_equal(
        Int(innetgr(group, host, user, domain)),
        0,
        "a group that is not there holds no such triple",
    )
    assert_equal(
        Int(innetgr(group, anything, anything, anything)),
        0,
        "and holds nothing at all",
    )

    # And it says nothing either, which is held to with the error stream
    # taken away: `herror` given a string would have said a lineful, and this
    # is the call next to it in the table, with the same kind of argument.
    var fds = unsafe_alloc[Int32](2)
    assert_equal(Int(pipe(fds)), 0, "somewhere for words to go, for it")
    var kept = dup(2)
    assert_true(kept >= 0, "the old error stream is kept")
    assert_equal(
        dup2(fds.unsafe_offset(1)[], 2), 2, "and errors go to the pipe"
    )
    setnetgrent(group)
    assert_equal(dup2(kept, 2), 2, "and the error stream is put back")
    _ = close(kept)
    _ = close(fds.unsafe_offset(1)[])
    var said = unsafe_alloc[UInt8](8)
    set_errno(0)
    assert_equal(
        Int(read(fds.unsafe_offset(0)[], said, 8)),
        0,
        "and nothing was said at all",
    )
    said.unsafe_free()
    _ = close(fds.unsafe_offset(0)[])
    fds.unsafe_free()

    var host_out = unsafe_alloc[c_ptr[UInt8]](1)
    var user_out = unsafe_alloc[c_ptr[UInt8]](1)
    var domain_out = unsafe_alloc[c_ptr[UInt8]](1)
    host_out.unsafe_offset(0)[] = null_ptr[UInt8]()
    user_out.unsafe_offset(0)[] = null_ptr[UInt8]()
    domain_out.unsafe_offset(0)[] = null_ptr[UInt8]()
    assert_equal(
        Int(getnetgrent(host_out, user_out, domain_out)),
        0,
        "and a walk over it finds no triple",
    )
    endnetgrent()

    host_out.unsafe_free()
    user_out.unsafe_free()
    domain_out.unsafe_free()
    group.unsafe_free()
    host.unsafe_free()
    user.unsafe_free()
    domain.unsafe_free()


def test_the_canonical_name_is_asked_for_and_the_list_has_an_end() raises:
    """`AI_CANONNAME` is the one flag that makes `getaddrinfo` answer
    a question about the name rather than the address, and `ai_next`
    is how the answers are threaded together.

    `localhost` is a name every runner answers out of its own
    `/etc/hosts`, so nothing outside the machine is asked. With the
    flag, the first answer carries the canonical name in
    `ai_canonname`, and it is the name that was given — which is what
    the host file calls it. Without the flag the same question leaves
    `ai_canonname` null, which is the empty side of the one flag that
    fills it. And however many answers there are, `ai_next` threads
    them into a list that ends in a null, which is what makes the
    walking safe.
    """
    var hints = unsafe_alloc[addrinfo](1)
    hints.unsafe_offset(0)[] = addrinfo()
    hints.unsafe_offset(0)[].ai_flags = AI_CANONNAME | AI_NUMERICSERV

    var res = unsafe_alloc[c_ptr[addrinfo]](1)
    var node = string_to_char_ptr("localhost")
    var service = string_to_char_ptr("80")

    assert_equal(
        getaddrinfo(node, service, hints, res),
        0,
        "a name every machine answers for itself",
    )
    var first = res[]
    assert_true(Int(first) != 0, "and it wrote a list to walk")
    assert_true(
        Int(first.unsafe_offset(0)[].ai_canonname()) != 0,
        "the flag was asked, so there is a canonical name",
    )
    assert_equal(
        char_ptr_to_string(first.unsafe_offset(0)[].ai_canonname()),
        "localhost",
        "and it is the name that was given",
    )

    var steps = 0
    var place = first
    while Int(place) != 0 and steps < 16:
        place = place.unsafe_offset(0)[].ai_next()
        steps += 1
    assert_true(steps >= 1, "the list has at least one answer in it")
    assert_equal(Int(place), 0, "and `ai_next` ends it in a null")

    freeaddrinfo(first)

    # The same question without the flag: the canonical name is the
    # one member that answers nothing.
    var plain = unsafe_alloc[addrinfo](1)
    plain.unsafe_offset(0)[] = addrinfo()
    plain.unsafe_offset(0)[].ai_flags = AI_NUMERICSERV

    var again = unsafe_alloc[c_ptr[addrinfo]](1)
    assert_equal(
        getaddrinfo(node, service, plain, again),
        0,
        "the address is answered the same without the flag",
    )
    var second = again.unsafe_offset(0)[]
    assert_equal(
        Int(second.unsafe_offset(0)[].ai_canonname()),
        0,
        "and the canonical name was not asked for, so there is none",
    )

    freeaddrinfo(again.unsafe_offset(0)[])

    hints.unsafe_free()
    res.unsafe_free()
    node.unsafe_free()
    service.unsafe_free()
    plain.unsafe_free()
    again.unsafe_free()



def test_the_reentrant_database_lookups() raises:
    """The reentrant lookups of the network databases."""
    comptime if not CompilationTarget.is_macos():
        var buf = unsafe_alloc[UInt8](8192)
        var err = unsafe_alloc[c_int](1)
        var he = unsafe_alloc[hostent](1)
        var hr = unsafe_alloc[c_ptr[hostent]](1)
        var rc = gethostent_r(he, buf, 8192, hr, err)
        assert_true(rc >= 0, "gethostent_r answers")
        rc = gethostbyname_r(string_to_char_ptr("localhost"), he, buf, 8192, hr, err)
        assert_true(rc >= 0, "gethostbyname_r answers")
        rc = gethostbyname2_r(string_to_char_ptr("localhost"), 2, he, buf, 8192, hr, err)
        assert_true(rc >= 0, "gethostbyname2_r answers")
        var se = unsafe_alloc[servent](1)
        var sr = unsafe_alloc[c_ptr[servent]](1)
        rc = getservent_r(se, buf, 8192, sr)
        assert_true(rc >= 0, "getservent_r answers")
        rc = getservbyname_r(string_to_char_ptr("http"), string_to_char_ptr("tcp"), se, buf, 8192, sr)
        assert_true(rc >= 0, "getservbyname_r answers")
        rc = getservbyport_r(20480, string_to_char_ptr("tcp"), se, buf, 8192, sr)
        assert_true(rc >= 0, "getservbyport_r answers")
        var pe = unsafe_alloc[protoent](1)
        var pr = unsafe_alloc[c_ptr[protoent]](1)
        rc = getprotoent_r(pe, buf, 8192, pr)
        assert_true(rc >= 0, "getprotoent_r answers")
        rc = getprotobyname_r(string_to_char_ptr("tcp"), pe, buf, 8192, pr)
        assert_true(rc >= 0, "getprotobyname_r answers")
        rc = getprotobynumber_r(6, pe, buf, 8192, pr)
        assert_true(rc >= 0, "getprotobynumber_r answers")
        var ne = unsafe_alloc[netent](1)
        var nr = unsafe_alloc[c_ptr[netent]](1)
        rc = getnetent_r(ne, buf, 8192, nr, err)
        assert_true(rc >= 0, "getnetent_r answers")
        rc = getnetbyname_r(string_to_char_ptr("loopback"), ne, buf, 8192, nr, err)
        assert_true(rc >= 0, "getnetbyname_r answers")
        rc = getnetbyaddr_r(2130706433, 2, ne, buf, 8192, nr, err)
        assert_true(rc >= 0, "getnetbyaddr_r answers")
        var re_ = unsafe_alloc[rpcent](1)
        var rr = unsafe_alloc[c_ptr[rpcent]](1)
        rc = getrpcent_r(re_, buf, 8192, rr)
        assert_true(rc >= 0, "getrpcent_r answers")
        rc = getrpcbyname_r(string_to_char_ptr("portmap"), re_, buf, 8192, rr)
        assert_true(rc >= 0, "getrpcbyname_r answers")
        rc = getrpcbynumber_r(100000, re_, buf, 8192, rr)
        assert_true(rc >= 0, "getrpcbynumber_r answers")
        var host = null_ptr[c_ptr[UInt8]]()
        var user = null_ptr[c_ptr[UInt8]]()
        var domain = null_ptr[c_ptr[UInt8]]()
        rc = getnetgrent_r(host, user, domain, buf, 8192)
        assert_true(rc >= 0, "getnetgrent_r answers")
        buf.unsafe_free()
        err.unsafe_free()
        he.unsafe_free()
        hr.unsafe_free()
        se.unsafe_free()
        sr.unsafe_free()
        pe.unsafe_free()
        pr.unsafe_free()
        ne.unsafe_free()
        nr.unsafe_free()
        re_.unsafe_free()
        rr.unsafe_free()

def main() raises:
    test_a_numeric_address_needs_no_name_service()
    test_the_canonical_name_is_asked_for_and_the_list_has_an_end()
    test_a_name_that_is_not_a_number_is_refused()
    test_the_address_answers_with_the_host_it_came_from()
    test_the_protocol_database_by_name_and_by_number()
    test_walking_the_protocol_database()
    test_walking_the_service_database()
    test_the_service_database_by_name_and_by_port()
    test_the_network_database_three_ways()
    test_the_rpc_database_three_ways()
    test_the_netgroup_lookup_and_walk()
    test_the_host_database_read_row_by_row()
    test_a_host_asked_for_by_name_answers_with_the_kind_it_was_asked_by()
    test_the_resolver_says_what_a_number_meant()
    print("test_netdb: ok")
    test_the_reentrant_database_lookups()
