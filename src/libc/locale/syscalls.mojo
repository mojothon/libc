# -----------------------------------
# author: llango
# email: rontomai@gmail.com
# github: github.com/llango
# ----------------------------------
from std.ffi import external_call
from std.sys import CompilationTarget

from libc.constant import c_ptr
from libc.constant import c_size_t

# The categories are numbered differently on the two platforms: glibc counts
# from `LC_CTYPE` and Darwin from `LC_ALL`, and Darwin's then run in BSD's
# order -- collate, ctype, monetary, numeric, time, messages -- which is not
# the alphabetical order the masks below use. That confusion had four of these
# holding their mask's number instead of their category's: `LC_NUMERIC` was 5
# there, so `setlocale(LC_NUMERIC, ...)` set the time category and nothing
# said so. `check-constants` asks the header for each of these by name now,
# which is what found it.
comptime LC_CTYPE: Int32 = Int32(
    0
) if not CompilationTarget.is_macos() else Int32(2)
comptime LC_NUMERIC: Int32 = Int32(
    1
) if not CompilationTarget.is_macos() else Int32(4)
comptime LC_TIME: Int32 = Int32(
    2
) if not CompilationTarget.is_macos() else Int32(5)
comptime LC_COLLATE: Int32 = Int32(
    3
) if not CompilationTarget.is_macos() else Int32(1)
comptime LC_MONETARY: Int32 = Int32(
    4
) if not CompilationTarget.is_macos() else Int32(3)
comptime LC_MESSAGES: Int32 = Int32(
    5
) if not CompilationTarget.is_macos() else Int32(6)
comptime LC_ALL: Int32 = Int32(
    6
) if not CompilationTarget.is_macos() else Int32(0)

# The masks, which are what `newlocale` takes where the categories above are
# what `setlocale` takes, and a second numbering rather than a shift of the
# first: glibc's is `1 << LC_CTYPE`, and Darwin numbered its six masks
# alphabetically, so `LC_CTYPE_MASK` is `1 << 1` there while `LC_CTYPE` is 2.
# The two `LC_ALL_MASK`s look nothing alike either, 8127 against 63, because
# glibc has six more categories to cover. Reading one of these as a category
# is what makes `newlocale` build an object that changes nothing.
comptime LC_CTYPE_MASK: Int32 = Int32(
    1
) if not CompilationTarget.is_macos() else Int32(2)
comptime LC_NUMERIC_MASK: Int32 = Int32(
    2
) if not CompilationTarget.is_macos() else Int32(16)
comptime LC_TIME_MASK: Int32 = Int32(
    4
) if not CompilationTarget.is_macos() else Int32(32)
comptime LC_COLLATE_MASK: Int32 = Int32(
    8
) if not CompilationTarget.is_macos() else Int32(1)
comptime LC_MONETARY_MASK: Int32 = Int32(
    16
) if not CompilationTarget.is_macos() else Int32(8)
comptime LC_MESSAGES_MASK: Int32 = Int32(
    32
) if not CompilationTarget.is_macos() else Int32(4)
comptime LC_ALL_MASK: Int32 = Int32(
    8127
) if not CompilationTarget.is_macos() else Int32(63)


struct Locale:
    """An opaque C locale object, the thing a `locale_t` points at.

    Empty on purpose: C never lets you see inside one, only hand the pointer
    back to `uselocale`, `duplocale`, `freelocale` and friends. Nothing here
    allocates one — `newlocale` does, and it gives you the pointer.
    """

    pass


comptime locale_t = c_ptr[Locale]


struct lconv:
    """A C `struct lconv`: how the current locale writes numbers and money.

    The ten strings come first, then fourteen `char`s; libc owns the object
    this points at and this declaration is only ever used to read it.

    The first eight `char`s are the same on both, and the last six are not:
    glibc orders them `int_p_cs_precedes`, `int_p_sep_by_space`,
    `int_n_cs_precedes`, `int_n_sep_by_space`, `int_p_sign_posn`,
    `int_n_sign_posn`, while Darwin puts `int_n_cs_precedes` second and
    `int_p_sep_by_space` third. So those six are read by method rather than
    as fields, the struct being 96 bytes either way.

    The `char` members are `CHAR_MAX` when the locale has nothing to say — in
    the `C` locale every one of them is 127.
    """

    var decimal_point: c_ptr[UInt8]
    var thousands_sep: c_ptr[UInt8]
    var grouping: c_ptr[UInt8]
    var int_curr_symbol: c_ptr[UInt8]
    var currency_symbol: c_ptr[UInt8]
    var mon_decimal_point: c_ptr[UInt8]
    var mon_thousands_sep: c_ptr[UInt8]
    var mon_grouping: c_ptr[UInt8]
    var positive_sign: c_ptr[UInt8]
    var negative_sign: c_ptr[UInt8]
    var int_frac_digits: UInt8
    var frac_digits: UInt8
    var p_cs_precedes: UInt8
    var p_sep_by_space: UInt8
    var n_cs_precedes: UInt8
    var n_sep_by_space: UInt8
    var p_sign_posn: UInt8
    var n_sign_posn: UInt8
    # The last six `char`s, in the order each platform lays them out. They
    # do not agree: glibc goes p_cs, p_sep, n_cs, n_sep, p_sign, n_sign and
    # Darwin goes p_cs, n_cs, p_sep, n_sep, p_sign, n_sign. They sit at 88
    # to 93 either way, and the struct is 96 bytes either way, so neither
    # the size nor anything else says which is which — only the two reads
    # below can. Held as bytes and read by name.
    var _tail: Array[UInt8, 6]

    def int_p_cs_precedes(self) -> UInt8:
        """Whether the international currency symbol precedes its value."""
        return self._tail[0]

    def int_p_sep_by_space(self) -> UInt8:
        """Whether a space separates the currency symbol from the value."""
        comptime if CompilationTarget.is_macos():
            return self._tail[2]
        else:
            return self._tail[1]

    def int_n_cs_precedes(self) -> UInt8:
        """Whether the symbol precedes a negative value."""
        comptime if CompilationTarget.is_macos():
            return self._tail[1]
        else:
            return self._tail[2]

    def int_n_sep_by_space(self) -> UInt8:
        """Whether a space separates the symbol from a negative value."""
        return self._tail[3]

    def int_p_sign_posn(self) -> UInt8:
        """Where the sign sits in a positive amount."""
        return self._tail[4]

    def int_n_sign_posn(self) -> UInt8:
        """Where the sign sits in a negative amount."""
        return self._tail[5]


def setlocale(category: Int32, locale: c_ptr[UInt8]) -> c_ptr[UInt8]:
    """Libc `setlocale`, which sets or reports the process's locale.

    Args:
        category: One of the `LC_*` macros, the part of the locale to change.
        locale: The locale name, such as `"C"`, `"en_US.UTF-8"`, or `""` for
            whatever the environment asks for. A null pointer reports the
            current one without changing it.

    Returns:
        The name of the locale now in effect, or a null pointer on error.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/setlocale.3.html).
        Fn signature: `char *setlocale(int category, const char *locale)`.

        The string comes from libc's own storage and is overwritten by the next
        call, so copy it if you want to keep it.
    """
    return external_call["setlocale", c_ptr[UInt8], Int32, c_ptr[UInt8]](
        category, locale
    )


def localeconv() -> c_ptr[lconv]:
    """Libc `localeconv`, which reports how the locale formats numbers.

    Returns:
        A pointer to libc's own `struct lconv`, which the next `setlocale` or
        `localeconv` call may overwrite. Copy what you need.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/localeconv.3.html).
        Fn signature: `struct lconv *localeconv(void)`.

        It takes no arguments. C's declaration is `struct lconv
        *localeconv(void)`, and a caller that passes one is handing libc a
        value it will ignore, not asking about a locale.
    """
    return external_call["localeconv", c_ptr[lconv]]()


def newlocale(
    category_mask: Int32, locale: c_ptr[UInt8], base: locale_t
) -> locale_t:
    """Libc `newlocale`, which builds a locale object you can pass around.

    Args:
        category_mask: A bitwise OR of the `LC_*_MASK` constants, the parts
            to take from `locale`. Note the name: the categories `setlocale`
            takes are not these numbers, and neither is a shift of them. A
            category handed to this builds an object that changes nothing
            and answers a good pointer while doing it, which is how it
            fails.
        locale: The locale name to read those parts from.
        base: An existing object to start from, or `null_ptr[Locale]()` to
            build on the current global locale.

    Returns:
        The new object, or a null pointer on error.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/newlocale.3.html).
        Fn signature:
            `locale_t newlocale(int category_mask, const char *locale,
            locale_t base)`.
    """
    return external_call["newlocale", locale_t, Int32, c_ptr[UInt8], locale_t](
        category_mask, locale, base
    )


def duplocale(locobj: locale_t) -> locale_t:
    """Libc `duplocale`, which copies a locale object.

    Args:
        locobj: The object to copy.

    Returns:
        The copy, or a null pointer on error.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/duplocale.3.html).
        Fn signature: `locale_t duplocale(locale_t locobj)`.

        `freelocale` is what gives the copy back.
    """
    return external_call["duplocale", locale_t, locale_t](locobj)


def freelocale(locobj: locale_t) raises:
    """Libc `freelocale`, which gives back an object `newlocale` made.

    Args:
        locobj: The object to free.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/freelocale.3.html).
        Fn signature: `void freelocale(locale_t locobj)`.

        Undefined if the object is still in use by a thread, or if it came from
        anywhere but `newlocale` or `duplocale`.
    """
    external_call["freelocale", NoneType, locale_t](locobj)


def uselocale(locobj: locale_t) -> locale_t:
    """Libc `uselocale`, which sets the calling thread's locale.

    Args:
        locobj: The object to use, `null_ptr[Locale]()` to use none, or
            `LC_GLOBAL_LOCALE` for the process-wide one.

    Returns:
        The locale the thread was using before, or a null pointer on error.
        Hand it back to restore it.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/uselocale.3.html).
        Fn signature: `locale_t uselocale(locale_t locobj)`.

        `LC_GLOBAL_LOCALE` is `(locale_t) -1` in C, which a Mojo pointer cannot
        hold; use `null_ptr[Locale]()` and `setlocale` instead.
    """
    return external_call["uselocale", locale_t, locale_t](locobj)


def strfmon(p0: c_ptr[UInt8], p1: c_size_t, p2: c_ptr[UInt8]) -> Int64:
    """Libc C function `strfmon`.

    Prototype:
        ssize_t strfmon(char *, size_t, const char *)

    Description:
        Formats a monetary amount into a string.

    Args:
        p0: The char * C takes.
        p1: The size_t C takes.
        p2: The const char * C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int64(0) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "strfmon", Int64, c_ptr[UInt8], c_size_t, c_ptr[UInt8]
        ](p0, p1, p2)
    else:
        return Int64(0)


def strfmon_l(
    p0: c_ptr[UInt8], p1: c_size_t, p2: locale_t, p3: c_ptr[UInt8]
) -> Int64:
    """Libc C function `strfmon_l`.

    Prototype:
        ssize_t strfmon_l(char *, size_t, locale_t, const char *)

    Description:
        Formats a monetary amount into a string under the given locale.

    Args:
        p0: The char * C takes.
        p1: The size_t C takes.
        p2: The locale_t C takes.
        p3: The const char * C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int64(0) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "strfmon_l",
            Int64,
            c_ptr[UInt8],
            c_size_t,
            locale_t,
            c_ptr[UInt8],
        ](p0, p1, p2, p3)
    else:
        return Int64(0)
