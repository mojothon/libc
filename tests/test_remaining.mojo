"""The remaining C words that can be asked something safely."""
from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal, assert_true

from libc.constant import (
    c_int,
    c_ptr,
    c_size_t,
    c_void,
    c_wchar,
    c_wint,
)
from libc.unistd import (
    _exit,
    close,
    fork,
    getpid,
    gettid,
    getpw,
    getuid,
    lchmod,
    profil,
    revoke,
    unlink,
)
from libc.sys.wait import WEXITSTATUS, WIFEXITED, wait
from libc.time import timespec, timespec_getres
from libc.sys.stat import futimesat, timeval
from libc.sys.sem import sembuf, semtimedop
from libc.signal import sigstack, sigstack_t, ssignal, tgkill

from libc.spawn import (
    posix_spawn_file_actions_addchdir_np,
    posix_spawn_file_actions_addclosefrom_np,
    posix_spawn_file_actions_addfchdir_np,
    posix_spawn_file_actions_addtcsetpgrp_np,
    posix_spawn_file_actions_destroy,
    posix_spawn_file_actions_init,
    posix_spawn_file_actions_t,
)
from libc.fstab import endfsent, getfsent, getfsfile, getfsspec
from libc.netdb import gethostbyaddr_r, gethostbyname2, hostent
from libc.stdlib import mkstemp, pvalloc, strfromd, strfromf
from libc.libgen import gnu_basename
from libc.dirent import DIR, closedir, dirent, opendir, readdir64_r
from libc.constant import AT_FDCWD, c_uint, c_ushort
from libc.utils import (
    char_ptr_to_string,
    is_null,
    null_ptr,
    string_to_char_ptr,
)
from libc.math import (
    drem,
    dremf,
    fadd,
    fdiv,
    ffma,
    fmul,
    fromfp,
    fromfpf,
    fromfpx,
    fromfpxf,
    fsqrt,
    fsub,
    isinf,
    isinff,
    isnan,
    isnanf,
    llogb,
    llogbf,
    scalb,
    scalbf,
    significand,
    significandf,
    ufromfp,
    ufromfpf,
    ufromfpx,
    ufromfpxf,
)
from libc.ctype import fast_tolower, fast_toupper, isctype
from libc.wctype import iswctype_l, towctrans_l, wctrans_l, wctype_l
from libc.wchar import (
    fgetwc_unlocked,
    fgetws_unlocked,
    fputwc_unlocked,
    fputws_unlocked,
    fwprintf,
    fwscanf,
    getwc_unlocked,
    open_wmemstream,
    putwc_unlocked,
    swscanf,
    wcschrnul,
    wcstoq,
    wcstouq,
    wcswcs,
    wmempcpy,
)
from libc.file import FILE, fclose, rewind
from libc.stdio import tmpfile
from libc.locale import LC_ALL_MASK, Locale, freelocale, newlocale


def wide(s: String) raises -> c_ptr[c_wchar]:
    """Copies an ASCII string into a null terminated wide buffer."""
    var buf = unsafe_alloc[c_wchar](s.byte_length() + 1)
    var i = 0
    for byte in s.bytes():
        buf.unsafe_store(i, Int32(byte))
        i += 1
    buf.unsafe_store(s.byte_length(), 0)
    return buf


def test_the_legacy_math_words_and_the_c23_rounding_words() raises:
    comptime if not CompilationTarget.is_macos():
        assert_equal(drem(7.5, 2.0), -0.5)
        assert_equal(dremf(Float32(7.5), Float32(2.0)), Float32(-0.5))
        assert_equal(scalb(3.0, 2.0), 12.0)
        assert_equal(scalbf(Float32(3.0), Float32(2.0)), Float32(12.0))
        assert_equal(significand(12.0), 1.5)
        assert_equal(significandf(Float32(12.0)), Float32(1.5))
        assert_equal(llogb(8.0), Int64(3))
        assert_equal(llogbf(Float32(8.0)), Int64(3))
        assert_equal(isnan(Float64(0.0) / Float64(0.0)), 1)
        assert_equal(isnan(1.0), 0)
        assert_equal(isnanf(Float32(0.0) / Float32(0.0)), 1)
        assert_equal(isinf(Float64(1.0) / Float64(0.0)), 1)
        assert_equal(isinf(1.0), 0)
        assert_equal(isinff(Float32(1.0) / Float32(0.0)), 1)
        assert_equal(fadd(1.0, 2.0), 3.0)
        assert_equal(fsub(5.0, 2.0), 3.0)
        assert_equal(fmul(3.0, 4.0), 12.0)
        assert_equal(fdiv(9.0, 3.0), 3.0)
        assert_equal(fsqrt(9.0), 3.0)
        assert_equal(ffma(2.0, 3.0, 4.0), 10.0)
        assert_equal(fromfp(3.75, 0, UInt32(32)), Int64(4))
        assert_equal(fromfpf(Float32(3.75), 0, UInt32(32)), Int64(4))
        assert_equal(fromfpx(3.75, 0, UInt32(32)), Int64(4))
        assert_equal(fromfpxf(Float32(3.75), 0, UInt32(32)), Int64(4))
        assert_equal(ufromfp(3.75, 0, UInt32(32)), UInt64(4))
        assert_equal(ufromfpf(Float32(3.75), 0, UInt32(32)), UInt64(4))
        assert_equal(ufromfpx(3.75, 0, UInt32(32)), UInt64(4))
        assert_equal(ufromfpxf(Float32(3.75), 0, UInt32(32)), UInt64(4))


def test_the_fast_case_conversions_and_the_class_bits() raises:
    comptime if not CompilationTarget.is_macos():
        assert_equal(fast_tolower(65), 97)
        assert_equal(fast_toupper(97), 65)
        assert_equal(isctype(65, 256), 256)
        assert_equal(isctype(65, 512), 0)
        assert_equal(isctype(97, 512), 512)


def test_the_locale_object_class_words() raises -> None:
    comptime if CompilationTarget.is_macos():
        return
    var loc = newlocale(
        LC_ALL_MASK, string_to_char_ptr("C"), null_ptr[Locale]()
    )
    assert_true(not is_null(loc), "the C locale is made")
    var alpha = wctype_l(string_to_char_ptr("alpha"), loc)
    assert_true(alpha != c_size_t(0), "the alpha class is named")
    assert_true(iswctype_l(Int32(65), alpha, loc) != 0, "A is alphabetic")
    assert_equal(iswctype_l(Int32(53), alpha, loc), 0, "5 is not")
    var upper = wctrans_l(string_to_char_ptr("toupper"), loc)
    assert_true(not is_null(upper), "the toupper mapping is named")
    assert_equal(towctrans_l(Int32(97), upper, loc), Int32(65))
    freelocale(loc)


def test_the_unlocked_wide_stream_words() raises -> None:
    comptime if CompilationTarget.is_macos():
        return
    var stream = tmpfile()
    assert_true(not is_null(stream), "a temporary stream is open")
    assert_equal(fputwc_unlocked(Int32(65), stream), Int32(65))
    assert_equal(fputws_unlocked(wide("bc"), stream), 1)
    assert_equal(fwprintf(stream, wide("de")), 2)
    assert_equal(fputwc_unlocked(Int32(70), stream), Int32(70))
    _ = rewind(stream)
    assert_equal(fgetwc_unlocked(stream), Int32(65))
    assert_equal(getwc_unlocked(stream), Int32(98))
    var row = unsafe_alloc[c_wchar](8)
    assert_true(
        not is_null(fgetws_unlocked(row, 8, stream)), "a wide line is read"
    )
    assert_equal(row.unsafe_load(0), Int32(99))
    assert_equal(fclose(stream), 0)


def test_the_wide_memory_stream_and_string_words() raises -> None:
    comptime if CompilationTarget.is_macos():
        return
    var output = unsafe_alloc[c_ptr[c_wchar]](1)
    output.unsafe_offset(0)[] = null_ptr[c_wchar]()
    var size = unsafe_alloc[c_size_t](1)
    size.unsafe_store(0, c_size_t(0))
    var stream = open_wmemstream(output, size)
    assert_true(not is_null(stream), "a wide memory stream is open")
    assert_equal(putwc_unlocked(Int32(90), stream), Int32(90))
    assert_equal(fclose(stream), 0)
    assert_equal(size.unsafe_load(0), c_size_t(1))
    var text = output.unsafe_offset(0)[]
    assert_equal(text.unsafe_load(0), Int32(90))

    var scan = tmpfile()
    assert_true(not is_null(scan), "a second temporary stream is open")
    assert_equal(fwprintf(scan, wide("de")), 2)
    _ = rewind(scan)
    assert_equal(fwscanf(scan, wide("de")), 0)
    assert_equal(fclose(scan), 0)
    assert_equal(swscanf(wide("abc"), wide("abc")), 0)
    assert_equal(wcstoq(wide("42"), null_ptr[c_ptr[c_wchar]](), 10), Int64(42))
    assert_equal(
        wcstouq(wide("42"), null_ptr[c_ptr[c_wchar]](), 10), UInt64(42)
    )
    assert_true(
        not is_null(wcswcs(wide("abcd"), wide("bc"))),
        "a wide substring is found",
    )
    var dst = unsafe_alloc[c_wchar](4)
    var src = wide("xyz")
    assert_equal(wmempcpy(dst, src, 3), dst.unsafe_offset(3))
    assert_equal(dst.unsafe_load(0), Int32(120))
    var end = wcschrnul(wide("ab"), 0)
    assert_equal(end.unsafe_load(0), 0)


def test_the_remnant_path_and_time_words() raises:
    comptime if not CompilationTarget.is_macos():
        var word = unsafe_alloc[UInt8](16)
        var i = 0
        var name = String("/a/b/c")
        for byte in name.bytes():
            word.unsafe_store(i, byte)
            i += 1
        word.unsafe_store(i, 0)
        assert_true(char_ptr_to_string(gnu_basename(word)) == "c")
        var path = string_to_char_ptr("/tmp/libc_remnant_XXXXXX")
        var file = mkstemp(path)
        assert_true(file >= 0, "a file for the remnant calls is made")
        assert_equal(lchmod(path, UInt32(0o600)), 0)
        assert_equal(futimesat(AT_FDCWD, path, null_ptr[timeval]()), 0)
        assert_equal(unlink(path), 0)
        assert_equal(close(file), 0)
        assert_equal(revoke(string_to_char_ptr("/dev/null")), -1)
        assert_equal(profil(null_ptr[c_ushort](), 0, 0, 0), 0)
        var ts = unsafe_alloc[timespec](1)
        ts[] = timespec()
        assert_equal(timespec_getres(ts, 1), 1)
        assert_equal(
            sigstack(null_ptr[sigstack_t](), null_ptr[sigstack_t]()), 0
        )
        assert_equal(tgkill(getpid(), gettid(), 999), -1)
        var old = ssignal(10, c_ptr[UInt8](unsafe_from_address=1))
        var back = ssignal(10, old)
        assert_true(not is_null(back), "SIGUSR1 was ignored a moment ago")


def test_the_remnant_process_and_semaphore_words() raises:
    comptime if not CompilationTarget.is_macos():
        var status = unsafe_alloc[c_int](1)
        var child = fork()
        if child == 0:
            _exit(42)
            return
        assert_equal(wait(status), child)
        var raw = status[]
        assert_true(WIFEXITED(raw), "the child left by exiting")
        assert_equal(WEXITSTATUS(raw), 42)
        var row = unsafe_alloc[UInt8](1024)
        row.unsafe_store(0, 0)
        assert_equal(getpw(UInt32(getuid()), row), 0)
        assert_true(row.unsafe_load(0) != 0, "the password row is written")

        assert_equal(
            semtimedop(-1, null_ptr[sembuf](), 0, null_ptr[timespec]()), -1
        )


def test_the_remnant_pthread_and_spawn_words() raises:
    comptime if not CompilationTarget.is_macos():
        var actions = unsafe_alloc[posix_spawn_file_actions_t](1)
        assert_equal(posix_spawn_file_actions_init(actions), 0)
        assert_equal(
            posix_spawn_file_actions_addchdir_np(
                actions, string_to_char_ptr("/")
            ),
            0,
        )
        assert_equal(posix_spawn_file_actions_addfchdir_np(actions, 0), 0)
        assert_equal(posix_spawn_file_actions_addclosefrom_np(actions, 3), 0)
        assert_equal(posix_spawn_file_actions_addtcsetpgrp_np(actions, 0), 0)
        assert_equal(posix_spawn_file_actions_destroy(actions), 0)


def test_the_remnant_fstab_host_alloc_and_directory_words() raises:
    comptime if not CompilationTarget.is_macos():
        _ = getfsent()
        endfsent()
        assert_true(
            is_null(getfsfile(string_to_char_ptr("/definitely-not-mounted"))),
            "no such mount point",
        )
        assert_true(
            is_null(getfsspec(string_to_char_ptr("no-such-device"))),
            "no such device",
        )
        var known = unsafe_alloc[c_ptr[hostent]](1)
        known[] = gethostbyname2(string_to_char_ptr("localhost"), 2)
        assert_true(not is_null(known[]), "localhost is known")
        var row_ptr = known.unsafe_offset(0)[]
        var address = row_ptr[].first_address()
        var he = unsafe_alloc[hostent](1)
        he[] = hostent()
        var hbuf = unsafe_alloc[UInt8](2048)
        var res = unsafe_alloc[c_ptr[hostent]](1)
        var herr = unsafe_alloc[c_int](1)
        assert_equal(
            gethostbyaddr_r(
                address.unsafe_bitcast[c_void](),
                4,
                2,
                he,
                hbuf,
                2048,
                res,
                herr,
            ),
            0,
        )
        var mem = pvalloc(16)
        assert_true(not is_null(mem), "a page is given")
        var text = unsafe_alloc[UInt8](32)
        assert_equal(strfromd(text, 32, string_to_char_ptr("%.1f"), 2.5), 3)
        assert_true(char_ptr_to_string(text) == "2.5")
        assert_equal(
            strfromf(text, 32, string_to_char_ptr("%.1f"), Float32(2.5)), 3
        )
        assert_true(char_ptr_to_string(text) == "2.5")
        var dir = opendir(string_to_char_ptr("/"))
        assert_true(not is_null(dir), "the root opens")
        var entry = unsafe_alloc[dirent](1)
        entry[] = dirent()
        var found = unsafe_alloc[c_ptr[dirent]](1)
        assert_equal(readdir64_r(dir, entry, found), 0)
        assert_true(not is_null(found[]), "a directory row is found")
        assert_equal(closedir(dir), 0)


def main() raises:
    test_the_legacy_math_words_and_the_c23_rounding_words()
    test_the_fast_case_conversions_and_the_class_bits()
    test_the_locale_object_class_words()
    test_the_unlocked_wide_stream_words()
    test_the_wide_memory_stream_and_string_words()
    test_the_remnant_path_and_time_words()
    test_the_remnant_process_and_semaphore_words()
    test_the_remnant_pthread_and_spawn_words()
    test_the_remnant_fstab_host_alloc_and_directory_words()
