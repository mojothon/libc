from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal, assert_true

from libc.stdlib import free
from libc.string import (
    memrchr,
    bcmp,
    bcopy,
    bzero,
    ffs,
    ffsl,
    ffsll,
    index,
    memccpy,
    memchr,
    memcmp,
    memcpy,
    memmem,
    memmove,
    mempcopy,
    rindex,
    stpcpy,
    stpncpy,
    strcasecmp,
    strcasecmp_l,
    strcasestr,
    strcat,
    strchr,
    strcmp,
    strverscmp,
    strcoll,
    strcoll_l,
    strcpy,
    strcspn,
    strdup,
    strerror,
    strerror_r,
    strerror_l,
    strlen,
    strncasecmp,
    strncasecmp_l,
    strncat,
    strncmp,
    strncpy,
    strndup,
    strnlen,
    strpbrk,
    strrchr,
    strsep,
    strsignal,
    strspn,
    strstr,
    strtok,
    strtok_r,
    strxfrm,
    strxfrm_l,
)
from libc.constant import c_ptr
from libc.locale import LC_ALL, LC_ALL_MASK, Locale, freelocale, newlocale
from libc.utils import (
    char_ptr_to_string,
    is_null,
    null_ptr,
    string_to_char_ptr,
)


def test_strlen() raises:
    var s = string_to_char_ptr("libc")
    assert_equal(Int(strlen(s)), 4)
    assert_equal(Int(strnlen(s, 32)), 4)
    s.unsafe_free()


def test_strcpy() raises:
    var src = string_to_char_ptr("hello, libc")
    # The destination starts with something in it: a copy that appends
    # instead of overwrites -- `strcat` in `strcpy`'s place, which no
    # test noticed until the sweep pointed one at the other -- leaves
    # the old bytes where they were, and the answer shows it.
    var dst = unsafe_alloc[UInt8](32)
    dst.unsafe_store(0, UInt8(ord("o")))
    dst.unsafe_store(1, UInt8(ord("l")))
    dst.unsafe_store(2, UInt8(ord("d")))
    dst.unsafe_store(3, 0)
    _ = strcpy(dst, src)
    assert_equal(char_ptr_to_string(dst), "hello, libc", "strcpy overwrites")
    dst.unsafe_free()
    src.unsafe_free()


def test_memcmp_and_memchr() raises:
    var abc = string_to_char_ptr("abc")
    var abd = string_to_char_ptr("abd")

    assert_equal(
        Int(
            memcmp(
                abc.unsafe_bitcast[NoneType](),
                abd.unsafe_bitcast[NoneType](),
                3,
            )
        )
        < 0,
        True,
    )
    assert_equal(
        Int(
            memcmp(
                abd.unsafe_bitcast[NoneType](),
                abc.unsafe_bitcast[NoneType](),
                3,
            )
        )
        > 0,
        True,
    )
    assert_equal(
        Int(
            memcmp(
                abc.unsafe_bitcast[NoneType](),
                abc.unsafe_bitcast[NoneType](),
                3,
            )
        ),
        0,
    )

    var found = memchr(abc.unsafe_bitcast[NoneType](), 99, 3)
    assert_equal(Int(found) - Int(abc), 2)
    assert_equal(Int(memchr(abc.unsafe_bitcast[NoneType](), 122, 3)), 0)

    abc.unsafe_free()
    abd.unsafe_free()


def test_compare() raises:
    var abc = string_to_char_ptr("abc")
    var abd = string_to_char_ptr("abd")
    var upper = string_to_char_ptr("ABC")

    assert_equal(Int(strcmp(abc, abc)), 0)
    assert_true(Int(strcmp(abc, abd)) < 0, "abc sorts before abd")
    assert_true(Int(strcmp(abd, abc)) > 0, "abd sorts after abc")

    # Case is what tells it from the case-folding neighbour, which has the same
    # signature and answers 0 for a pair that differs in nothing else.
    var caps = string_to_char_ptr("ABC")
    var small = string_to_char_ptr("abc")
    assert_true(
        Int(strcmp(caps, small)) < 0,
        "and upper case sorts before lower, which folding would not see",
    )
    caps.unsafe_free()
    small.unsafe_free()

    assert_equal(Int(strncmp(abc, abd, 2)), 0)
    assert_true(Int(strncmp(abc, abd, 3)) < 0, "the third byte decides")
    # And it compares bytes, not letters: `strncasecmp` answers 0 here, and a
    # `strncmp` that was calling it would answer 0 too.
    assert_true(
        Int(strncmp(abc, upper, 3)) > 0,
        "strncmp keeps the case, so a lowercase letter sorts after its capital",
    )

    # The two comparisons that ignore case are asserted equal above, which is
    # the answer a swap of their two arguments also gives. Two strings that
    # differ ask which way round they were handed over.
    assert_true(
        Int(strcasecmp(abc, abd)) < 0, "abc sorts before abd ignoring case"
    )
    assert_true(Int(strncasecmp(abc, abd, 3)) < 0, "and the third byte decides")

    assert_equal(Int(strcasecmp(abc, upper)), 0)
    assert_equal(Int(strncasecmp(abc, upper, 3)), 0)

    assert_equal(Int(strcoll(abc, abc)), 0)

    abc.unsafe_free()
    abd.unsafe_free()
    upper.unsafe_free()


def test_strxfrm() raises:
    var src = string_to_char_ptr("abc")
    var dst = unsafe_alloc[UInt8](32)
    var n = strxfrm(dst, src, 32)
    assert_true(Int(n) >= 3, "the transform needs at least the input length")
    assert_true(strlen(dst) > 0, "the transform wrote something")
    dst.unsafe_free()
    src.unsafe_free()


def test_search() raises:
    var s = string_to_char_ptr("abcabc")

    assert_equal(char_ptr_to_string(strchr(s, 98)), "bcabc")
    assert_equal(char_ptr_to_string(strrchr(s, 98)), "bc")
    assert_equal(
        char_ptr_to_string(strstr(s, string_to_char_ptr("cab"))), "cabc"
    )
    assert_equal(
        char_ptr_to_string(strpbrk(s, string_to_char_ptr("zcb"))), "bcabc"
    )

    assert_equal(Int(strspn(s, string_to_char_ptr("abc"))), 6)
    assert_equal(Int(strspn(s, string_to_char_ptr("ab"))), 2)
    assert_equal(Int(strcspn(s, string_to_char_ptr("c"))), 2)

    # A miss comes back as a null pointer.
    assert_equal(Int(strchr(s, 122)), 0)
    assert_equal(Int(strstr(s, string_to_char_ptr("xyz"))), 0)

    s.unsafe_free()


def test_strtok_r() raises:
    var s = string_to_char_ptr("a,bb,ccc")
    var comma = string_to_char_ptr(",")
    var save = unsafe_alloc[c_ptr[UInt8]](1)

    assert_equal(char_ptr_to_string(strtok_r(s, comma, save)), "a")
    assert_equal(
        char_ptr_to_string(strtok_r(null_ptr[UInt8](), comma, save)), "bb"
    )
    assert_equal(
        char_ptr_to_string(strtok_r(null_ptr[UInt8](), comma, save)), "ccc"
    )
    assert_equal(Int(strtok_r(null_ptr[UInt8](), comma, save)), 0)

    save.unsafe_free()
    comma.unsafe_free()
    s.unsafe_free()


def test_strtok() raises:
    var s = string_to_char_ptr("x,y")
    var comma = string_to_char_ptr(",")

    assert_equal(char_ptr_to_string(strtok(s, comma)), "x")
    assert_equal(char_ptr_to_string(strtok(null_ptr[UInt8](), comma)), "y")
    assert_equal(Int(strtok(null_ptr[UInt8](), comma)), 0)

    comma.unsafe_free()
    s.unsafe_free()


def test_messages() raises:
    assert_true(strlen(strerror(0)) > 0, "every errno has a message")
    assert_true(strlen(strerror(2)) > 0, "ENOENT has a message")
    # Darwin has no such symbol; where it is the library, nothing
    # is said and the asking is not made.
    comptime if not CompilationTarget.is_macos():
        var loc = newlocale(
            LC_ALL_MASK, string_to_char_ptr("C"), null_ptr[Locale]()
        )
        assert_true(not is_null(loc), "a locale for the saying is made")
        assert_equal(
            char_ptr_to_string(strerror_l(9, loc)),
            "Bad file descriptor",
            "the number is said in the language of the locale",
        )
        freelocale(loc)
    # The word is the GNU library's answer, and Darwin answers the name
    # with the XSI word, so the asking is made where that answer is the
    # one given.
    comptime if not CompilationTarget.is_macos():
        var room = unsafe_alloc[UInt8](128)
        assert_equal(
            char_ptr_to_string(strerror_r(9, room, 128)),
            "Bad file descriptor",
            "the message is said through the caller's own room",
        )
        room.unsafe_free()
    assert_true(strlen(strsignal(9)) > 0, "SIGKILL has a description")
    # And it is a description of a signal: the same number read as an error is
    # a different message, which is what tells this from `strerror`.
    assert_true(
        char_ptr_to_string(strsignal(9)) != char_ptr_to_string(strerror(9)),
        "and a signal's message is not the one that number has as an error",
    )


def test_strncat_and_stpcpy() raises:
    var src = string_to_char_ptr("cdef")
    var dst = unsafe_alloc[UInt8](16)
    dst.unsafe_offset(0)[] = 97  # a
    dst.unsafe_offset(1)[] = 98  # b
    dst.unsafe_offset(2)[] = 0

    _ = strncat(dst, src, 2)
    assert_equal(char_ptr_to_string(dst), "abcd", "only two bytes of `src`")

    # `stpcpy` hands back the end of what it wrote rather than the start.
    var xy = string_to_char_ptr("xy")
    var end = stpcpy(dst, xy)
    assert_equal(Int(end) - Int(dst), 2, "the pointer is to the null byte")
    assert_equal(char_ptr_to_string(dst), "xy")

    dst.unsafe_free()
    src.unsafe_free()
    xy.unsafe_free()


def test_memmem() raises:
    var haystack = string_to_char_ptr("hello, world")
    var needle = string_to_char_ptr("world")
    var absent = string_to_char_ptr("nowhere")

    var found = memmem(
        haystack.unsafe_bitcast[NoneType](),
        12,
        needle.unsafe_bitcast[NoneType](),
        5,
    )
    assert_equal(Int(found) - Int(haystack), 7, "world starts at byte 7")

    var nothing = memmem(
        haystack.unsafe_bitcast[NoneType](),
        12,
        absent.unsafe_bitcast[NoneType](),
        7,
    )
    assert_equal(Int(nothing), 0, "and `nowhere` is not in it")

    haystack.unsafe_free()
    needle.unsafe_free()
    absent.unsafe_free()


def test_strsep() raises:
    var line = string_to_char_ptr("a,b,c")
    var delim = string_to_char_ptr(",")
    # `strsep` moves the caller's pointer along, so it needs somewhere for
    # that pointer to live.
    var walker = unsafe_alloc[c_ptr[UInt8]](1)
    walker.unsafe_offset(0)[] = line

    assert_equal(char_ptr_to_string(strsep(walker, delim)), "a")
    assert_equal(char_ptr_to_string(strsep(walker, delim)), "b")
    assert_equal(char_ptr_to_string(strsep(walker, delim)), "c")
    assert_equal(Int(strsep(walker, delim)), 0, "and then it is finished")

    walker.unsafe_free()
    delim.unsafe_free()
    line.unsafe_free()


def test_ffs() raises:
    assert_equal(ffs(0), 0, "no bits set is 0")
    assert_equal(ffs(1), 1, "the first bit is at 1")
    assert_equal(ffs(8), 4, "and 8 is the fourth")
    assert_equal(ffsl(1 << 40), 41, "which `ffs` cannot see past 32 of")
    assert_equal(ffsll(1 << 62), 63)


def test_copying() raises:
    """The ten copying calls here had never been made. Each takes its
    destination first and its source second, and both are pointers, so
    handing them over the other way round is a call the compiler is happy
    with and that nothing here would have caught.
    """
    var src = string_to_char_ptr("abcdef")

    var dst = unsafe_alloc[UInt8](16)
    for i in range(16):
        dst.unsafe_store(i, 0)
    var filled = memcpy(
        dst.unsafe_bitcast[NoneType](), src.unsafe_bitcast[NoneType](), 7
    )
    assert_equal(
        char_ptr_to_string(dst), "abcdef", "memcpy fills the first one"
    )
    # And answers with it. `mempcpy` is the one that answers with the end of
    # what it filled, and the two take the same three arguments and fill the
    # same bytes -- so the pointer is the one thing that says which ran.
    assert_equal(
        Int(UInt(filled.unsafe_bitcast[UInt8]())),
        Int(UInt(dst)),
        "and answers with the destination it filled",
    )

    # Overlapping is what `memmove` is for and what `memcpy` does not
    # promise, so this is the one that says which of the two it is.
    var overlap = unsafe_alloc[UInt8](8)
    for i in range(6):
        overlap.unsafe_store(i, UInt8(ord("a") + i))
    overlap.unsafe_store(6, 0)
    _ = memmove(
        overlap.unsafe_offset(2).unsafe_bitcast[NoneType](),
        overlap.unsafe_bitcast[NoneType](),
        4,
    )
    assert_equal(
        char_ptr_to_string(overlap), "ababcd", "memmove survives overlap"
    )

    var moved = unsafe_alloc[UInt8](8)
    for i in range(8):
        moved.unsafe_store(i, 0)
    var end = mempcopy(
        moved.unsafe_bitcast[NoneType](), src.unsafe_bitcast[NoneType](), 4
    )
    assert_equal(char_ptr_to_string(moved), "abcd", "mempcopy copies too")
    assert_equal(
        Int(UInt(end.unsafe_bitcast[UInt8]())) - Int(UInt(moved)),
        4,
        "and hands back one past what it wrote",
    )

    var dup = strdup(src)
    assert_equal(char_ptr_to_string(dup), "abcdef", "strdup copies the string")
    assert_true(
        Int(UInt(dup)) != Int(UInt(src)), "and it is a copy, not the same one"
    )
    _ = free(dup)

    var part = strndup(src, 3)
    assert_equal(char_ptr_to_string(part), "abc", "strndup stops at three")
    _ = free(part)

    var cat = unsafe_alloc[UInt8](16)
    for i in range(16):
        cat.unsafe_store(i, 0)
    _ = strcpy(cat, string_to_char_ptr("hello, "))
    _ = strcat(cat, string_to_char_ptr("libc"))
    assert_equal(
        char_ptr_to_string(cat), "hello, libc", "strcat joins onto the end"
    )

    # What `strncpy` is known for: with a source longer than the count it
    # writes no NUL, so what it leaves is not a string.
    var cut = unsafe_alloc[UInt8](9)
    for i in range(8):
        cut.unsafe_store(i, UInt8(ord("X")))
    cut.unsafe_store(8, 0)
    _ = strncpy(cut, src, 3)
    assert_equal(
        char_ptr_to_string(cut),
        "abcXXXXX",
        "strncpy writes three and leaves no NUL behind",
    )

    var pad = unsafe_alloc[UInt8](8)
    for i in range(8):
        pad.unsafe_store(i, 0)
    var stop = stpncpy(pad, string_to_char_ptr("ab"), 6)
    assert_equal(
        Int(UInt(stop)) - Int(UInt(pad)),
        2,
        "stpncpy stops where the NULs begin",
    )

    var again = unsafe_alloc[UInt8](8)
    for i in range(8):
        again.unsafe_store(i, 0)
    _ = strncpy(again, src, 7)
    assert_equal(
        char_ptr_to_string(again),
        "abcdef",
        "strncpy pads with NULs up to the count, and stops at the NUL",
    )

    dst.unsafe_free()
    overlap.unsafe_free()
    moved.unsafe_free()
    cat.unsafe_free()
    cut.unsafe_free()
    pad.unsafe_free()
    again.unsafe_free()
    src.unsafe_free()


def test_the_bsd_spellings() raises:
    """`bcmp` says whether two blocks are the same, `bcopy` copies
    one into another and `bzero` fills one with zeroes. Each is the
    BSD spelling of a call the standard keeps under another name,
    and each is what `<strings.h>` declares rather than `<string.h>`.

    `bcopy` takes its source first and its destination second, the
    other way round from `memcpy`, and that is the thing worth
    proving here: the two blocks are made different, so a call that
    took them in the wrong order would fill the wrong one and the
    comparison after would say so.

    `bcmp` is asked about blocks that agree and then about blocks
    that differ in the last byte only, which is what keeps one that
    compared a single byte from passing.
    """
    var left = string_to_char_ptr("abcdef")
    var right = string_to_char_ptr("abcdef")
    var other = string_to_char_ptr("abcdez")

    assert_equal(bcmp(left, right, 6), 0, "the same six bytes compare equal")
    assert_true(
        bcmp(left, other, 6) != 0,
        "and blocks that differ in the last byte do not",
    )
    assert_equal(bcmp(left, other, 5), 0, "though their first five do")

    # A nothing in the middle, which is where a count and a string part ways:
    # the string comparison that could stand in for this one stops at the
    # nothing, and this one is told how many bytes to look at.
    var cut = unsafe_alloc[UInt8](3)
    cut.unsafe_store(0, 97)
    cut.unsafe_store(1, 0)
    cut.unsafe_store(2, 99)
    var cut_other = unsafe_alloc[UInt8](3)
    cut_other.unsafe_store(0, 97)
    cut_other.unsafe_store(1, 0)
    cut_other.unsafe_store(2, 100)
    assert_true(
        bcmp(cut, cut_other, 3) != 0,
        "bcmp counts bytes and looks past the nothing",
    )
    cut.unsafe_free()
    cut_other.unsafe_free()

    # Filled with zeroes, and left holding what it held.
    var room = string_to_char_ptr("abcdef")
    var zeroed = string_to_char_ptr("......")
    bcopy(room, zeroed, 6)
    assert_equal(char_ptr_to_string(zeroed), "abcdef", "bcopy fills its second")
    assert_equal(
        char_ptr_to_string(room), "abcdef", "and leaves its first alone"
    )

    bzero(zeroed, 6)
    var all_zero = True
    for i in range(6):
        if Int(zeroed.unsafe_offset(i)[]) != 0:
            all_zero = False
    assert_true(all_zero, "bzero leaves six zero bytes behind it")
    assert_equal(
        char_ptr_to_string(room), "abcdef", "and bcopy's source is whole"
    )

    other.unsafe_free()
    right.unsafe_free()
    left.unsafe_free()
    room.unsafe_free()
    zeroed.unsafe_free()


def test_finding_the_first_and_the_last() raises:
    """`index` finds the first of a byte in a string and `rindex` the
    last, which are `strchr` and `strrchr` under their BSD names.

    The string has the byte in it three times, which is what makes
    the two calls answerable: both find one, and where they land is
    the whole difference between them. A string with the byte once
    would have them land in the same place and prove nothing.

    Each is asked for a byte that is not in the string either, and a
    null pointer is what comes back of that.
    """
    var s = string_to_char_ptr("aXbXc")
    var once = string_to_char_ptr("abXcd")

    assert_equal(
        char_ptr_to_string(index(s, 88)), "XbXc", "index finds the first X"
    )
    assert_equal(
        char_ptr_to_string(rindex(s, 88)), "Xc", "and rindex the last one"
    )
    assert_equal(
        char_ptr_to_string(index(once, 88)),
        "Xcd",
        "both land in the same place where there is only the one",
    )
    assert_equal(
        char_ptr_to_string(rindex(once, 88)), "Xcd", "which is what they do"
    )

    assert_true(
        is_null(index(s, 90)), "and a byte that is not there is a null pointer"
    )
    assert_true(is_null(rindex(s, 90)), "for either of them")

    once.unsafe_free()
    s.unsafe_free()


def test_copying_up_to_a_byte() raises:
    """`memccpy` copies until it has copied a given byte, or until it
    has copied as many as it was allowed to, whichever comes first,
    and hands back a pointer to the byte after the one that stopped
    it — or a null pointer where that byte never came up.

    Both of those are asked for. The first is asked with a room of
    more than enough, so what stops the copy is the byte and not the
    count; the second with a count that runs out before the byte does,
    so what stops it is the count.

    The destination is the first argument here, as it is to `memcpy`,
    and not the second, as it is to `bcopy`: the source is left whole
    and the destination is the one that ends up holding the bytes,
    which is what a call that had them the other way round could not
    manage.
    """
    var src = string_to_char_ptr("hello, world")
    var room = string_to_char_ptr("............")

    # Stops on the comma, and hands back the byte after it.
    var stopped = memccpy(room, src, 44, 12)
    assert_true(not is_null(stopped), "the comma stops it, so this is not null")
    # It points into the destination, one past the byte that stopped
    # it, and not into the source — which is where the rest of the
    # string sits, and is what a call handing back the wrong pointer
    # would have shown.
    assert_equal(
        char_ptr_to_string(stopped), "......", "and it points into the copy"
    )
    # Nothing is written past the comma: the rest of the room is as
    # it was, and no terminator is put in, this being a copy of bytes.
    assert_equal(
        char_ptr_to_string(room), "hello,......", "which is what was copied"
    )
    assert_equal(
        char_ptr_to_string(src), "hello, world", "and the source is left alone"
    )

    # Runs out of count before the byte comes up.
    var short = string_to_char_ptr("...")
    assert_true(
        is_null(memccpy(short, src, 44, 3)),
        "three bytes hold no comma, so this one is null",
    )
    assert_equal(
        char_ptr_to_string(short), "hel", "and three bytes were copied"
    )

    short.unsafe_free()
    room.unsafe_free()
    src.unsafe_free()


def test_the_l_variants_ask_a_locale_object() raises:
    """The `_l` calls ask a locale that is handed to them instead of the one
    the thread is in, and it arrives as the last argument — a binding that
    dropped it would read whatever followed as the locale and answer about
    nothing.

    The C locale is the one asked, both because its answers are the ones
    POSIX fixes and because there the `_l` calls and the plain ones have to
    agree: `strcasecmp_l` folds case the way `strcasecmp` does, `strcoll_l`
    orders the way `strcoll` does, and `strxfrm_l` in a C locale leaves a
    string exactly as it found it, which is the one case where the
    transformed string can be read back as the string it came from.
    """
    var c_locale = string_to_char_ptr("C")
    var loc = newlocale(LC_ALL_MASK, c_locale, null_ptr[Locale]())
    assert_true(Int(loc) != 0, "a C locale object was made to ask")
    c_locale.unsafe_free()

    var apple = string_to_char_ptr("apple")
    var banana = string_to_char_ptr("banana")
    assert_true(strcoll_l(apple, banana, loc) < 0, "apple sorts before banana")
    assert_true(strcoll_l(banana, apple, loc) > 0, "and after it the other way")
    assert_equal(
        strcoll_l(apple, apple, loc), 0, "and a string is not before itself"
    )
    assert_equal(
        strcoll_l(apple, banana, loc) < 0,
        strcoll(apple, banana) < 0,
        "which is the order strcoll gives in the same locale",
    )

    var hello = string_to_char_ptr("Hello")
    var shout = string_to_char_ptr("hELLO")
    # Which is the one thing the folding call does that the ordering one does
    # not: collation reads H and h as two characters, and the two calls have
    # the same signature and the same locale argument.
    assert_true(
        strcoll_l(hello, shout, loc) < 0,
        "and collation sees the case that folding takes away",
    )
    assert_equal(strcasecmp_l(hello, shout, loc), 0, "case is folded away")
    # Folding is what makes those two equal, and equality is the answer either
    # way round. These two differ, so the order they are asked in shows.
    assert_true(
        strcasecmp_l(apple, banana, loc) < 0,
        "apple sorts before banana, case or not",
    )
    assert_true(
        strcasecmp_l(banana, apple, loc) > 0, "and after it the other way"
    )

    var abc_x = string_to_char_ptr("abcX")
    var abc_y = string_to_char_ptr("ABCY")
    assert_equal(strncasecmp_l(abc_x, abc_y, 3, loc), 0, "three bytes agree")
    # "not zero" is the answer either way round; which way it leans is not.
    assert_true(
        strncasecmp_l(abc_x, abc_y, 4, loc) < 0, "the fourth sorts x before y"
    )
    assert_true(
        strncasecmp_l(abc_y, abc_x, 4, loc) > 0, "and the other way after it"
    )

    var roomy = unsafe_alloc[UInt8](16)
    var src = string_to_char_ptr("abc")
    assert_equal(
        Int(strxfrm_l(roomy, src, 16, loc)),
        3,
        "the C locale leaves abc three bytes long",
    )
    assert_equal(
        char_ptr_to_string(roomy), "abc", "and writes it out unchanged"
    )

    var tight = unsafe_alloc[UInt8](3)
    var six = string_to_char_ptr("abcdef")
    assert_equal(
        Int(strxfrm_l(tight, six, 3, loc)),
        6,
        "and a buffer too small is still told the six bytes a full one needs",
    )

    freelocale(loc)


def test_finding_a_substring_without_minding_the_case() raises:
    """`strcasestr` is `strstr` with both sides folded together.

    The pointer that comes back is into the haystack and not into a
    copy, so what it points at is the text as it was written -- which is
    the thing a caller has to know and the thing that separates this
    from a function answering its own folded copy. Both spellings of the
    needle have to find the same place for the same reason.
    """
    var haystack = string_to_char_ptr("Hello World")
    var lower = string_to_char_ptr("world")
    var upper = string_to_char_ptr("WORLD")
    var mixed = string_to_char_ptr("wOrLd")
    var absent = string_to_char_ptr("planet")
    var empty = string_to_char_ptr("")

    var found_lower = strcasestr(haystack, lower)
    assert_true(
        not is_null(found_lower), "a word in another case is still found"
    )
    assert_equal(
        char_ptr_to_string(found_lower),
        String("World"),
        "and what comes back is the haystack as it was written",
    )

    var found_upper = strcasestr(haystack, upper)
    assert_true(not is_null(found_upper), "either way round")
    assert_equal(
        char_ptr_to_string(found_upper),
        String("World"),
        "and the same place in the haystack",
    )
    assert_equal(
        char_ptr_to_string(strcasestr(haystack, mixed)),
        String("World"),
        "and a third way of spelling it too",
    )

    assert_true(
        is_null(strcasestr(haystack, absent)),
        "a word that is not there answers null",
    )
    assert_equal(
        char_ptr_to_string(strcasestr(haystack, empty)),
        String("Hello World"),
        "and an empty needle is found at the start",
    )

    haystack.unsafe_free()
    lower.unsafe_free()
    upper.unsafe_free()
    mixed.unsafe_free()
    absent.unsafe_free()
    empty.unsafe_free()


def test_the_numbers_inside_said_as_numbers() raises:
    """`strverscmp` -- what `strcmp` does of letters,
    said of the numbers inside: a run of digits is
    said as the number it is, not as the letters it is
    made of, so that the version after comes where the
    number after says. The way versions sort is the
    way this says: the ten after the nine, whichever
    side of the saying each stands on. What a
    difference is made of is not said -- only which
    side of zero it falls on -- and the saying of two
    words alike but for a zero before a digit proves
    it, coming back with more than the comparing of
    the same two words the other way. The word is
    GNU's own, and Darwin has no call that says it.
    """
    comptime if not CompilationTarget.is_macos():
        var said = strverscmp(
            string_to_char_ptr("1.10").unsafe_bitcast[UInt8](),
            string_to_char_ptr("1.9").unsafe_bitcast[UInt8](),
        )
        assert_true(said > 0, "the ten sorts after the nine")
        assert_true(
            Int(
                strverscmp(
                    string_to_char_ptr("1.9").unsafe_bitcast[UInt8](),
                    string_to_char_ptr("1.10").unsafe_bitcast[UInt8](),
                )
            )
            < 0,
            "and the nine before the ten, either way around",
        )
        assert_equal(
            Int(
                strverscmp(
                    string_to_char_ptr("1.2.3").unsafe_bitcast[UInt8](),
                    string_to_char_ptr("1.2.3").unsafe_bitcast[UInt8](),
                )
            ),
            0,
            "a word with itself is no difference",
        )
        assert_true(
            Int(
                strverscmp(
                    string_to_char_ptr("2").unsafe_bitcast[UInt8](),
                    string_to_char_ptr("10").unsafe_bitcast[UInt8](),
                )
            )
            < 0,
            "two sorts before ten, where letters would say after",
        )
        assert_true(
            Int(
                strverscmp(
                    string_to_char_ptr("jan10").unsafe_bitcast[UInt8](),
                    string_to_char_ptr("jan1").unsafe_bitcast[UInt8](),
                )
            )
            > 0,
            "and the digits after letters are said as numbers too",
        )
        # what a difference is made of is not said: a zero before
        # a digit makes the saying come back with more than the
        # comparing of the same two words the other way
        var with_zero = Int(
            strverscmp(
                string_to_char_ptr("1.007").unsafe_bitcast[UInt8](),
                string_to_char_ptr("1.7").unsafe_bitcast[UInt8](),
            )
        )
        var without = Int(
            strverscmp(
                string_to_char_ptr("1.7").unsafe_bitcast[UInt8](),
                string_to_char_ptr("1.007").unsafe_bitcast[UInt8](),
            )
        )
        assert_true(
            with_zero < 0, "the digit with a zero before it sorts after"
        )
        assert_true(without > 0, "and the same the other way around")
        # how much either says is nothing the page undertakes -- only
        # which side of zero -- so nothing is said of it here


def test_the_last_of_what_was_asked_for() raises:
    """`memrchr` -- the word that
    looks for a byte the way
    `memchr` looks, and looks from
    the far end: what it hands
    back is the last of what was
    asked for, not the first, and
    what is not there is answered
    with nothing. The word is
    GNU's own, and Darwin's
    library has no call that looks
    this way.
    """
    # The word is GNU's own; Darwin's library has no call that
    # looks this way, so there is nothing the asking can be said
    # to prove.
    comptime if not CompilationTarget.is_macos():
        var asking = string_to_char_ptr("asking asking asking")
        # the last of what was asked for, not the first
        var found = memrchr(asking, Int32(ord("k")), 20)
        assert_true(not is_null(found), "the last one is found")
        assert_equal(
            Int(found) - Int(asking),
            16,
            "and it is the last one, not the first",
        )
        # the first is what memchr answers, which is what the two
        # words are against each other
        var first = memchr(
            asking.unsafe_bitcast[NoneType](), Int32(ord("k")), 20
        )
        assert_equal(
            Int(first) - Int(asking), 2, "and memchr answers the first one"
        )
        # a byte that is not there, however far it looks
        assert_equal(
            Int(memrchr(asking, Int32(ord("z")), 20)),
            0,
            "what is not there is answered with nothing",
        )
        # only as far as it is told to look: the first three bytes
        # hold one k, and the last of that much is the first one
        var limited = memrchr(asking, Int32(ord("k")), 3)
        assert_equal(
            Int(limited) - Int(asking),
            2,
            "and only as far as it is told to look",
        )


def main() raises:
    test_strlen()
    test_copying()
    test_strcpy()
    test_the_last_of_what_was_asked_for()
    test_memcmp_and_memchr()
    test_compare()
    test_strxfrm()
    test_search()
    test_strtok_r()
    test_strtok()
    test_messages()
    test_strncat_and_stpcpy()
    test_memmem()
    test_the_bsd_spellings()
    test_finding_the_first_and_the_last()
    test_the_l_variants_ask_a_locale_object()
    test_finding_a_substring_without_minding_the_case()
    test_copying_up_to_a_byte()
    test_strsep()
    test_ffs()
    test_the_numbers_inside_said_as_numbers()
    print("test_string: ok")
