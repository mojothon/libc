# -----------------------------------
# author: llango
# email: rontomai@gmail.com
# github: github.com/llango
# ----------------------------------
from std.ffi import external_call
from std.memory import Pointer
from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget

from libc.constant import Int32, c_int, c_long, c_ptr, c_size_t
from libc.locale import locale_t
from libc.sys.stat import timeval
from libc.utils import char_ptr_to_string, ptr_from_address


# What `clock` counts in. POSIX says a million, on both platforms.
comptime CLOCKS_PER_SEC: c_long = 1000000

comptime CLOCK_REALTIME: c_int = 0
comptime CLOCK_MONOTONIC: c_int = 6 if CompilationTarget.is_macos() else 1
comptime TIME_UTC: c_int = 1

# Which clock a timer counts against: wall clock, time this process has
# spent on a processor, or that plus time the system spent on its behalf.
# The three are 0, 1 and 2 on both platforms.
comptime ITIMER_REAL: c_int = 0
comptime ITIMER_VIRTUAL: c_int = 1
comptime ITIMER_PROF: c_int = 2


struct tm(TrivialRegisterPassable):
    """A C `struct tm`: a broken-down calendar time.

    The first nine members are the C90 ones; `tm_gmtoff` and `tm_zone` are
    the BSD/glibc extensions, and both platforms this package targets have
    them at the same offsets, so one layout covers Linux and Darwin.
    """

    var tm_sec: c_int
    var tm_min: c_int
    var tm_hour: c_int
    var tm_mday: c_int
    var tm_mon: c_int
    var tm_year: c_int
    var tm_wday: c_int
    var tm_yday: c_int
    var tm_isdst: c_int
    var tm_gmtoff: c_long
    # The address of the timezone abbreviation, kept as an integer because a
    # `Pointer` field cannot be null and libc leaves this one null whenever
    # the broken-down time carries no zone.
    var tm_zone: Int

    def __init__(out self):
        """Zeroes every member; `tm_zone` starts out null."""
        self.tm_sec = 0
        self.tm_min = 0
        self.tm_hour = 0
        self.tm_mday = 0
        self.tm_mon = 0
        self.tm_year = 0
        self.tm_wday = 0
        self.tm_yday = 0
        self.tm_isdst = 0
        self.tm_gmtoff = 0
        self.tm_zone = 0

    def __init__(
        out self,
        sec: c_int,
        minute: c_int,
        hour: c_int,
        mday: c_int,
        mon: c_int,
        year: c_int,
    ):
        """Builds a broken-down time; `tm_wday`, `tm_yday` and `tm_isdst`
        are left at 0, which `mktime` and `timegm` recompute anyway.

        Args:
            sec: Seconds after the minute, 0 to 60.
            minute: Minutes after the hour.
            hour: Hours since midnight.
            mday: Day of the month.
            mon: Months since January.
            year: Years since 1900.
        """
        self.tm_sec = sec
        self.tm_min = minute
        self.tm_hour = hour
        self.tm_mday = mday
        self.tm_mon = mon
        self.tm_year = year
        self.tm_wday = 0
        self.tm_yday = 0
        self.tm_isdst = 0
        self.tm_gmtoff = 0
        self.tm_zone = 0

    def zone(self) -> String:
        """Returns the timezone abbreviation `tm_zone` points at.

        Returns:
            The abbreviation, such as `GMT` or `CET`, or an empty string when
            libc left `tm_zone` null.
        """
        if self.tm_zone == 0:
            return ""
        return char_ptr_to_string(ptr_from_address[UInt8](self.tm_zone))


struct timespec(TrivialRegisterPassable):
    """A C `struct timespec`: seconds plus nanoseconds."""

    var tv_sec: c_long
    var tv_nsec: c_long

    def __init__(out self):
        """Zeroes both members."""
        self.tv_sec = 0
        self.tv_nsec = 0

    def __init__(out self, sec: c_long, nsec: c_long):
        """Builds `sec` seconds plus `nsec` nanoseconds.

        Args:
            sec: Whole seconds.
            nsec: Nanoseconds, normally below 1_000_000_000.
        """
        self.tv_sec = sec
        self.tv_nsec = nsec


def clock() -> Int64:
    """Libc C89 `clock` function.

    Returns:
        The processor time consumed by the program so far, in `CLOCKS_PER_SEC`
        ticks. Divide by `CLOCKS_PER_SEC` to get seconds.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/clock.3.html).
        Fn signature: `clock_t clock(void)`.
    """
    return external_call["clock", Int64]()


def time(tloc: c_ptr[c_long]) -> c_long:
    """Libc C89 `time` function.

    Args:
        tloc: Where to store the time as well, or a null pointer.

    Returns:
        Seconds since the Epoch, or -1 on error.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man2/time.2.html).
        Fn signature: `time_t time(time_t *tloc)`.
    """
    return external_call["time", c_long, c_ptr[c_long]](tloc)


def time() -> c_long:
    """Libc C89 `time` function, without a destination.

    Returns:
        Seconds since the Epoch, or -1 on error.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man2/time.2.html).
        Fn signature: `time_t time(time_t *tloc)`.
    """
    var slot = unsafe_alloc[Int64](1)
    slot[] = 0
    return time(slot)


def difftime(time1: c_long, time0: c_long) -> Float64:
    """Libc C89 `difftime` function.

    Args:
        time1: The later time.
        time0: The earlier time.

    Returns:
        `time1 - time0`, in seconds.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/difftime.3.html).
        Fn signature: `double difftime(time_t time1, time_t time0)`.
    """
    return external_call["difftime", Float64, c_long, c_long](time1, time0)


def dysize(year: c_int) -> c_int:
    """Libc GNU `dysize` function.

        int dysize(int year)

    Reference:
        https://www.gnu.org/software/libc/manual/html_node/General-Time.html

    Description:
        How many days the saying of a year
        keeps: the four-year saying, with its own
        saying about the years the hundred says
        no to, and the year the four hundred
        takes back -- which is to say, three
        hundred and sixty-six where the year is
        said long and three hundred and
        sixty-five where it is not. The word is
        GNU's own, and Darwin has no call that
        says it.

    Args:
        year: The year, said whole.

    Returns:
        366 where the year is said long, 365
        where it is not.
    """
    return external_call["dysize", c_int, c_int](year)


def gmtime(timep: c_ptr[c_long]) -> c_ptr[tm]:
    """Libc C89 `gmtime` function.

    Args:
        timep: Seconds since the Epoch.

    Returns:
        A pointer to a static broken-down time in UTC, overwritten by the
        next call, or a null pointer on error.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/gmtime.3.html).
        Fn signature: `struct tm *gmtime(const time_t *timep)`.
    """
    return external_call["gmtime", c_ptr[tm], c_ptr[c_long]](timep)


def gmtime_r(timep: c_ptr[c_long], result: c_ptr[tm]) -> c_ptr[tm]:
    """Libc POSIX `gmtime_r` function.

    Args:
        timep: Seconds since the Epoch.
        result: Where to store the broken-down time.

    Returns:
        `result`, or a null pointer on error.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/gmtime.3.html).
        Fn signature: `struct tm *gmtime_r(const time_t *timep, struct tm *result)`.
    """
    return external_call["gmtime_r", c_ptr[tm], c_ptr[c_long], c_ptr[tm]](
        timep, result
    )


def localtime(timep: c_ptr[c_long]) -> c_ptr[tm]:
    """Libc C89 `localtime` function.

    Args:
        timep: Seconds since the Epoch.

    Returns:
        A pointer to a static broken-down time in local time, overwritten by
        the next call, or a null pointer on error.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/localtime.3.html).
        Fn signature: `struct tm *localtime(const time_t *timep)`.
    """
    return external_call["localtime", c_ptr[tm], c_ptr[c_long]](timep)


def getdate(string: c_ptr[UInt8]) -> c_ptr[tm]:
    """Libc POSIX `getdate` function.

    Reference:
        https://man7.org/linux/man-pages/man3/getdate.3.html

    Description:
        The word that turns what a
        person wrote into a time: what
        a date looks like is said in a
        template of the caller's own,
        put where the environment
        says to look for it, and the
        first line of that template
        the string fits is the one
        that reads it. The time is had
        in static storage, and where
        the string fits no line at
        all, the word hands back
        nothing and says why in a
        number of its own, kept where
        C keeps it.

    Args:
        string: What the person
            wrote, to be read by the
            first template line it
            fits.

    Returns:
        A pointer to a static
        broken-down time, overwritten
        by the next call, or nothing
        on failure with `getdate_err`
        saying why.
    """
    return external_call["getdate", c_ptr[tm], c_ptr[UInt8]](string)


def localtime_r(timep: c_ptr[c_long], result: c_ptr[tm]) -> c_ptr[tm]:
    """Libc POSIX `localtime_r` function.

    Args:
        timep: Seconds since the Epoch.
        result: Where to store the broken-down time.

    Returns:
        `result`, or a null pointer on error.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/localtime.3.html).
        Fn signature: `struct tm *localtime_r(const time_t *timep, struct tm *result)`.
    """
    return external_call["localtime_r", c_ptr[tm], c_ptr[c_long], c_ptr[tm]](
        timep, result
    )


def mktime(broken: c_ptr[tm]) -> c_long:
    """Libc C89 `mktime` function.

    Args:
        broken: A broken-down time, read as local time. `tm_wday` and `tm_yday`
            are ignored on input and written on output.

    Returns:
        Seconds since the Epoch, or -1 on error.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/mktime.3.html).
        Fn signature: `time_t mktime(struct tm *tm)`.
    """
    return external_call["mktime", c_long, c_ptr[tm]](broken)


def timegm(broken: c_ptr[tm]) -> c_long:
    """Libc BSD `timegm` function.

    Args:
        broken: A broken-down time, read as UTC.

    Returns:
        Seconds since the Epoch, or -1 on error.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/timegm.3.html).
        Fn signature: `time_t timegm(struct tm *tm)`.

        Unlike `mktime`, this ignores `TZ` and the `tm_gmtoff` member, which
        is what makes its result deterministic.
    """
    return external_call["timegm", c_long, c_ptr[tm]](broken)


def timelocal(broken: c_ptr[tm]) -> c_long:
    """Libc BSD `timelocal` function.

    Args:
        broken: A broken-down time, read as local time.

    Returns:
        Seconds since the Epoch, or -1 on error.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/timelocal.3.html).
        Fn signature: `time_t timelocal(struct tm *tm)`.

        An alias for `mktime` that glibc and Darwin both keep for
        compatibility. Prefer `mktime`.
    """
    return external_call["timelocal", c_long, c_ptr[tm]](broken)


def asctime(broken: c_ptr[tm]) -> c_ptr[UInt8]:
    """Libc C89 `asctime` function.

    Args:
        broken: A broken-down time.

    Returns:
        A pointer to a static 26-byte string ending in a newline, overwritten
        by the next call.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/asctime.3.html).
        Fn signature: `char *asctime(const struct tm *tm)`.
    """
    return external_call["asctime", c_ptr[UInt8], c_ptr[tm]](broken)


def asctime_r(broken: c_ptr[tm], buf: c_ptr[UInt8]) -> c_ptr[UInt8]:
    """Libc POSIX `asctime_r` function.

    Args:
        broken: A broken-down time.
        buf: Where to write the string; 26 bytes is enough.

    Returns:
        `buf`, or a null pointer on error.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/asctime.3.html).
        Fn signature: `char *asctime_r(const struct tm *tm, char *buf)`.
    """
    return external_call["asctime_r", c_ptr[UInt8], c_ptr[tm], c_ptr[UInt8]](
        broken, buf
    )


def ctime(timep: c_ptr[c_long]) -> c_ptr[UInt8]:
    """Libc C89 `ctime` function.

    Args:
        timep: Seconds since the Epoch.

    Returns:
        A pointer to a static string in local time, ending in a newline.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/ctime.3.html).
        Fn signature: `char *ctime(const time_t *timep)`.
    """
    return external_call["ctime", c_ptr[UInt8], c_ptr[c_long]](timep)


def ctime_r(timep: c_ptr[c_long], buf: c_ptr[UInt8]) -> c_ptr[UInt8]:
    """Libc POSIX `ctime_r` function.

    Args:
        timep: Seconds since the Epoch.
        buf: Where to write the string; 26 bytes is enough.

    Returns:
        `buf`, or a null pointer on error.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/ctime.3.html).
        Fn signature: `char *ctime_r(const time_t *timep, char *buf)`.
    """
    return external_call["ctime_r", c_ptr[UInt8], c_ptr[c_long], c_ptr[UInt8]](
        timep, buf
    )


def strftime(
    buf: c_ptr[UInt8],
    maxsize: c_size_t,
    format: c_ptr[UInt8],
    broken: c_ptr[tm],
) -> c_size_t:
    """Libc C89 `strftime` function.

    Args:
        buf: Where to write the formatted string.
        maxsize: The size of `buf`, including room for the null byte.
        format: A `strftime` format string.
        broken: A broken-down time.

    Returns:
        The number of bytes written, excluding the null byte, or 0 if the
        result did not fit.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/strftime.3.html).
        Fn signature: `size_t strftime(char *buf, size_t maxsize, const char *format, const struct tm *tm)`.
    """
    return external_call[
        "strftime", c_size_t, c_ptr[UInt8], c_size_t, c_ptr[UInt8], c_ptr[tm]
    ](buf, maxsize, format, broken)


def strftime_l(
    buf: c_ptr[UInt8],
    maxsize: c_size_t,
    format: c_ptr[UInt8],
    broken: c_ptr[tm],
    locale: locale_t,
) -> c_size_t:
    """Libc POSIX `strftime_l` function.

    Args:
        buf: Where to write the formatted string.
        maxsize: The size of `buf`, including room for the null byte.
        format: A `strftime` format string.
        broken: A broken-down time.
        locale: The locale the letters are to be written in, as
            `newlocale` or `duplocale` hand one out.

    Returns:
        The number of bytes written, excluding the null byte, or 0 if the
        result did not fit.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/strftime.3.html).
        Fn signature: `size_t strftime_l(char *buf, size_t maxsize, const
            char *format, const struct tm *tm, locale_t locale)`.

        This is `strftime` with the locale in the call instead of taken
        from whatever the program is running under, and the two answer
        alike when the locale handed in is the one in force. What the
        locale decides is the letters: `%A` and `%B`, `%p` and `%x`, and
        the `%c` and `%X` that are made of them. The numbers — `%Y`,
        `%m`, `%d`, `%H` — are digits on both, and `%Y-%m-%d` is the same
        string in every locale there is.

        The locale object is not consumed and may be used again, and is
        handed to `freelocale` when it is not wanted any more.
    """
    return external_call[
        "strftime_l",
        c_size_t,
        c_ptr[UInt8],
        c_size_t,
        c_ptr[UInt8],
        c_ptr[tm],
        locale_t,
    ](buf, maxsize, format, broken, locale)


def strptime(
    buf: c_ptr[UInt8], format: c_ptr[UInt8], broken: c_ptr[tm]
) -> c_ptr[UInt8]:
    """Libc POSIX `strptime` function.

    Args:
        buf: The string to parse.
        format: A `strftime`-style format string.
        broken: Where to store the parsed time. Members the format does not
            mention are left alone, so zero `tm` first.

    Returns:
        A pointer to the first byte of `buf` that was not consumed, or a null
        pointer if the format did not match.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/strptime.3.html).
        Fn signature: `char *strptime(const char *buf, const char *format, struct tm *tm)`.
    """
    return external_call[
        "strptime", c_ptr[UInt8], c_ptr[UInt8], c_ptr[UInt8], c_ptr[tm]
    ](buf, format, broken)


def strptime_l(
    buf: c_ptr[UInt8],
    format: c_ptr[UInt8],
    broken: c_ptr[tm],
    locale: locale_t,
) -> c_ptr[UInt8]:
    """Libc POSIX `strptime_l` function.

    Args:
        buf: The string to parse.
        format: A `strftime`-style format string.
        broken: Where to store the parsed time. Members the format does not
            mention are left alone, so zero `tm` first.
        locale: The locale the letters and names are read in, as `newlocale`
            or `duplocale` hand one out.

    Returns:
        A pointer to the first byte of `buf` that was not consumed, or a null
        pointer if the format did not match.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/strptime.3.html).
        Fn signature: `char *strptime_l(const char *buf, const char *format,
            struct tm *tm, locale_t locale)`.

        This is `strptime` with the locale in the call instead of taken
        from whatever the program is running under. What the locale
        decides is the words the format asks for by name: `%A` and `%B`
        have to be spelled as the locale spells them, and `%p` likewise.
        The numbers — `%Y`, `%m`, `%d`, `%H` — are digits on all.
    """
    return external_call[
        "strptime_l",
        c_ptr[UInt8],
        c_ptr[UInt8],
        c_ptr[UInt8],
        c_ptr[tm],
        locale_t,
    ](buf, format, broken, locale)


def clock_gettime(clockid: c_int, tp: c_ptr[timespec]) -> c_int:
    """Libc POSIX `clock_gettime` function.

    Args:
        clockid: A clock id, such as `CLOCK_REALTIME` or `CLOCK_MONOTONIC`.
        tp: Where to store the time.

    Returns:
        0 on success, or -1 on error.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/clock_gettime.3.html).
        Fn signature: `int clock_gettime(clockid_t clockid, struct timespec *tp)`.
    """
    return external_call["clock_gettime", c_int, c_int, c_ptr[timespec]](
        clockid, tp
    )


def clock_getres(clockid: c_int, tp: c_ptr[timespec]) -> c_int:
    """Libc POSIX `clock_getres` function.

    Args:
        clockid: A clock id, such as `CLOCK_REALTIME` or `CLOCK_MONOTONIC`.
        tp: Where to store the clock's resolution.

    Returns:
        0 on success, or -1 on error.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/clock_getres.3.html).
        Fn signature: `int clock_getres(clockid_t clockid, struct timespec *res)`.
    """
    return external_call["clock_getres", c_int, c_int, c_ptr[timespec]](
        clockid, tp
    )


def clock_settime(clockid: c_int, tp: c_ptr[timespec]) -> c_int:
    """Libc POSIX `clock_settime` function.

    Args:
        clockid: A clock id, such as `CLOCK_REALTIME`.
        tp: The time to set.

    Returns:
        0 on success, or -1 on error. `EPERM` unless the caller is privileged.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/clock_settime.3.html).
        Fn signature: `int clock_settime(clockid_t clockid, const struct timespec *tp)`.
    """
    return external_call["clock_settime", c_int, c_int, c_ptr[timespec]](
        clockid, tp
    )


def nanosleep(rqtp: c_ptr[timespec], rmtp: c_ptr[timespec]) -> c_int:
    """Libc POSIX `nanosleep` function.

    Args:
        rqtp: How long to sleep.
        rmtp: Where to store the time left if a signal interrupts the sleep,
            or a null pointer.

    Returns:
        0 once the sleep completes, or -1 if a signal interrupted it.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man2/nanosleep.2.html).
        Fn signature: `int nanosleep(const struct timespec *rqtp, struct timespec *rmtp)`.
    """
    return external_call["nanosleep", c_int, c_ptr[timespec], c_ptr[timespec]](
        rqtp, rmtp
    )


def timespec_get(ts: c_ptr[timespec], base: c_int) -> c_int:
    """Libc C11 `timespec_get` function.

    Args:
        ts: Where to store the current time.
        base: The time base; `TIME_UTC` is the only one the standard defines.

    Returns:
        `base` on success, or 0 on error.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/timespec_get.3.html).
        Fn signature: `int timespec_get(struct timespec *ts, int base)`.
    """
    return external_call["timespec_get", c_int, c_ptr[timespec], c_int](
        ts, base
    )


def tzset() raises:
    """Libc POSIX `tzset` function.

    Reads `TZ` and sets the `timezone`, `daylight` and `tzname` globals that
    `localtime` and friends consult, so call it after changing `TZ`.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/tzset.3.html).
        Fn signature: `void tzset(void)`.
    """
    external_call["tzset", NoneType]()


def gettimeofday(tv: c_ptr[Int64], tz: c_ptr[Int64]) -> c_int:
    """Libc POSIX `gettimeofday` function.

    Args:
        tv: Two slots, holding `tv_sec` and then `tv_usec`.
        tz: Obsolete timezone slot; pass a null pointer.

    Returns:
        0 on success, or -1 on error.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man2/gettimeofday.2.html).
        Fn signature: `int gettimeofday(struct timeval *tv, struct timezone *tz)`.

        `struct timeval` is modelled as two slots rather than a struct because
        `tv_usec` is a 32-bit `suseconds_t` on Darwin and a 64-bit `long` on
        Linux; on Darwin only the low half of the second slot is meaningful.
    """
    return external_call["gettimeofday", c_int, c_ptr[Int64], c_ptr[Int64]](
        tv, tz
    )


def adjtime(delta: c_ptr[timeval], olddelta: c_ptr[timeval]) -> c_int:
    """Libc BSD `adjtime` function.

    Description:
        Speeds the system clock up or slows it down a little, so that
        it comes to agree with a time it is behind or ahead of.

    Args:
        delta: How much to move it by, or a null pointer to ask only
            how much is still to be moved.
        olddelta: Where to put how much was still to be moved from
            before this call, which is written to, or a null pointer
            where that is not wanted.

    Returns:
        0 where the clock was asked to move, and -1 where it could not
        be, with `errno` saying why — which is what comes back without
        the right to do this.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/adjtime.3.html).
        Fn signature: `int adjtime(const struct timeval *delta,
            struct timeval *olddelta)`.

        The clock is not put forward or back in one step, which is
        what `settimeofday` does and what makes time go backwards;
        it is run a little fast or a little slow until it has caught
        up. Because of that, what is still to be moved is not nothing
        the moment this hands anything back.

        Moving the clock is the superuser's to do, and a call without
        the right to comes back -1 with `errno` set to `EPERM`. Asking
        with a `delta` of nothing is how this is read without being
        moved.
    """
    return external_call["adjtime", c_int, c_ptr[timeval], c_ptr[timeval]](
        delta, olddelta
    )


struct itimerval(TrivialRegisterPassable):
    """A C `struct itimerval`: how soon a timer goes off, and then how
    often, each as a `struct timeval`.

    Four numbers in the order they are laid out — seconds and
    microseconds of what is to come, then seconds and microseconds of
    the repeat — which is two `struct timeval`s in a row. Both platforms
    put them in the same places, but `tv_usec` is 32-bit on Darwin, so
    the odd slots read correctly only if the struct was zeroed before it
    was filled in, which `__init__` does.

    A repeat of nothing is a timer that goes off once; a time of nothing
    is one that never goes off at all, and that is also how one is
    switched off.
    """

    var it_interval_sec: Int64
    var it_interval_usec: Int64
    var it_value_sec: Int64
    var it_value_usec: Int64

    def __init__(out self):
        """Zeroes every member, which is the timer that never goes off."""
        self.it_interval_sec = 0
        self.it_interval_usec = 0
        self.it_value_sec = 0
        self.it_value_usec = 0


def getitimer(which: c_int, current: c_ptr[itimerval]) -> c_int:
    """Libc POSIX `getitimer` function.

    Args:
        which: Which timer, as one of `ITIMER_REAL`, `ITIMER_VIRTUAL` or
            `ITIMER_PROF`.
        current: Where to put what is set: how long until it goes off and
            how often after that. It is written.

    Returns:
        0, or -1 with `errno` set where `which` is not a timer.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/getitimer.3.html).
        Fn signature: `int getitimer(int which, struct itimerval *current)`.

        What comes back is what is left and not what was asked for: the
        interval is echoed as it was given, and the time has already
        started counting down, so it is never quite the number that was
        set. Reading zeros in both is the timer being off.

        `ITIMER_REAL` counts wall clock and sends `SIGALRM` when it is
        due, which by default ends the process — so the interesting use
        of this call is to ask before a timer that was set is allowed to
        run out.
    """
    return external_call["getitimer", c_int, c_int, c_ptr[itimerval]](
        which, current
    )


def setitimer(
    which: c_int, new_value: c_ptr[itimerval], old_value: c_ptr[itimerval]
) -> c_int:
    """Libc POSIX `setitimer` function.

    Args:
        which: Which timer, as one of `ITIMER_REAL`, `ITIMER_VIRTUAL` or
            `ITIMER_PROF`.
        new_value: How long until it goes off and how often after that, or
            nothing to switch it off. It is read.
        old_value: Where to put what was set before this call for the same
            timer, which is written, or a null pointer where that is not
            wanted.

    Returns:
        0, or -1 with `errno` set where `which` is not a timer or a
        number cannot be that long.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/setitimer.3.html).
        Fn signature: `int setitimer(int which, const struct itimerval
            *new_value, struct itimerval *old_value)`.

        One timer per clock, and setting one replaces whatever was there:
        the previous setting comes back through `old_value` and is not
        added to. Asking for what was already set is therefore not a way
        to lengthen it, but a way to read it while replacing it.

        The numbers this leaves behind settle at a tick of the clock, so
        a timer set to a second and a half does not come back as exactly
        a second and a half — the interval does, because it is a number
        and not a countdown, and the time does not, because it has begun.

        `settimeofday` is declared in the same header and is not bound
        here: it moves the wall clock, and a test that moved it would
        have no way to put it back on a machine where it does not have
        the right to.
    """
    return external_call[
        "setitimer", c_int, c_int, c_ptr[itimerval], c_ptr[itimerval]
    ](which, new_value, old_value)


# The word that asks a sleep to wake at a moment rather than after
# a length: `clock_nanosleep` takes it, and a sleep asked twice with
# the same moment is a sleep interrupted that asks again, standing
# not for what was left of a length but for the moment itself.
comptime TIMER_ABSTIME: c_int = 1


def clock_nanosleep(
    clockid: c_int,
    flags: Int32,
    request: c_ptr[timespec],
    remain: c_ptr[timespec],
) -> Int32:
    """C library <time.h> function `clock_nanosleep`.

    Reference:
        https://man7.org/linux/man-pages/man2/clock_nanosleep.2.html

    Description:
        A sleep on a clock the caller names: the length, as that
        clock counts it, is waited out -- or, with `TIMER_ABSTIME`
        in the word, the moment is waited for, whatever length the
        getting there takes.

    Args:
        clockid: The clock the sleeping is measured on.
        flags: The word: `TIMER_ABSTIME` to sleep until a moment,
            nothing in it to sleep for a length.
        request: The length to sleep for, or the moment to sleep
            until, as the clock counts it.
        remain: Where what is left of the sleep is written when a
            signal interrupts it, and left alone when nothing
            does.

    Returns:
        0 on success, and the code for what went wrong on a
        failure -- not -1, and nothing in `errno`: the answer
        carries its own word for why.

    Notes:
        The wrapper has been in the C library since 2.2.5. What it
        adds over `nanosleep` is the clock: a sleep measured on a
        clock that never runs backwards is a sleep that one
        adjustment of the system's time does not shorten or
        lengthen, which is why the absolute form is asked on
        `CLOCK_MONOTONIC` when what is wanted is a moment and
        not merely a wait. A moment that is already past is
        answered 0 at once -- there is nothing left to wait for
        -- and the interrupting of a length is what the remain
        argument is for, the caller that asks again after a
        signal handing back what it was written with.
    """
    return external_call[
        "clock_nanosleep", Int32, c_int, Int32, c_ptr[timespec], c_ptr[timespec]
    ](clockid, flags, request, remain)


def clock_getcpuclockid(pid: Int32, clockid: c_ptr[c_int]) -> c_int:
    """C library <time.h> function `clock_getcpuclockid`.

    Reference:
        https://man7.org/linux/man-pages/man3/clock_getcpuclockid.3.html

    Description:
        The clock that counts the processor time one process has
        used: the number of the clock is written where it is
        pointed at, and a clock asked with it answers with the
        time the process has spent on a processor -- a clock
        that does not move while the process sleeps, which is
        what keeps it apart from the ones that measure waiting.

    Args:
        pid: The process whose clock is asked for, nothing in it
            meaning the process that asks.
        clockid: Where the number of the clock is written.

    Returns:
        0 on success, -1 with `errno` saying why on a failure.

    Notes:
        The wrapper has been in the C library since 2.2.5. What
        the clock counts is work and not waiting: a process
        that sleeps for a second is a second its clock does not
        move, and the reading is taken again and again without
        the second reading being smaller than the first. The
        number the clock is written with is not one of the
        names the clocks are known by -- it is made from the
        process it counts, and the asking of one process and
        the asking of another are two clocks with two numbers.
        What the kernel does not know is not refused with a
        word here: a process that does not exist is given a
        clock all the same, and the refusal comes when the
        clock is read, from the reading and not from the
        asking.
    """
    return external_call["clock_getcpuclockid", c_int, Int32, c_ptr[c_int]](
        pid, clockid
    )


struct timex:
    """A C `struct timex`: the clock adjustments `clock_adjtime` reads and writes.
    """

    var _slots: Array[UInt64, 26]

    def __init__(out self):
        self._slots = Array[UInt64, 26](fill=0)


def clock_adjtime(p0: Int32, p1: c_ptr[timex]) -> c_int:
    """Libc C function `clock_adjtime`.

    Prototype:
        int clock_adjtime(__clockid_t, struct timex *)

    Description:
        Adjusts the clock named by the first argument.

    Args:
        p0: The __clockid_t C takes.
        p1: The struct timex * C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["clock_adjtime", c_int, Int32, c_ptr[timex]](
            p0, p1
        )
    else:
        return Int32(-1)


def timespec_getres(p0: c_ptr[timespec], p1: c_int) -> c_int:
    """Libc C function `timespec_getres`.

    Prototype:
        int timespec_getres(struct timespec *, int)

    Description:
        Writes the resolution of the named clock into a timespec.

    Args:
        p0: The struct timespec * C takes.
        p1: The int C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["timespec_getres", c_int, c_ptr[timespec], c_int](
            p0, p1
        )
    else:
        return Int32(-1)


def getdate_r(p0: c_ptr[UInt8], p1: c_ptr[tm]) -> c_int:
    """Libc C function `getdate_r`.

    Prototype:
        int getdate_r(const char *, struct tm *)

    Description:
        Parses a date and time string into a broken-down time.

    Args:
        p0: The const char * C takes.
        p1: The struct tm * C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["getdate_r", c_int, c_ptr[UInt8], c_ptr[tm]](
            p0, p1
        )
    else:
        return Int32(-1)
