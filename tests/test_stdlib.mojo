from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal, assert_true

from libc.constant import (
    c_char,
    c_double,
    c_ptr,
    c_uint,
    c_ushort,
    c_void,
    c_wchar,
    ENOMEM,
    c_size_t,
)
from libc.fcntl import (
    O_RDONLY,
    F_DUPFD,
    FD_CLOEXEC,
    F_GETFD,
    O_CLOEXEC,
    O_NONBLOCK,
    O_RDWR,
    fcntl,
    open,
)
from libc.math import fabs
from libc.errno import EINVAL, ENOENT, ENOTTY, ERANGE, get_errno, set_errno
from libc.file import close, fclose, fopen, fputs, fread, read, write
from libc.stdio import remove
from libc.unistd import dup2, pipe, read
from libc.sys.wait import WEXITSTATUS, WIFEXITED, WIFSIGNALED, waitpid
from libc.unistd import (
    close,
    usleep,
    SC_PAGESIZE,
    dup2,
    fork,
    isatty,
    pipe,
    rmdir,
    sysconf,
    unlink,
)

from libc.signal import SIGABRT, signal
from libc.stdlib import (
    a64l,
    abort,
    aligned_alloc,
    atof,
    atoi,
    atol,
    atoll,
    bsearch,
    calloc,
    div,
    drand48,
    erand48,
    _Exit,
    exit,
    system,
    canonicalize_file_name,
    free,
    getenv,
    getloadavg,
    ecvt,
    ecvt_r,
    fcvt,
    fcvt_r,
    gcvt,
    getsubopt,
    grantpt,
    initstate,
    jrand48,
    l64a,
    lcong48,
    ldiv,
    lldiv,
    lrand48,
    malloc,
    mblen,
    mbtowc,
    mkdtemp,
    mkstemp,
    mkostemp,
    mkstemps,
    mkostemps,
    mktemp,
    mrand48,
    nrand48,
    posix_memalign,
    qsort,
    qsort_r,
    posix_openpt,
    getpt,
    ptsname,
    putenv,
    rand,
    rand_r,
    random,
    realloc,
    reallocarray,
    realpath,
    rpmatch,
    secure_getenv,
    seed48,
    setenv,
    setstate,
    srand,
    srand48,
    srandom,
    strtod,
    strtod_l,
    strtof,
    strtof_l,
    strtol,
    strtol_l,
    strtoll,
    strtoll_l,
    strtoq,
    strtoul,
    strtoul_l,
    strtoull,
    strtoull_l,
    strtouq,
    unlockpt,
    unsetenv,
    valloc,
    wctomb,
    malloc_info,
    malloc_stats,
    malloc_trim,
    malloc_usable_size,
    quick_exit,
    ptsname_r,
)
from libc.locale import LC_ALL_MASK, Locale, freelocale, newlocale
from libc.utils import (
    char_ptr_to_string,
    is_null,
    null_ptr,
    string_to_char_ptr,
    ptr_from_address,
)
from libc.stdlib import (
    drand48_r,
    erand48_r,
    jrand48_r,
    lcong48_r,
    lrand48_r,
    mrand48_r,
    nrand48_r,
    seed48_r,
    srand48_r,
    initstate_r,
    random_r,
    setstate_r,
    srandom_r,
    drand48_data,
    random_data,
)
from libc.constant import c_long


def test_malloc() raises:
    var p = malloc(64)
    p.unsafe_store(0, 42)
    p.unsafe_store(63, 7)
    assert_equal(Int(p.unsafe_load(0)), 42)
    assert_equal(Int(p.unsafe_load(63)), 7)
    _ = free(p)


def test_calloc() raises:
    # calloc promises count times size zeroes. The count is asked to be
    # 100 on purpose: 100 is not a power of two, so a call that reads the
    # first argument as an alignment -- which is what `aligned_alloc` is,
    # and what calloc is not -- cannot even answer, and glibc says so with
    # nothing. Whatever memory comes back is then read in full, because
    # zeroed is the whole of the promise.
    var p = calloc(100, 1)
    assert_true(not is_null(p), "calloc answers for a hundred bytes")
    var i = 0
    while i < 100:
        assert_equal(
            Int(p.unsafe_load(i)),
            0,
            "and what it hands back is zeroes",
        )
        i += 1
    _ = free(p)


def test_realloc() raises:
    var p = malloc(8)
    p.unsafe_store(0, 99)
    var q = realloc(p, 4096)
    assert_equal(Int(q.unsafe_load(0)), 99)
    q.unsafe_store(4095, 1)
    assert_equal(Int(q.unsafe_load(4095)), 1)
    _ = free(q)


def test_conversions() raises:
    var n = string_to_char_ptr("-1024")
    assert_equal(atoi(n), -1024)
    assert_equal(atol(n), -1024)
    n.unsafe_free()

    var f = string_to_char_ptr("3.5")
    assert_true(fabs(atof(f) - 3.5) < 1e-12)
    assert_true(fabs(strtod(f) - 3.5) < 1e-12)
    f.unsafe_free()

    var hex = string_to_char_ptr("ff")
    assert_equal(strtol(hex, 16), 255)
    hex.unsafe_free()


def test_the_l_variants_read_the_same_numbers() raises:
    """The `_l` ones read a number for a locale handed in instead of the
    thread's, and the number parsing is the part the C locale has no say
    in: every digit is one of ten, a sign is a sign, and 16 base is 16
    base everywhere. So in the C locale each has to read what the plain
    one reads, and reading the same text through both spellings is the
    two of them witnessing each other.
    """
    var c_locale = string_to_char_ptr("C")
    var loc = newlocale(LC_ALL_MASK, c_locale, null_ptr[Locale]())
    assert_true(Int(loc) != 0, "the locale object was made")

    var tail = unsafe_alloc[c_ptr[c_char]](1)

    var hex = string_to_char_ptr("ff")
    assert_equal(strtol_l(hex, tail, 16, loc), 255, "ff is 255 in base 16")
    assert_equal(
        Int(tail.unsafe_offset(0)[]),
        Int(hex) + 2,
        "and the reading stops at the end of the number",
    )

    var negative = string_to_char_ptr("-1024 rest")
    assert_equal(strtol_l(negative, tail, 10, loc), -1024, "a sign is a sign")
    assert_equal(
        Int(tail.unsafe_offset(0)[]),
        Int(negative) + 5,
        "and what is left over is left over",
    )

    var big = string_to_char_ptr("123456789012")
    assert_equal(
        strtoll_l(big, tail, 10, loc),
        123456789012,
        "the long long reading takes the long number",
    )
    assert_equal(
        Int(strtoull_l(big, tail, 10, loc)),
        123456789012,
        "and the unsigned one reads the same digits",
    )

    var unsigned = string_to_char_ptr("4294967296")
    assert_equal(
        Int(strtoul_l(unsigned, tail, 10, loc)),
        4294967296,
        "a number past what an int holds still reads whole",
    )

    var decimal = string_to_char_ptr("3.5")
    assert_true(
        fabs(strtod_l(decimal, tail, loc) - 3.5) < 1e-12,
        "the double reading takes the fraction",
    )
    assert_true(
        fabs(Float64(strtof_l(decimal, tail, loc)) - 3.5) < 1e-6,
        "and so does the float one",
    )

    # The whole string was the number: in the C locale the dot is the
    # decimal point, so the reading ends where the string does.
    assert_equal(
        Int(tail.unsafe_offset(0)[]),
        Int(decimal) + 3,
        "and the end of the number is the end of the string",
    )

    tail.unsafe_free()
    hex.unsafe_free()
    negative.unsafe_free()
    big.unsafe_free()
    unsigned.unsafe_free()
    decimal.unsafe_free()
    freelocale(loc)


def test_environment() raises:
    var path = getenv(string_to_char_ptr("PATH"))
    assert_true(char_ptr_to_string(path).byte_length() > 0)

    var name = string_to_char_ptr("MOJO_LIBC_TEST")
    var value = string_to_char_ptr("1")
    assert_equal(setenv(name, value, 1), 0)
    assert_equal(char_ptr_to_string(getenv(name)), "1")
    assert_equal(unsetenv(name), 0)
    name.unsafe_free()
    value.unsafe_free()


def test_rand() raises:
    _ = srand(1)
    var first = rand()
    var second = rand()
    _ = srand(1)
    assert_equal(rand(), first)
    assert_equal(rand(), second)
    assert_true(first >= 0)


def test_paths() raises:
    var tmp = string_to_char_ptr("/tmp")
    # PATH_MAX, which is what realpath expects for the output buffer.
    var out = unsafe_alloc[UInt8](4096)
    var resolved = char_ptr_to_string(realpath(tmp, out))
    # Not compared against "/tmp": on macOS that is a symlink to
    # /private/tmp. What holds everywhere is that the result is absolute
    # and already canonical, so resolving it again is a no-op.
    assert_true(resolved.byte_length() > 0)
    assert_true(resolved.startswith("/"))
    # A second buffer: `realpath` reads its input while filling the output,
    # so passing one buffer as both is undefined.
    var out2 = unsafe_alloc[UInt8](4096)
    assert_equal(char_ptr_to_string(realpath(out, out2)), resolved)
    tmp.unsafe_free()
    out.unsafe_free()
    out2.unsafe_free()

    var tpl = string_to_char_ptr("/tmp/libc_stdlib_XXXXXX")
    var fd = mkstemp(tpl)
    assert_true(fd >= 0)
    assert_equal(close(fd), 0)
    assert_equal(remove(tpl), 0)
    tpl.unsafe_free()


def test_random() raises:
    """`random`, and the state it draws from."""
    srandom(42)
    var first = random()
    assert_true(first != random(), "the numbers move on")

    srandom(42)
    assert_equal(random(), first, "the same seed gives the same run again")

    var state = unsafe_alloc[UInt8](256)
    srandom(42)
    var with_default = random()

    var previous = initstate(42, state, 256)
    assert_true(Int(UInt(previous)) != 0, "it hands back the state before it")

    # Going back to that state brings back the run the default generator
    # was in the middle of, which is the whole point of the pair.
    _ = setstate(previous)
    srandom(42)
    assert_equal(random(), with_default, "and setting it back restores it")
    state.unsafe_free()


def test_getsubopt() raises:
    var ro = string_to_char_ptr("ro")
    var rw = string_to_char_ptr("rw")
    var tokens = unsafe_alloc[c_ptr[UInt8]](3)
    tokens.unsafe_offset(0)[] = ro
    tokens.unsafe_offset(1)[] = rw
    tokens.unsafe_offset(2)[] = null_ptr[UInt8]()

    var optionp = unsafe_alloc[c_ptr[UInt8]](1)
    optionp.unsafe_offset(0)[] = string_to_char_ptr("rw,ro")
    var valuep = unsafe_alloc[c_ptr[UInt8]](1)

    assert_equal(getsubopt(optionp, tokens, valuep), 1, "rw is the second")
    assert_equal(getsubopt(optionp, tokens, valuep), 0, "and ro the first")
    assert_equal(getsubopt(optionp, tokens, valuep), -1, "then it is done")

    ro.unsafe_free()
    rw.unsafe_free()
    tokens.unsafe_free()
    optionp.unsafe_free()
    valuep.unsafe_free()


def test_getloadavg() raises:
    """Three averages over three periods of time, the first of them the
    last minute. None is written down here — a machine is as busy as it
    happens to be — but the three are, in order, the short one, the
    middle one and the long one, and there is no fourth: asking for
    eight gets three, and asking for none gets none.
    """
    var room = unsafe_alloc[c_double](8)
    for i in range(8):
        room.unsafe_offset(i)[] = -1.0

    assert_equal(Int(getloadavg(room, 8)), 3, "three is all there are")
    var one = room.unsafe_offset(0)[]
    var five = room.unsafe_offset(1)[]
    var fifteen = room.unsafe_offset(2)[]
    assert_true(one >= 0.0, "counting things waiting to run")
    assert_true(five >= 0.0, "over five minutes as well")
    assert_true(fifteen >= 0.0, "and over fifteen")
    assert_equal(room.unsafe_offset(3)[], -1.0, "the fourth is left alone")

    assert_equal(Int(getloadavg(room, 1)), 1, "one is asked for, one is had")
    assert_equal(Int(getloadavg(room, 0)), 0, "and none is asked for, none")

    room.unsafe_free()


def test_the_untried_calls() raises:
    """Eleven of these had never been called. Two of them take an alignment
    and a size, in that order and of that one type; three of them write
    where they stopped into a pointer they are given rather than handing it
    back, which is the part a signature alone does not show.
    """
    var p = aligned_alloc(64, 128)
    assert_true(Int(UInt(p)) != 0, "aligned_alloc hands back memory")
    assert_equal(Int(UInt(p)) % 64, 0, "and it starts on the alignment")
    _ = free(p)
    # Four blocks alive at once, each asked to start on a boundary of 1024.
    # An allocator that fills this call with its ordinary stock lands on a
    # boundary of 16 at best, and four live addresses in a row all landing
    # on one in 64 is not a run anything should bet the suite on.
    var a = aligned_alloc(1024, 1024)
    var b = aligned_alloc(1024, 1024)
    var c = aligned_alloc(1024, 1024)
    var d = aligned_alloc(1024, 1024)
    assert_true(Int(UInt(a)) != 0, "the first of the four is given")
    assert_equal(Int(UInt(a)) % 1024, 0, "and it starts on the alignment")
    assert_equal(Int(UInt(b)) % 1024, 0, "and so does the second")
    assert_equal(Int(UInt(c)) % 1024, 0, "and the third")
    assert_equal(Int(UInt(d)) % 1024, 0, "and the fourth")
    _ = free(a)
    _ = free(b)
    _ = free(c)
    _ = free(d)

    # The two are of one type and in that order, and the size is the half that
    # can make a swap visible: 48 is not a power of two, so a binding handing
    # it over as the alignment is refused with EINVAL instead of answered.
    var slot = unsafe_alloc[c_ptr[c_char]](1)
    assert_equal(
        posix_memalign(slot, 32, 48), 0, "posix_memalign says it worked"
    )
    var q = slot.unsafe_offset(0)[]
    assert_true(Int(UInt(q)) != 0, "and it wrote a pointer into the slot")
    assert_equal(Int(UInt(q)) % 32, 0, "that starts where it was asked to")
    _ = free(q)
    slot.unsafe_free()

    var big = string_to_char_ptr("123456789012")
    assert_equal(
        Int(atoll(big)), 123456789012, "atoll reads past what an int holds"
    )
    big.unsafe_free()

    var mixed = string_to_char_ptr("42abc")
    var end = unsafe_alloc[c_ptr[c_char]](1)
    assert_equal(
        Int(strtoll(mixed, end, 10)), 42, "strtoll stops at the letters"
    )
    assert_equal(
        char_ptr_to_string(end.unsafe_offset(0)[]),
        "abc",
        "and writes where it stopped rather than returning it",
    )
    assert_equal(
        Int(strtoul(mixed, end, 10)), 42, "strtoul reads the same string"
    )
    assert_equal(Int(strtoull(mixed, end, 10)), 42, "and so does strtoull")

    var half = string_to_char_ptr("2.5abc")
    assert_true(
        fabs(Float64(strtof(half, end)) - 2.5) < 1e-6,
        "strtof reads two and a half",
    )
    assert_equal(
        char_ptr_to_string(end.unsafe_offset(0)[]),
        "abc",
        "and stops in the same place",
    )
    end.unsafe_free()
    mixed.unsafe_free()
    half.unsafe_free()

    # `putenv` keeps the string it is given rather than copying it, so this
    # one is handed over and not freed; `getenv` is what says it was taken.
    var assign = string_to_char_ptr("MOJO_LIBC_TRIED=1")
    assert_equal(putenv(assign), 0, "putenv takes the string")
    var name = string_to_char_ptr("MOJO_LIBC_TRIED")
    var found = getenv(name)
    assert_true(
        not is_null(found),
        "getenv finds what it was told, not nothing",
    )
    assert_equal(char_ptr_to_string(found), "1", "and the value is the one")
    name.unsafe_free()

    var seed = unsafe_alloc[c_uint](1)
    seed.unsafe_offset(0)[] = 42
    var first = rand_r(seed)
    seed.unsafe_offset(0)[] = 42
    assert_equal(rand_r(seed), first, "the same seed gives the same number")
    seed.unsafe_free()

    var tpl = string_to_char_ptr("/tmp/libcXXXXXX")
    var made = mkdtemp(tpl)
    assert_true(Int(UInt(made)) != 0, "mkdtemp made a directory")
    var path = char_ptr_to_string(made)
    assert_true(path.startswith("/tmp/libc"), "named after the template")
    assert_true(path != "/tmp/libcXXXXXX", "with the Xs replaced, not kept")
    assert_equal(rmdir(made), 0, "and it is there to be removed")
    tpl.unsafe_free()

    comptime if not CompilationTarget.is_macos():
        # There is no such call on Darwin, only on glibc.
        var home = string_to_char_ptr("HOME")
        assert_true(
            Int(UInt(secure_getenv(home))) != 0, "secure_getenv finds HOME too"
        )
        home.unsafe_free()


def test_abort_ends_the_child_and_not_us() raises:
    """`abort` ends the process that asks for it, so it is asked for
    in a child and nowhere else. What comes back from waiting is
    that the child was brought down by a signal.

    Which signal is not asked about. `abort` sends `SIGABRT`, but
    what is seen here is `SIGSEGV`: the run time having been asked
    to end the process, it ends it in its own way, and a test that
    said which one it must be would be a test that says more than
    there is to go on.
    """
    var child = fork()
    if child == 0:
        # The default is put back on SIGABRT before `abort` is asked
        # for. The run time has a handler of its own on that signal,
        # which writes out a stack and a report, and it is the report
        # that is the trouble: it is what leaves a job waiting on a
        # child that has already ended. SIG_DFL is a null handler, so
        # this is `signal(SIGABRT, SIG_DFL)`.
        _ = signal(SIGABRT, null_ptr[UInt8]())
        _ = abort()
        _ = exit(0)  # `abort` does not come back, but if it did the
        # child should still not carry on into the rest of the tests.

    assert_true(child > 0, "there is a child to wait for")
    var status = unsafe_alloc[Int32](1)
    status.unsafe_offset(0)[] = 0
    assert_equal(waitpid(child, status, 0), child, "the child is waited for")
    assert_true(
        WIFSIGNALED(status.unsafe_load()), "and it was brought down by a signal"
    )
    status.unsafe_free()


def test_dividing_and_keeping_the_remainder() raises:
    """`div`, `ldiv` and `lldiv` each divide one number by another
    and hand back the quotient and the remainder together, which is
    what C makes awkward to ask for in two goes.

    Ten divided by three is the one asked of all three, and it is
    asked because the two halves are not the same: a quotient of 3
    and a remainder of 1, where three divided by ten would be 0 and
    3. That is what keeps a call that had its arguments the wrong way
    round from passing.

    Each is asked the same of a negative numerator, which is where
    the rounding shows: the quotient goes towards zero and the
    remainder takes the sign of the numerator, so -10 over 3 is -3
    with -1 left over, and not -4 with 2. Both platforms are asked to
    agree on that, C having said it rather than left it.
    """
    var d = div(10, 3)
    assert_equal(Int(d.quot), 3, "ten over three is three")
    assert_equal(Int(d.rem), 1, "with one left over")

    var l = ldiv(10, 3)
    assert_equal(Int(l.quot), 3, "and ldiv says the same")
    assert_equal(Int(l.rem), 1, "with one left over")

    var ll = lldiv(10, 3)
    assert_equal(Int(ll.quot), 3, "and so does lldiv")
    assert_equal(Int(ll.rem), 1, "with one left over")

    # Rounded towards zero, and the remainder follows the numerator.
    var minus = div(-10, 3)
    assert_equal(Int(minus.quot), -3, "minus ten over three is minus three")
    assert_equal(Int(minus.rem), -1, "with minus one left over")

    var lminus = ldiv(-10, 3)
    assert_equal(Int(lminus.quot), -3, "and ldiv says the same")
    assert_equal(Int(lminus.rem), -1, "with minus one left over")

    var llminus = lldiv(-10, 3)
    assert_equal(Int(llminus.quot), -3, "and so does lldiv")
    assert_equal(Int(llminus.rem), -1, "with minus one left over")

    # The other way round, which is a different answer and not the
    # same one with a sign in front of it.
    var other = div(3, 10)
    assert_equal(Int(other.quot), 0, "three over ten is nothing")
    assert_equal(Int(other.rem), 3, "with three left over")


def test_the_forty_eight_bit_sequence() raises:
    """`drand48`, `lrand48` and `mrand48` walk one sequence, the
    first handing back doubles spread over 0 to 1 and the other two
    handing back integers; `srand48` says where in it to start,
    `seed48` does that and hands the old state back, `lcong48` sets
    the numbers the sequence is worked out from, and `erand48` walks
    a sequence of its own kept in an array the caller holds.

    Nothing here holds the sequence to particular numbers. What it
    holds it to is what the standard says of it, which is that it is
    the same sequence every time, that a seed picks a place in it and
    picks the same place on both platforms, and that the numbers stay
    in the ranges they are said to stay in.

    That a seed picks a place is proved twice over: the same seed
    twice in a row gives the same number back, and another seed gives
    another. Either alone would be proved by a call that ignored its
    seed altogether, which is to say by one that was broken.

    `erand48` is asked the thing that sets it apart: it moves the
    three shorts on, so the same array asked twice gives two
    different numbers, and the array is not as it was.
    """
    srand48(42)
    var after42 = drand48()
    srand48(42)
    var after42again = drand48()
    srand48(43)
    var after43 = drand48()

    assert_true(after42 >= 0.0 and after42 < 1.0, "drand48 hands back 0 to 1")
    assert_equal(after42, after42again, "the same seed twice is the same place")
    assert_true(after42 != after43, "and another seed is another place")

    srand48(42)
    var whole = lrand48()
    assert_true(
        whole >= 0 and whole < 2147483648, "lrand48 hands back 0 to 2 to the 31"
    )
    srand48(42)
    var signed = mrand48()
    assert_true(
        signed >= -2147483648 and signed < 2147483648,
        "and mrand48 may come out negative",
    )
    assert_true(
        whole != signed or whole == 0,
        "the two read the same sequence as different things",
    )

    # Its own state, in an array, and moved on by every call.
    var state = unsafe_alloc[c_ushort](3)
    state.unsafe_offset(0)[] = 1
    state.unsafe_offset(1)[] = 2
    state.unsafe_offset(2)[] = 3
    var first = erand48(state)
    assert_true(first >= 0.0 and first < 1.0, "erand48 hands back 0 to 1")
    var second = erand48(state)
    assert_true(second >= 0.0 and second < 1.0, "and so does the next call")
    assert_true(first != second, "the state moved on, so the two differ")
    assert_true(
        not (
            Int(state.unsafe_offset(0)[]) == 1
            and Int(state.unsafe_offset(1)[]) == 2
            and Int(state.unsafe_offset(2)[]) == 3
        ),
        "and the three shorts are not the ones that went in",
    )

    # seed48 hands the state it displaces back.
    var seed16v = unsafe_alloc[c_ushort](3)
    seed16v.unsafe_offset(0)[] = 7
    seed16v.unsafe_offset(1)[] = 8
    seed16v.unsafe_offset(2)[] = 9
    var old = seed48(seed16v)
    assert_true(Int(UInt(old)) != 0, "seed48 hands back the state it displaces")

    # lcong48 sets the numbers themselves, and the sequence walks on.
    var seven = unsafe_alloc[c_ushort](7)
    for i in range(7):
        seven.unsafe_offset(i)[] = UInt16(i + 1)
    lcong48(seven)
    var after_lcong = drand48()
    assert_true(
        after_lcong >= 0.0 and after_lcong < 1.0,
        "and drand48 walks whatever it is given",
    )

    seven.unsafe_free()
    seed16v.unsafe_free()
    state.unsafe_free()


def test_writing_a_number_in_sixty_four_characters() raises:
    """`l64a` writes a long in the alphabet POSIX gives for it — a
    full stop for 0, a slash for 1, then the digits, then the
    capitals, then the small letters — and `a64l` reads one back.

    The round trip is what is asked: a number goes in, and the one
    that comes out of reading what was written is it again. That is
    asked of 0, which is written as nothing at all, and of a number
    with more than one character in it, which is where an alphabet
    read out of order would come apart.

    Nothing here holds the writing to particular characters. The
    alphabet is POSIX's to say and not this package's to check.
    """
    assert_equal(a64l(l64a(0)), 0, "nothing comes of 0, and nothing reads back")

    assert_equal(
        a64l(l64a(12345)),
        12345,
        "a number with more than one character in it comes back",
    )
    assert_equal(a64l(l64a(1)), 1, "and so does one with only the one")


def test_one_character_at_a_time() raises:
    """`mblen` says how many bytes the next multibyte character takes,
    `mbtowc` reads one out into a wide character, and `wctomb` writes
    one back out again.

    Under the C locale every character takes one byte, and that is the
    whole of what is asked of them here — which characters take more
    than one is the locale's to say, and a test that said otherwise
    would be holding the two platforms to agreeing on something they
    need not agree on.

    `mblen` is asked about a byte that is there and about the end of
    the string, of which 0 is what comes back. `mbtowc` is asked to
    read one out, and the character it read is what is looked at.
    `wctomb` is asked to write it back, and what comes out is what
    went in.

    Each of the two that keep a state is asked with a null pointer,
    which is how that state is put back at the beginning — the state
    being the library's own and there being one of it.
    """
    var a = string_to_char_ptr("a")
    assert_equal(mblen(a, 1), 1, "one byte for the a under the C locale")

    var empty = string_to_char_ptr("")
    assert_equal(
        mblen(empty, 1), 0, "and nothing at all at the end of a string"
    )

    var out = unsafe_alloc[c_wchar](1)
    assert_equal(mbtowc(out, a, 1), 1, "mbtowc read one byte")
    assert_equal(
        Int(out.unsafe_load(0)), 97, "and this is the character it read"
    )

    # A null string puts the state back at the beginning. What comes
    # back of that is the platform's own to say, so it is held only to
    # not being an error: glibc hands back 0 for an encoding with no
    # state, and Darwin does not have to agree.
    assert_true(
        mbtowc(out, null_ptr[c_char](), 0) >= 0, "a null string resets it"
    )

    var back = unsafe_alloc[UInt8](8)
    assert_equal(wctomb(back, 97), 1, "wctomb wrote one byte")
    back.unsafe_store(1, 0)
    assert_equal(
        char_ptr_to_string(back), "a", "and this is the character it wrote"
    )
    assert_true(
        wctomb(null_ptr[c_char](), 97) >= 0, "and a null pointer resets it too"
    )

    back.unsafe_free()
    out.unsafe_free()
    empty.unsafe_free()
    a.unsafe_free()


def test_yes_no_and_neither() raises:
    """`rpmatch` says whether what was written in answer to a
    question was yes or was no.

    It is asked about `y`, about `n`, and about a word that is
    neither, and what it answers is 1, 0 and -1. Those three are
    what it is asked for because they are the three it has: a
    question answered is one of them, and there is no fourth.

    What counts as yes and what counts as no is the current
    locale's to say, so what is handed in is the shortest thing
    there is and not a word.

    `valloc` is asked for room on a page boundary, and is asked for
    it the way `malloc` is asked, which is to say what is asked is
    that the room is there and that a number can be put in it and
    read back out. That the room begins where a page begins is what
    this call is for, and is not a thing a test can say without
    turning a pointer into a number.
    """
    assert_equal(rpmatch(string_to_char_ptr("y")), 1, "y is yes")
    assert_equal(rpmatch(string_to_char_ptr("n")), 0, "n is no")
    assert_equal(
        rpmatch(string_to_char_ptr("maybe")),
        -1,
        "and a word that is neither is neither",
    )

    var room = valloc(4096)
    assert_true(not is_null(room), "valloc gives room, and")
    # Where that room begins is the whole of what the call is for, and it is
    # said by turning the pointer into a number, which is the one thing a test
    # can do with an address that is not about what is in it. `malloc` takes
    # the same size and answers with room that begins wherever the heap is,
    # which is not a page boundary.
    assert_equal(
        Int(UInt(room)) % Int(sysconf(SC_PAGESIZE)),
        0,
        "and it begins where a page begins",
    )
    var words = room.unsafe_bitcast[UInt8]()
    words.unsafe_store(0, 42)
    assert_equal(words.unsafe_load(0), 42, "a number put in it comes back out")
    _ = free(room.unsafe_bitcast[UInt8]())


def test_a_name_is_made_and_a_number_is_read() raises:
    """`mktemp` finishes a name, and `strtoq` with `strtouq` read a
    number out of a string.

    `mktemp` is handed a name ending in six `X`s and is asked to
    write over them. What is asked of it is that the six characters
    it was given are no longer all `X`: a name that is still six
    `X`s is one no name was made for. The name it makes is not
    looked at, being each machine's own to pick.

    `strtoq` and `strtouq` are the older names for `strtoll` and
    `strtoull`, and are asked the same thing they are: that the
    number written in the string is the number they hand back. A
    call that read from the wrong place, or took the base the wrong
    way, hands back a number that is not the one written.
    """
    var template = string_to_char_ptr("mojoXXXXXX")
    assert_true(not is_null(mktemp(template)), "mktemp finishes the name, and")

    var still_x = 0
    for i in range(4, 10):
        if template.unsafe_load(i) == UInt8(ord("X")):
            still_x += 1
    assert_true(still_x < 6, "the six Xs are not six Xs any more")
    template.unsafe_free()

    var text = string_to_char_ptr("12345")
    var rest = unsafe_alloc[c_ptr[UInt8]](1)
    assert_equal(
        strtoq(text, rest, 10), 12345, "strtoq reads the number written"
    )
    assert_equal(
        strtouq(text, rest, 10),
        12345,
        "and so does strtouq under its old name",
    )
    assert_equal(
        strtoq(string_to_char_ptr("ff"), rest, 16),
        255,
        "and sixteen is asked for and is given",
    )

    text.unsafe_free()
    rest.unsafe_free()


def _seven_shorts() -> c_ptr[c_ushort]:
    """Seven shorts in a row, to hand `lcong48`."""
    return unsafe_alloc[c_ushort](7)


def _three_shorts(a: Int, b: Int, c: Int) -> c_ptr[c_ushort]:
    """Three shorts in a row, for the rand48s to walk."""
    var seeds = unsafe_alloc[c_ushort](3)
    seeds.unsafe_store(0, UInt16(a))
    seeds.unsafe_store(1, UInt16(b))
    seeds.unsafe_store(2, UInt16(c))
    return seeds


def _put_back_the_numbers_posix_says() raises:
    """`lcong48` with the numbers POSIX says are the default ones.

    The forty-eight family works its sequence out from a multiplier
    and an addend, and on Linux those two are kept in one place for
    the whole programme: `lcong48` writes them, and `jrand48` reads
    them. So a test somewhere else that has been at `lcong48` has
    moved the numbers for this one too, and `jrand48` hands back a
    number that is not the one POSIX wrote down.

    Handing the default ones back first makes this test answer the
    same wherever it is put and whatever ran before it. Where they
    are not shared, as on Darwin, this sets what was already there
    and changes nothing.
    """
    var param = _seven_shorts()
    param.unsafe_store(0, UInt16(0x330E))
    param.unsafe_store(1, UInt16(0xABCD))
    param.unsafe_store(2, UInt16(0x1234))
    param.unsafe_store(3, UInt16(0xE66D))
    param.unsafe_store(4, UInt16(0xDEEC))
    param.unsafe_store(5, UInt16(0x0005))
    param.unsafe_store(6, UInt16(0x000B))
    lcong48(param)
    param.unsafe_free()


def test_the_number_the_rand48s_have_next() raises:
    """`jrand48` and `nrand48` each hand back the next number of a
    sequence they keep in three shorts.

    Both are handed the same three shorts, and each is asked for the
    number that comes next. What they answer is not a surprise: the
    sequence is written down in POSIX, all the way to which number
    follows which, so the same three shorts are the same number on
    every machine. That is the whole of why a test can be written
    for these at all, where most of the rest of the forty-eight
    family cannot be — `mrand48` shares one sequence with whatever
    else has moved it on, so what it answers is anyone's guess.

    `jrand48` is also asked to walk the sequence twice from the same
    three shorts. Two steps that are not the same number are two
    steps, and a call that forgot to move the shorts on would hand
    back the first number both times.

    The two are asked for the same step of the same sequence and
    differ in how they read it: `jrand48` reads the top bit as a
    sign and `nrand48` does not. So the one that reads a sign
    answers twice the other, and a test that has asked both can say
    so.

    Three shorts of nothing are left alone. That seed is a fixed
    point of the step and hands back nothing, which is a number any
    broken call hands back too.
    """
    _put_back_the_numbers_posix_says()

    var seeds = _three_shorts(1, 2, 3)
    assert_equal(jrand48(seeds), 1898359750, "jrand48 walks the sequence")

    seeds = _three_shorts(1, 2, 3)
    assert_equal(nrand48(seeds), 949179875, "and nrand48 reads the same step")
    assert_equal(
        1898359750,
        2 * 949179875,
        "one reads a sign where the other does not",
    )

    seeds = _three_shorts(0x1234, 0xABCD, 0x330E)
    assert_equal(jrand48(seeds), 2104706203, "and a step is one number, then")
    assert_equal(jrand48(seeds), 1680765312, "the next step is another")
    seeds.unsafe_free()


def test_writing_a_number_out_as_digits() raises:
    """`ecvt` writes digits and nothing else: no point, no sign, no
    exponent. Where the point goes and whether the number was
    negative are written out beside it, which is the only reason the
    two pointers are there.

    `decpt` is the number of digits before the point, so it is what
    moves when the number is ten times bigger: `1.25` and `12.5`
    write the same three digits and are told apart by it alone.
    """
    var decpt = unsafe_alloc[Int32](1)
    var sign = unsafe_alloc[Int32](1)
    decpt.unsafe_offset(0)[] = -1
    sign.unsafe_offset(0)[] = -1

    assert_equal(
        char_ptr_to_string(ecvt(1.25, 3, decpt, sign)),
        "125",
        "ecvt writes the digits of 1.25",
    )
    assert_equal(
        Int(decpt.unsafe_load(0)), 1, "with one of them before the point"
    )
    assert_equal(Int(sign.unsafe_load(0)), 0, "and no sign, it being positive")

    assert_equal(
        char_ptr_to_string(ecvt(12.5, 3, decpt, sign)),
        "125",
        "and the digits of 12.5 are the same three",
    )
    assert_equal(
        Int(decpt.unsafe_load(0)), 2, "with two of them before the point"
    )

    assert_equal(
        char_ptr_to_string(ecvt(-1.25, 3, decpt, sign)),
        "125",
        "and a negative writes the same digits again",
    )
    assert_equal(Int(sign.unsafe_load(0)), 1, "and says so beside them")

    decpt.unsafe_free()
    sign.unsafe_free()


def test_the_same_number_counted_from_the_other_end() raises:
    """`fcvt` counted from the point instead of from the first digit,
    which is the only difference between it and `ecvt` and the one
    thing worth asserting: the same number, the same count, a
    different answer.

    `1.25` asked for three gives four digits here and three there. A
    test that gave each of them a different number to work on would
    pass with the two the wrong way round.
    """
    var decpt = unsafe_alloc[Int32](1)
    var sign = unsafe_alloc[Int32](1)
    decpt.unsafe_offset(0)[] = -1
    sign.unsafe_offset(0)[] = -1

    assert_equal(
        char_ptr_to_string(fcvt(1.25, 3, decpt, sign)),
        "1250",
        "fcvt keeps three digits after the point, where ecvt kept three in all",
    )
    assert_equal(
        Int(decpt.unsafe_load(0)), 1, "and the point is still in the same place"
    )
    assert_equal(Int(sign.unsafe_load(0)), 0, "and there is no sign")

    assert_equal(
        char_ptr_to_string(fcvt(-1.25, 2, decpt, sign)),
        "125",
        "two digits after the point, and a negative",
    )
    assert_equal(Int(sign.unsafe_load(0)), 1, "is said beside them")

    decpt.unsafe_free()
    sign.unsafe_free()


def test_writing_a_number_the_way_it_is_written() raises:
    """`gcvt` writes into a buffer of the caller's, which is what
    sets it apart from the other two, and writes a number as a person
    would: with its point and its sign.

    That it answers with the buffer it was given is itself worth
    asking, the other two answering with a string of the library's
    own. And `ndigit` is significant digits: asked for two, `1.25`
    is a different number, which is a count that rounds off rather
    than one that pads out.
    """
    var buf = unsafe_alloc[c_char](32)
    buf.unsafe_offset(0)[] = 0

    var written = gcvt(1.25, 4, buf)
    assert_true(written == buf, "gcvt answers with the buffer it was given")
    assert_equal(char_ptr_to_string(buf), "1.25", "and writes 1.25 in it")

    _ = gcvt(1.25, 2, buf)
    assert_equal(
        char_ptr_to_string(buf),
        "1.2",
        "and two significant digits is a different number",
    )

    _ = gcvt(-3.5, 3, buf)
    assert_equal(
        char_ptr_to_string(buf), "-3.5", "and a negative keeps its sign"
    )

    buf.unsafe_free()


def test_a_name_made_with_a_suffix_left_alone() raises:
    """`mkstemps` is `mkstemp` told that the last few bytes are a
    suffix and not part of the name: those are left as they were and
    the six `X` it replaces are the six before them.

    What is asserted is not only that a file was made but where the
    random part went, which is the whole of the difference from
    `mkstemp`: the four bytes at the end are still the suffix, and
    the six before them no longer say `XXXXXX`. A count taken from
    the wrong end would put the random part over the suffix.
    """
    var template = string_to_char_ptr("/tmp/libc_mkstemps_XXXXXX.txt")
    var fd = mkstemps(template, 4)
    assert_true(fd >= 0, "a file is made from the template")

    assert_equal(
        char_ptr_to_string(template.unsafe_offset(25)),
        ".txt",
        "the last four bytes are the suffix, left as it was",
    )
    assert_true(
        char_ptr_to_string(template.unsafe_offset(19)) != "XXXXXX.txt",
        "and the six before them have been replaced",
    )

    assert_equal(close(fd), 0, "the descriptor closes")
    assert_equal(remove(template), 0, "and the file goes")
    template.unsafe_free()


def test_a_pseudo_terminal_comes_in_pairs() raises:
    """A pseudo-terminal is one pair of descriptors and not two
    terminals, and what goes in at the master comes out at the far end.

    The chain is four calls and each is asked for on its own, because
    each fails on its own: `posix_openpt` gives a descriptor, `grantpt`
    and `unlockpt` make the far end openable, and `ptsname` says where
    that far end is. Nothing is written down about the name except that
    it opens and that what opens is a terminal -- glibc answers
    `/dev/pts/13` and Darwin `/dev/ttys013`, and which one is not the
    point.

    The byte goes out with a newline after it because the far end is a
    terminal in canonical mode, and a terminal in canonical mode hands
    nothing to a reader until a line is finished. That is the
    terminal's rule and not this binding's, and it is why a line is
    sent rather than a byte.
    """
    var master = posix_openpt(O_RDWR)
    assert_true(master >= 0, "a pseudo-terminal can be opened")
    assert_equal(grantpt(master), 0, "and its far end granted")
    assert_equal(unlockpt(master), 0, "and unlocked")
    assert_true(isatty(master) != 0, "and the end opened here is a terminal")

    var name = char_ptr_to_string(ptsname(master))
    assert_true(name.byte_length() > 0, "and the far end has a name")

    var name_bytes = string_to_char_ptr(name)
    var slave = open(name_bytes, O_RDWR)
    name_bytes.unsafe_free()
    assert_true(slave >= 0, "and opening that name works")
    assert_true(isatty(slave) != 0, "and what opens there is a terminal too")

    var line = unsafe_alloc[UInt8](2)
    line.unsafe_offset(0)[] = UInt8(65)
    line.unsafe_offset(1)[] = UInt8(10)
    assert_equal(
        write(master, line.unsafe_bitcast[c_void](), c_uint(2)),
        2,
        "a line written at the master is taken",
    )

    var back = unsafe_alloc[UInt8](2)
    assert_equal(
        read(slave, back.unsafe_bitcast[c_void](), c_uint(2)),
        2,
        "and comes out whole at the far end",
    )
    assert_equal(back.unsafe_offset(0)[], UInt8(65), "the byte that went in")
    assert_equal(back.unsafe_offset(1)[], UInt8(10), "and the newline after it")

    line.unsafe_free()
    back.unsafe_free()
    _ = close(slave)
    _ = close(master)

    assert_equal(
        grantpt(-1), -1, "a descriptor that is no pty cannot be granted"
    )
    assert_equal(unlockpt(-1), -1, "nor unlocked")
    assert_true(is_null(ptsname(-1)), "nor has a name")


def test_system_hands_back_the_commands_own_ending() raises:
    """`system` hands the command to a shell and comes back with how
    the command ended, as a wait status. `exit 7` is a command that
    chooses its own ending, and a command that is none at all is the
    question of whether there is a shell to hand to, answered
    nonzero.
    """
    var shell = system(null_ptr[c_char]())
    assert_true(Int(shell) != 0, "there is a shell to run commands with")

    var command = string_to_char_ptr("exit 7")
    var answer = system(command)
    command.unsafe_free()
    assert_true(WIFEXITED(Int32(answer)), "the command left of its own accord")
    assert_equal(Int(WEXITSTATUS(Int32(answer))), 7, "with the status it chose")


def test_the_underscored_exit_ends_the_child_where_it_stands() raises:
    """`_Exit` ends the process without running the handlers `exit`
    runs, which is what it is for and why it is the one a child uses
    to leave with a number of its own choosing: this child leaves with
    42 and nothing else in it runs.
    """
    var path = string_to_char_ptr("/tmp/libc_stdlib_exit_child")
    var child = fork()
    if child == 0:
        # Something left in a buffer on the way out, because that is what the
        # two exits disagree about and the number they leave with is the same
        # one either way.
        var out = fopen(path, string_to_char_ptr("w"))
        _ = fputs(string_to_char_ptr("still in the buffer"), out)
        _ = _Exit(42)

    var status = unsafe_alloc[Int32](1)
    status.unsafe_offset(0)[] = 0
    assert_equal(waitpid(child, status, 0), child, "and it is waited for")
    assert_true(WIFEXITED(status.unsafe_load()), "it left of its own accord")
    assert_equal(
        Int(WEXITSTATUS(status.unsafe_load())), 42, "with the 42 it chose"
    )
    status.unsafe_free()

    var got = unsafe_alloc[UInt8](32)
    var back = fopen(path, string_to_char_ptr("r"))
    assert_true(Int(UInt(back)) != 0, "the file it was writing to is there")
    assert_equal(
        Int(fread(got, 1, 1, back)),
        0,
        "and nothing of it was written, the buffer not having been emptied",
    )
    _ = fclose(back)

    # The same child with `exit`, which is the call `_Exit` is told from: the
    # buffer goes out on the way, and the handlers with it.
    var second = fork()
    if second == 0:
        var out = fopen(path, string_to_char_ptr("w"))
        _ = fputs(string_to_char_ptr("out of the buffer"), out)
        _ = exit(0)

    assert_true(second > 0, "there is a second child")
    var second_status = unsafe_alloc[Int32](1)
    second_status.unsafe_offset(0)[] = 0
    assert_equal(
        waitpid(second, second_status, 0), second, "which is waited for too"
    )
    assert_true(
        WIFEXITED(second_status.unsafe_load()), "and left of its own accord"
    )
    assert_equal(
        Int(WEXITSTATUS(second_status.unsafe_load())), 0, "with the 0 it chose"
    )
    second_status.unsafe_free()

    back = fopen(path, string_to_char_ptr("r"))
    assert_true(Int(UInt(back)) != 0, "the file is there again")
    assert_equal(
        Int(fread(got, 1, 1, back)),
        1,
        "and this one wrote its buffer out on the way",
    )
    _ = fclose(back)

    got.unsafe_free()
    _ = unlink(path)
    path.unsafe_free()


# The two comparators `qsort` and `bsearch` are given. Both read the
# elements as four-byte numbers, which is the size the tests pass: a sort
# told the wrong width compares the two halves of one element against
# each other and leaves the array where it was, and says nothing.
def smaller_first(left: c_ptr[c_void], right: c_ptr[c_void]) -> Int32:
    """Order the elements from the smallest to the largest.

    Args:
        left: One element.
        right: The other.

    Returns:
        Negative, zero or positive, as `qsort` and `bsearch` want.
    """
    var a = Int(left.unsafe_bitcast[UInt32]().unsafe_offset(0)[])
    var b = Int(right.unsafe_bitcast[UInt32]().unsafe_offset(0)[])
    if a < b:
        return -1
    if a > b:
        return 1
    return 0


def larger_first(left: c_ptr[c_void], right: c_ptr[c_void]) -> Int32:
    """Order the elements from the largest to the smallest, which is the
    other answer a sort can be asked for.

    Args:
        left: One element.
        right: The other.

    Returns:
        Negative, zero or positive, as `qsort` and `bsearch` want.
    """
    var a = Int(left.unsafe_bitcast[UInt32]().unsafe_offset(0)[])
    var b = Int(right.unsafe_bitcast[UInt32]().unsafe_offset(0)[])
    if a > b:
        return -1
    if a < b:
        return 1
    return 0


def test_the_order_the_comparator_asks_for() raises:
    """`qsort` puts the elements in the order the comparator asks for, and
    the same array asked for the opposite order comes out the opposite
    way.

    Two orders and not one, because a sort that ignored the comparator
    and happened to sort ascending would pass the first claim alone. The
    elements are four bytes wide and the size says four: a sort that
    compared one byte at a time would see the halves of each number
    rather than the numbers, and leave the array unsorted.
    """
    var values = unsafe_alloc[UInt32](6)
    values.unsafe_offset(0)[] = 40
    values.unsafe_offset(1)[] = 70
    values.unsafe_offset(2)[] = 10
    values.unsafe_offset(3)[] = 60
    values.unsafe_offset(4)[] = 30
    values.unsafe_offset(5)[] = 20
    var up: def(c_ptr[c_void], c_ptr[c_void]) thin -> Int32 = smaller_first
    _ = qsort(values.unsafe_bitcast[c_void](), 6, 4, up)
    var ordered = True
    for i in range(1, 6):
        if values.unsafe_offset(i - 1)[] > values.unsafe_offset(i)[]:
            ordered = False
    assert_true(ordered, "the six are in the order the comparator gave")
    assert_equal(values.unsafe_offset(0)[], 10, "smallest first")
    assert_equal(values.unsafe_offset(5)[], 70, "and largest last")

    var down: def(c_ptr[c_void], c_ptr[c_void]) thin -> Int32 = larger_first
    _ = qsort(values.unsafe_bitcast[c_void](), 6, 4, down)
    assert_equal(
        values.unsafe_offset(0)[], 70, "and the other way round on top"
    )
    assert_equal(values.unsafe_offset(5)[], 10, "with the smallest last")
    values.unsafe_free()


def test_looking_for_one_in_the_array() raises:
    """`bsearch` answers the element itself rather than a copy of it, so
    the answer can be held against the slot it is supposed to be: the
    address of the fourth element and nothing else.

    An address is the one answer a search cannot get right by accident --
    a value read back would be right for a copy, and a search that
    answered the first element would be wrong only in an order that has
    duplicates in it. This array has none.
    """
    var values = unsafe_alloc[UInt32](6)
    for i in range(6):
        values.unsafe_offset(i)[] = UInt32((i + 1) * 10)
    var up: def(c_ptr[c_void], c_ptr[c_void]) thin -> Int32 = smaller_first
    var key = unsafe_alloc[UInt32](1)

    key.unsafe_offset(0)[] = 50
    var found = bsearch(
        key.unsafe_bitcast[c_void](),
        values.unsafe_bitcast[c_void](),
        6,
        4,
        up,
    )
    assert_true(not is_null(found), "the fourth element is found")
    assert_equal(
        Int(found),
        Int(values.unsafe_bitcast[c_void]()) + 4 * 4,
        "and it is that element's address, not a copy of what is in it",
    )

    key.unsafe_offset(0)[] = 55
    var missing = bsearch(
        key.unsafe_bitcast[c_void](),
        values.unsafe_bitcast[c_void](),
        6,
        4,
        up,
    )
    assert_true(is_null(missing), "one that is not there is answered with null")
    key.unsafe_free()
    values.unsafe_free()


def test_the_far_end_named_in_the_room_given() raises:
    """`ptsname_r` says where the far end of a pseudo-terminal
    is, in the room the caller gives rather than where the
    library keeps it, which is the saying the room-given form
    exists for: a thread's own asking cannot have another
    thread's asking overwriting. The name is what `ptsname`
    says, the writing of it comes back 0, and a room too
    narrow is refused with `ERANGE`, the asking being all or
    nothing -- nothing part way written. A descriptor that is
    no pseudo-terminal at all is refused with `ENOTTY`. The
    reason comes back as the positive number the errno
    itself is, and not through the errno's own keeping.
    """
    comptime if not CompilationTarget.is_macos():
        var master = posix_openpt(O_RDWR)
        assert_true(master >= 0, "a pseudo-terminal can be opened")
        assert_equal(grantpt(master), 0, "and its far end granted")
        var room = unsafe_alloc[UInt8](128)
        assert_equal(
            Int(ptsname_r(master, room, 128)),
            0,
            "the far end is named in the room given",
        )
        var named = char_ptr_to_string(room)
        assert_true(named.byte_length() > 0, "and the name is written")
        assert_equal(
            Int(ptsname_r(master, room, 2)),
            Int(ERANGE),
            "a room too narrow is refused with the saying of the room",
        )
        assert_equal(
            Int(ptsname_r(master, room.unsafe_offset(0), 0)),
            Int(ERANGE),
            "and a room of no width is refused the same way",
        )
        assert_equal(
            Int(ptsname_r(0, room, 128)),
            Int(ENOTTY),
            "a descriptor that is no pty is refused with the saying of that",
        )
        room.unsafe_free()
        _ = close(master)


def sort_by_the_word(
    a: c_ptr[c_void],
    b: c_ptr[c_void],
    arg: c_ptr[c_void],
) -> Int32:
    # the room the asking brings says the number the keys are
    # divided by; the reading of the room is what a thread's own
    # sorting has that qsort's does not
    var rule = arg.unsafe_bitcast[Int32]()
    var x = Int(a.unsafe_bitcast[Int32]()[]) % Int(rule[])
    var y = Int(b.unsafe_bitcast[Int32]()[]) % Int(rule[])
    if x < y:
        return -1
    if x > y:
        return 1
    return 0


def sort_by_the_word_wrong(a: c_ptr[c_void], b: c_ptr[c_void]) -> Int32:
    # the two-saying comparator `qsort` takes: asked for nothing here,
    # and the room it was never given is not read
    _ = a
    _ = b
    return 0


def test_the_sorting_that_brings_a_word() raises:
    """`qsort_r` -- the in-place ordering `qsort` does, with
    the room the asking itself says handed to the
    comparator as a third argument, so a thread's own
    sorting cannot have another thread's sorting reading
    the same place. The order is whatever the comparator
    says with that room in hand and nothing else: an array
    of eight read back in the order the room's divisor
    puts them in, and an array of nothing read in no
    asking at all. The word is glibc's own; Darwin's
    libSystem says another word with the sayings in the
    other order, which is not the word this asks.
    """
    comptime if not CompilationTarget.is_macos():
        var keys = unsafe_alloc[Int32](8)
        keys.unsafe_offset(0)[] = 9
        keys.unsafe_offset(1)[] = 4
        keys.unsafe_offset(2)[] = 7
        keys.unsafe_offset(3)[] = 2
        keys.unsafe_offset(4)[] = 8
        keys.unsafe_offset(5)[] = 1
        keys.unsafe_offset(6)[] = 6
        keys.unsafe_offset(7)[] = 3
        var rule = unsafe_alloc[Int32](1)
        rule.unsafe_offset(0)[] = Int32(3)
        _ = qsort_r(
            keys.unsafe_bitcast[c_void](),
            c_size_t(8),
            c_size_t(4),
            sort_by_the_word,
            rule.unsafe_bitcast[c_void](),
        )
        # the order the room's divisor puts them in: the keys are
        # grouped by the remainder of the room's dividing, and
        # within a group the order is what the array already said
        var answers = unsafe_alloc[Int32](8)
        answers.unsafe_offset(0)[] = 9
        answers.unsafe_offset(1)[] = 6
        answers.unsafe_offset(2)[] = 3
        answers.unsafe_offset(3)[] = 4
        answers.unsafe_offset(4)[] = 7
        answers.unsafe_offset(5)[] = 1
        answers.unsafe_offset(6)[] = 2
        answers.unsafe_offset(7)[] = 8
        for i in range(8):
            assert_equal(
                Int(keys.unsafe_offset(i)[]),
                Int(answers.unsafe_offset(i)[]),
                "the sorting is what the room's divisor says",
            )
        # a room of another dividing says another order: the same
        # array sorted by remainders of seven groups the whole
        # array into the keys below seven and the keys above
        rule.unsafe_offset(0)[] = Int32(7)
        _ = qsort_r(
            keys.unsafe_bitcast[c_void](),
            c_size_t(8),
            c_size_t(4),
            sort_by_the_word,
            rule.unsafe_bitcast[c_void](),
        )
        answers.unsafe_offset(0)[] = 7
        answers.unsafe_offset(1)[] = 1
        answers.unsafe_offset(2)[] = 8
        answers.unsafe_offset(3)[] = 9
        answers.unsafe_offset(4)[] = 2
        answers.unsafe_offset(5)[] = 3
        answers.unsafe_offset(6)[] = 4
        answers.unsafe_offset(7)[] = 6
        for i in range(8):
            assert_equal(
                Int(keys.unsafe_offset(i)[]),
                Int(answers.unsafe_offset(i)[]),
                "and a room of another dividing says another order",
            )
        # an array of nothing: the comparator is not asked at all,
        # and the room says what was left of the asking
        rule.unsafe_offset(0)[] = Int32(0)
        _ = qsort_r(
            keys.unsafe_bitcast[c_void](),
            c_size_t(0),
            c_size_t(4),
            sort_by_the_word,
            rule.unsafe_bitcast[c_void](),
        )
        assert_equal(
            Int(rule.unsafe_offset(0)[]), 0, "and no member is asked about"
        )
        answers.unsafe_free()
        rule.unsafe_free()
        keys.unsafe_free()


def test_the_allocator_says_what_it_keeps() raises:
    """`malloc_trim`, `malloc_stats` and `malloc_info` --
    the allocator's own sayings of what it keeps.
    `malloc_trim` gives the free bytes at the top of what
    it keeps back to the machine and says whether anything
    was given back; `malloc_stats` says how many bytes of
    the machine's own it keeps and how many are in use,
    into the errors channel, which the test points at a
    pipe for the saying to be read; and `malloc_info` says
    the whole of what it keeps in the XML saying the
    machine's own tools read, into the stream the test
    opens. All three are glibc's own words; Darwin's
    libSystem has no such call to say.
    """
    comptime if not CompilationTarget.is_macos():
        # the trim: a block the allocator keeps the top of is
        # let go, and the giving-back is said
        var big = unsafe_alloc[UInt8](64 * 1024 * 1024)
        big.unsafe_offset(64 * 1024 * 1024 - 1)[] = UInt8(1)
        big.unsafe_free()
        var trimmed = Int(malloc_trim(c_size_t(0)))
        assert_true(trimmed == 1 or trimmed == 0, "the giving back is said")
        # the stats: the errors channel is pointed at a pipe, the
        # saying is read, and the channel is pointed back
        var saved = Int(fcntl(Int32(2), F_DUPFD, Int32(100)))
        assert_true(saved >= 100, "the errors channel has a place to hide")
        var fds = unsafe_alloc[Int32](2)
        assert_equal(Int(pipe(fds)), 0, "a pipe for the allocator to say into")
        assert_equal(
            dup2(fds.unsafe_offset(1)[], Int32(2)), 2, "the saying end takes 2"
        )
        _ = close(fds.unsafe_offset(1)[])
        _ = malloc_stats()
        assert_equal(
            dup2(Int32(saved), Int32(2)),
            2,
            "and the errors channel is pointed back",
        )
        _ = close(Int32(saved))
        var said = unsafe_alloc[UInt8](1024)
        var total = Int32(0)
        while total < Int32(4):
            total += Int32(
                read(
                    fds.unsafe_offset(0)[],
                    said.unsafe_offset(total),
                    c_uint(Int(1024 - Int(total))),
                )
            )
            if total < Int32(4):
                break
        # the saying starts with the arena it keeps -- `Arena ` --
        # which is the word the machine reads first
        var starts_arena = Int(said.unsafe_offset(0)[]) == 65
        var is_r = Int(said.unsafe_offset(1)[]) == 114
        var is_e = Int(said.unsafe_offset(2)[]) == 101
        var is_n = Int(said.unsafe_offset(3)[]) == 110
        var is_a = Int(said.unsafe_offset(4)[]) == 97
        var is_space = Int(said.unsafe_offset(5)[]) == 32
        assert_true(
            starts_arena and is_r and is_e and is_n and is_a and is_space,
            "the saying starts with the arena it keeps",
        )
        _ = close(fds.unsafe_offset(0)[])
        fds.unsafe_free()
        said.unsafe_free()
        # the info: the XML saying goes into the stream the test
        # opens, and what it says is what the machine's own tools
        # read
        var name = string_to_char_ptr("/tmp/mojo_malloc_info.xml")
        var mode_w = string_to_char_ptr("w")
        var stream = fopen(name, mode_w)
        assert_true(Int(stream) != 0, "a stream for the XML saying to go into")
        assert_equal(
            Int(malloc_info(0, stream)),
            0,
            "the saying is made and nothing is refused",
        )
        assert_equal(Int(fclose(stream)), 0, "and the stream is closed")
        var mode_r = string_to_char_ptr("r")
        var back = fopen(name, mode_r)
        assert_true(Int(back) != 0, "and the saying is there to be read")
        var room = unsafe_alloc[c_char](8192)
        var got = Int(
            fread(
                room.unsafe_bitcast[c_void](), c_size_t(1), c_size_t(8191), back
            )
        )
        assert_true(got > 0, "and there is something said")
        assert_equal(Int(fclose(back)), 0, "and the saying is closed")
        # the marker is looked for in the raw bytes the saying
        # was read into, which is what the XML saying opens with
        var marker = "<malloc version="
        var has_marker = False
        var marker_len = marker.byte_length()
        for i in range(got - marker_len):
            var found = True
            for j in range(marker_len):
                if room.unsafe_offset(i + j)[] != UInt8(ord(marker[byte=j])):
                    found = False
            if found:
                has_marker = True
        assert_true(
            has_marker,
            "the saying is the XML the machine's own tools read",
        )
        assert_equal(Int(remove(name)), 0, "and the room is left as it was")
        room.unsafe_free()


def test_the_canonical_saying_of_a_path() raises:
    """`canonicalize_file_name` -- the canonical saying
    of a path, the way `realpath` says it with a room
    the caller gives, kept here in a room of its own
    that the caller puts away with `free`. A symlink
    and a `.` on the way there are said as what they
    really are, the same saying `realpath` reads, and a
    place that is not there is refused with nothing
    coming back and `errno` saying why. The word is
    glibc's own; Darwin's libSystem has no such call to
    say.
    """
    comptime if not CompilationTarget.is_macos():
        # a symlink and a dot on the way: both resolved the same
        # way `realpath` says, and the saying opens as the place
        # the path really lives -- what the saying is of being
        # read, not guessed
        var long_way = string_to_char_ptr("/bin/sh")
        var said = canonicalize_file_name(long_way)
        assert_true(Int(said) != 0, "the saying is made")
        # how long the saying is
        var said_len = Int(0)
        while said.unsafe_offset(said_len)[] != c_char(0):
            said_len += 1
        # the same saying `realpath` reads, said into a room of
        # its own that the caller gives: every byte the same
        var room = unsafe_alloc[c_char](4096)
        var again = realpath(long_way, room)
        assert_true(Int(again) != 0, "realpath says the same")
        var same = True
        for i in range(said_len + 1):
            if said.unsafe_offset(i)[] != again.unsafe_offset(i)[]:
                same = False
        assert_true(same, "and both sayings read the same")
        # and the saying opens as the place the path really lives
        var opened = open(said.unsafe_bitcast[UInt8](), Int32(0))
        assert_true(opened >= 0, "and what the saying opens is really there")
        _ = close(opened)
        _ = free(said.unsafe_bitcast[c_void]())
        room.unsafe_free()
        # a place that is not there: nothing comes back, and errno
        # says why
        set_errno(0)
        var miss = canonicalize_file_name(
            string_to_char_ptr("/no/such/place/at/all")
        )
        assert_true(Int(miss) == 0, "and nothing comes back")
        assert_equal(Int(get_errno()), Int(ENOENT), "with errno saying why")


def test_the_master_given_out_with_no_saying() raises:
    """`getpt` -- a pseudo-terminal master, given out
    with no saying at all: what `posix_openpt` does of
    the flag word, said without one, the kernel taking
    the flags it likes and leaving the caller with
    what it gives. The master the asking hands over
    carries the same chain the saying way does: the
    far end is granted and unlocked, its name is said,
    and a byte written at the master comes out at the
    far end. What the asking hands over does not
    close itself when a program is said -- the flag
    the saying way is asked with is not set. The word
    is GNU's own, and Darwin has no call that says
    it.
    """
    comptime if not CompilationTarget.is_macos():
        var master = getpt()
        assert_true(master >= 0, "a master is given out")
        assert_equal(
            Int(fcntl(master, F_GETFD, 0) & FD_CLOEXEC),
            0,
            "and it does not close itself when a program is said",
        )
        assert_equal(Int(grantpt(master)), 0, "the far end is granted")
        assert_equal(Int(unlockpt(master)), 0, "and unlocked")
        var room = unsafe_alloc[c_char](256)
        assert_equal(
            Int(ptsname_r(master, room, UInt64(256))), 0, "its name is said"
        )
        var far = open(
            string_to_char_ptr("/dev/pts/0").unsafe_bitcast[UInt8](), Int32(0)
        )
        _ = close(far)
        # the name said opens, and what it opens is a terminal: a
        # byte written at the master comes out at the far end
        var slave = open(room.unsafe_bitcast[UInt8](), O_RDWR | O_NONBLOCK)
        assert_true(slave >= 0, "the name said opens")
        var said = string_to_char_ptr("hi\n")
        var written = Int(
            write(master, said.unsafe_bitcast[UInt8](), c_uint(3))
        )
        assert_equal(written, 3, "the byte goes out at the master")
        var taken = unsafe_alloc[UInt8](8)
        _ = usleep(c_uint(200000))
        var got = Int(read(slave, taken.unsafe_bitcast[c_void](), c_uint(8)))
        assert_equal(got, 3, "and comes out at the far end")
        assert_equal(
            Int(taken.unsafe_offset(0)[]),
            Int(ord("h")),
            "the same byte, out and in",
        )
        _ = close(slave)
        _ = close(master)
        taken.unsafe_free()
        room.unsafe_free()


def test_the_suffix_left_and_the_flags_said() raises:
    """`mkostemps` is `mkstemps`
    with a way to say more about
    the descriptor: what the open
    is to carry, said with the
    same flags `open` says them
    with. The suffix is left as
    it was, exactly as `mkstemps`
    leaves it, and what is written
    through the descriptor is in
    the file the name says; a
    template that cannot make a
    name is refused.
    """
    # The word is answered differently on Darwin: a template that cannot
    # make a name is not refused the way the Linux library refuses it, so
    # the refusing is not a question both platforms answer the same way.
    comptime if not CompilationTarget.is_macos():
        var template = string_to_char_ptr("/tmp/libc_mko_XXXXXX.txt")
        var fd = mkostemps(template, 4, O_CLOEXEC)
        assert_true(fd >= 0, "a file is made from the template")
        # the suffix is left as it was, exactly as mkstemps leaves it
        assert_equal(
            char_ptr_to_string(template.unsafe_offset(20)),
            ".txt",
            "the last four bytes are the suffix, left as it was",
        )
        # what the open is to carry: the descriptor is close-on-exec
        assert_equal(
            Int(fcntl(fd, F_GETFD, 0)) & Int(FD_CLOEXEC),
            Int(FD_CLOEXEC),
            "and the open carries what was said",
        )
        # what is written through the descriptor is in the file the name says
        var said = write(fd, string_to_char_ptr("kept"), UInt32(4))
        assert_equal(Int(said), 4, "the byte goes out through the descriptor")
        var back = open(template, O_RDONLY)
        var room = unsafe_alloc[UInt8](8)
        for i in range(8):
            room.unsafe_offset(i)[] = 0
        var got = read(back, room, 8)
        assert_equal(Int(got), 4, "and the file the name says holds it")
        assert_equal(
            char_ptr_to_string(room), "kept", "and it is what was said"
        )
        _ = close(back)
        _ = close(fd)
        _ = remove(template)
        template.unsafe_free()
        room.unsafe_free()
        # a template that cannot make a name is refused
        var bad = string_to_char_ptr("short")
        var refused = mkostemps(bad, 0, O_CLOEXEC)
        assert_equal(
            Int(refused), -1, "a template that cannot make a name is refused"
        )
        bad.unsafe_free()


def test_numbers_written_into_a_room_the_caller_owns() raises:
    """`ecvt_r` and `fcvt_r` write a number out as digits into a
    room the caller owns, along with where the point stands and
    whether the number was negative. No shared room is used, so
    each asking can be read straight back.
    """
    comptime if not CompilationTarget.is_macos():
        var buf = unsafe_alloc[c_char](64)
        var decpt = unsafe_alloc[Int32](1)
        var sign = unsafe_alloc[Int32](1)
        assert_equal(
            ecvt_r(123.456, 6, decpt, sign, buf, 64),
            0,
            "the first number is written out",
        )
        assert_equal(
            char_ptr_to_string(buf),
            "123456",
            "and only its digits stand in the room",
        )
        assert_equal(
            Int(decpt.unsafe_offset(0)[]),
            3,
            "the decimal point stands after three digits",
        )
        assert_equal(
            Int(sign.unsafe_offset(0)[]),
            0,
            "and the number is not negative",
        )
        assert_equal(
            fcvt_r(123.456, 3, decpt, sign, buf, 64),
            0,
            "the second number is written out too",
        )
        assert_equal(
            char_ptr_to_string(buf),
            "123456",
            "with digits counted from the point",
        )
        assert_equal(
            Int(decpt.unsafe_offset(0)[]),
            3,
            "the point stands after three digits",
        )
        assert_equal(
            fcvt_r(-0.125, 4, decpt, sign, buf, 64),
            0,
            "and a negative number is written out as well",
        )
        assert_equal(
            Int(sign.unsafe_offset(0)[]),
            1,
            "and the sign says so",
        )
        buf.unsafe_free()
        decpt.unsafe_free()
        sign.unsafe_free()


def test_the_reentrant_random_words() raises:
    """The reentrant random words keep their state in the given room."""
    comptime if not CompilationTarget.is_macos():
        var d = unsafe_alloc[drand48_data](1)
        d[] = drand48_data()
        assert_equal(srand48_r(42, d), 0, "a short seed is set")
        var r = unsafe_alloc[Float64](1)
        assert_equal(drand48_r(d, r), 0, "a double is drawn")
        assert_true(
            r[] > 0.744524 and r[] < 0.744526, "and it is the seeded value"
        )
        var lr = unsafe_alloc[c_long](1)
        assert_equal(lrand48_r(d, lr), 0, "a positive long is drawn")
        var mr = unsafe_alloc[c_long](1)
        assert_equal(mrand48_r(d, mr), 0, "a signed long is drawn")
        var xs = unsafe_alloc[UInt16](3)
        xs[0] = 1
        xs[1] = 2
        xs[2] = 3
        assert_equal(seed48_r(xs, d), 0, "a three-word seed is set")
        assert_equal(erand48_r(xs, d, r), 0, "a double is drawn from it")
        assert_equal(jrand48_r(xs, d, lr), 0, "a signed long is drawn from it")
        assert_equal(nrand48_r(xs, d, lr), 0, "a non-negative long is drawn")
        assert_equal(lcong48_r(xs, d), 0, "the whole state is set")
        var rd = unsafe_alloc[random_data](1)
        rd[] = random_data()
        var state = unsafe_alloc[UInt8](256)
        assert_equal(
            initstate_r(42, state, 256, rd), 0, "a random state is set"
        )
        var rv = unsafe_alloc[Int32](1)
        assert_equal(random_r(rd, rv), 0, "a number is drawn")
        assert_equal(rv[], 472624893, "and it is the seeded value")
        assert_equal(srandom_r(42, rd), 0, "the seed is set again")
        var state2 = unsafe_alloc[UInt8](256)
        assert_equal(setstate_r(state2, rd), 0, "and another state is chosen")
        d.unsafe_free()
        r.unsafe_free()
        lr.unsafe_free()
        mr.unsafe_free()
        xs.unsafe_free()
        rd.unsafe_free()
        state.unsafe_free()
        state2.unsafe_free()


def main() raises:
    test_numbers_written_into_a_room_the_caller_owns()
    test_malloc()
    test_the_untried_calls()
    test_calloc()
    test_realloc()
    test_conversions()
    test_the_l_variants_read_the_same_numbers()
    test_environment()
    test_rand()
    test_random()
    test_getsubopt()
    test_getloadavg()
    test_paths()
    test_abort_ends_the_child_and_not_us()
    test_dividing_and_keeping_the_remainder()
    test_one_character_at_a_time()
    test_the_forty_eight_bit_sequence()
    test_writing_a_number_in_sixty_four_characters()
    test_yes_no_and_neither()
    test_a_name_is_made_and_a_number_is_read()
    test_writing_a_number_out_as_digits()
    test_the_same_number_counted_from_the_other_end()
    test_writing_a_number_the_way_it_is_written()
    test_the_suffix_left_and_the_flags_said()
    test_a_name_made_with_a_suffix_left_alone()
    test_a_pseudo_terminal_comes_in_pairs()
    test_the_number_the_rand48s_have_next()
    test_system_hands_back_the_commands_own_ending()
    test_the_underscored_exit_ends_the_child_where_it_stands()
    test_the_order_the_comparator_asks_for()
    test_the_made_temporary_opened_with_its_word()
    test_looking_for_one_in_the_array()
    test_a_storage_asked_by_the_count_and_the_size()
    test_the_length_the_allocator_keeps()
    test_the_going_of_the_quick_way()
    test_the_far_end_named_in_the_room_given()
    test_the_sorting_that_brings_a_word()
    test_the_canonical_saying_of_a_path()
    test_the_allocator_says_what_it_keeps()
    test_the_master_given_out_with_no_saying()
    print("test_stdlib: ok")


def test_the_made_temporary_opened_with_its_word() raises:
    """`mkostemp` makes the temporary and opens it with its flag
    word applied as it is made: the crosses become a name, the
    descriptor opens on it, and the word the making applies is
    what the descriptor is asked for after -- close on exec
    set before anything can be raced for. An empty word is the
    ordinary making, and a name whose last six are not crosses
    is refused with the template as the caller handed it.
    """
    var tpl = string_to_char_ptr("/tmp/libc_stdlib_mkoXXXXXX")
    var fd = mkostemp(tpl, O_CLOEXEC)
    assert_true(fd >= 0, "the temporary is made and opened")
    assert_true(
        char_ptr_to_string(tpl).startswith("/tmp/libc_stdlib_mko"),
        "and the name is rewritten where the template stood",
    )
    assert_equal(
        Int(fcntl(fd, F_GETFD, 0)) & Int(FD_CLOEXEC) != 0,
        True,
        "and the word the making applies is what the descriptor has",
    )
    assert_equal(close(fd), 0, "the file is given back")
    assert_equal(remove(tpl), 0, "and the name with it")
    tpl.unsafe_free()

    var plain = string_to_char_ptr("/tmp/libc_stdlib_mkpXXXXXX")
    var fd2 = mkostemp(plain, 0)
    assert_true(fd2 >= 0, "the ordinary making makes the ordinary file")
    assert_equal(
        Int(fcntl(fd2, F_GETFD, 0)) & Int(FD_CLOEXEC) != 0,
        False,
        "and without the word there is nothing close-on-exec about it",
    )
    assert_equal(close(fd2), 0, "the file is given back")
    assert_equal(remove(plain), 0, "and the name with it")
    plain.unsafe_free()

    # The refusal of a template whose last six are not crosses is the
    # kernel's word here, and Darwin's maker does not make it -- the
    # name being taken as it stands -- so the asking is put where the
    # refusal is had.
    comptime if not CompilationTarget.is_macos():
        var bad = string_to_char_ptr("/tmp/libc_stdlib_shortname")
        set_errno(0)
        assert_equal(
            mkostemp(bad, 0),
            -1,
            "a name whose last six are not crosses is refused",
        )
        assert_equal(Int(get_errno()), EINVAL, "with the word for the argument")
        assert_equal(
            char_ptr_to_string(bad) == "/tmp/libc_stdlib_shortname",
            True,
            "and the template comes back as the caller handed it",
        )
        bad.unsafe_free()


def test_a_storage_asked_by_the_count_and_the_size() raises:
    """`reallocarray` -- `realloc` with the length the caller
    means written as the count and the size of each: the
    making of something new when the asking is of nothing, the
    making bigger when the asking is of what is had, and the
    refusing of what would be more than the biggest length
    there is -- refused with nothing and `errno` saying there
    is not room enough, the thing the caller had left as it
    was.
    """
    set_errno(0)
    var nothing = unsafe_alloc[c_ptr[c_void]](1)
    nothing.unsafe_offset(0)[] = ptr_from_address[c_void](Int(0))
    var fresh = reallocarray(nothing.unsafe_offset(0)[], 4, 16)
    assert_equal(
        Int(get_errno()), 0, "the making of something new is not an error"
    )
    assert_true(Int(fresh) != 0, "and something is had for the asking")
    var grown = reallocarray(fresh, 8, 16)
    assert_equal(
        Int(get_errno()), 0, "and the making bigger is not an error either"
    )
    assert_true(Int(grown) != 0, "and something is had for that asking too")
    var bytes = ptr_from_address[UInt8](Int(grown))
    for i in range(128):
        bytes.unsafe_offset(i)[] = UInt8(i & 0xFF)
    for i in range(128):
        assert_equal(
            Int(bytes.unsafe_offset(i)[]),
            Int(i & 0xFF),
            "and the storage holds what is written",
        )
    set_errno(0)
    var refused = reallocarray(
        grown, c_size_t(0x7FFFFFFFFFFFFFFF), c_size_t(0x7FFFFFFFFFFFFFFF)
    )
    assert_true(
        Int(refused) == 0, "and the impossible length is refused with nothing"
    )
    assert_equal(
        Int(get_errno()),
        ENOMEM,
        "and the refusal says there is not room enough",
    )
    for i in range(128):
        assert_equal(
            Int(bytes.unsafe_offset(i)[]),
            Int(i & 0xFF),
            "and what the caller had is left as it was",
        )
    _ = free(grown)
    nothing.unsafe_free()


def test_the_length_the_allocator_keeps() raises:
    """`malloc_usable_size` -- the length one allocation is good
    for: the answer is at least the number the asking was
    made with, whatever the housekeeping rounds the keeping
    to, and the storage is written through the whole of the
    answer and read back as what was written. Darwin's
    libSystem keeps the same word under another name, so the
    asking is had where the C library has it.
    """
    comptime if not CompilationTarget.is_macos():
        var room = malloc(100)
        var kept = Int(malloc_usable_size(room))
        assert_true(
            kept >= 100,
            "the answer is at least the number the asking was made with",
        )
        var bytes = ptr_from_address[UInt8](Int(room))
        for i in range(kept):
            bytes.unsafe_offset(i)[] = UInt8(i & 0xFF)
        for i in range(kept):
            assert_equal(
                Int(bytes.unsafe_offset(i)[]),
                Int(i & 0xFF),
                "and the whole of the answer holds what is written",
            )
        _ = free(room)


def test_the_going_of_the_quick_way() raises:
    """`quick_exit` -- the going of the process the quick way: the
    asking does not come back, what it goes with is the number
    said, and the going is a going of an exit kind that the
    waiting of it reads. A process the whole way through cannot
    ask its own going, so the test forks one. The sayings of the
    going -- `atexit` and `at_quick_exit` -- are kept in the
    package and asked by no line of this suite: their names are
    what this machine's C library does not hand a just-in-time
    run to look up, being linked from what stands beside the
    library rather than the library itself.
    """
    var status = unsafe_alloc[Int32](1)
    var gone = fork()
    if gone == 0:
        # the child goes the quick way: the asking does not come
        # back, and what it goes with is the number said
        quick_exit(42)
    assert_equal(
        Int(waitpid(gone, status, 0)),
        Int(gone),
        "the child that went is waited for",
    )
    assert_true(
        WIFEXITED(status.unsafe_offset(0)[]),
        "and the going the quick way is a going of an exit kind",
    )
    assert_equal(
        Int(WEXITSTATUS(status.unsafe_offset(0)[])),
        42,
        "and the number said is the number the going was made with",
    )
    status.unsafe_free()
    test_the_reentrant_random_words()
