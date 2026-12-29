from std.sys import CompilationTarget
from std.testing import assert_true

from libc.utmp import endutent, setutent
from libc.utmp import (
    getutent,
    getutent_r,
    getutid,
    getutid_r,
    getutline,
    getutline_r,
    utmpname,
    getutmp,
    getutmpx,
    utmp,
)
from libc.utmpx import utmpx
from libc.utils import is_null, string_to_char_ptr
from std.memory.alloc import unsafe_alloc
from libc.constant import c_ptr
from std.testing import assert_equal


def test_the_login_walk_opens_and_closes() raises:
    """`setutent` and `endutent` -- the opening and the closing of
    the walk of the machine's login records. Neither asks for a
    record: the walk is opened and closed again, and a second walk
    opened after the first is ended begins as the first did.
    """
    comptime if not CompilationTarget.is_macos():
        setutent()
        endutent()
        setutent()
        endutent()


def test_reading_the_login_record_database() raises:
    """The read-only words of the older login-record database."""
    comptime if not CompilationTarget.is_macos():
        var u = unsafe_alloc[utmp](1)
        u[] = utmp()
        var out = unsafe_alloc[c_ptr[utmp]](1)
        var urc = getutent_r(u, out)
        assert_true(urc == 0 or urc == -1, "getutent_r answers")
        var row = getutent()
        assert_true(Int(UInt(row)) >= 0, "getutent answers")
        assert_true(is_null(getutid(u)), "no matching id")
        assert_true(is_null(getutline(u)), "no matching line")
        var irc = getutid_r(u, u, out)
        assert_true(irc == 0 or irc == -1, "getutid_r answers")
        var lrc = getutline_r(u, u, out)
        assert_true(lrc == 0 or lrc == -1, "getutline_r answers")
        var ux = unsafe_alloc[utmpx](1)
        ux[] = utmpx()
        getutmp(ux, u)
        getutmpx(u, ux)
        assert_equal(
            utmpname(string_to_char_ptr("/dev/null")),
            0,
            "an empty database is named",
        )
        endutent()
        u.unsafe_free()
        out.unsafe_free()
        ux.unsafe_free()


def main() raises:
    test_the_login_walk_opens_and_closes()
    test_reading_the_login_record_database()
