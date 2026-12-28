from std.sys import CompilationTarget
from std.testing import assert_true

from libc.utils import char_ptr_to_string

from libc.gnu import gnu_get_libc_release, gnu_get_libc_version


def test_the_library_names_itself() raises:
    """`gnu_get_libc_version` and `gnu_get_libc_release` -- the GNU C
    library saying which version it is and whether it is a released
    one. The version is a name with a dot in it, such as `2.35`, and
    the release name is not empty. Neither word takes an argument.
    """
    comptime if not CompilationTarget.is_macos():
        var version = char_ptr_to_string(gnu_get_libc_version())
        assert_true(version.byte_length() > 0, "the library has a version")
        assert_true(
            len(version.split(".")) > 1, "the version is spelled with a dot"
        )
        var release = char_ptr_to_string(gnu_get_libc_release())
        assert_true(release.byte_length() > 0, "the library has a release name")


def main() raises:
    test_the_library_names_itself()
    print("test_gnu: ok")
