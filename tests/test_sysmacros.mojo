from std.sys import CompilationTarget
from std.testing import assert_equal

from libc.sys.sysmacros import gnu_dev_major, gnu_dev_makedev, gnu_dev_minor


def test_a_device_number_taken_apart_and_put_back() raises:
    """`gnu_dev_major`, `gnu_dev_minor` and `gnu_dev_makedev` -- the two
    numbers inside a device number, taken apart and put back together.
    The major number names the kind of device and the minor number
    names which one; a value made from the two answers both again.
    """
    comptime if not CompilationTarget.is_macos():
        var dev = gnu_dev_makedev(8, 1)
        assert_equal(gnu_dev_major(dev), 8, "the kind of device comes back")
        assert_equal(
            gnu_dev_minor(dev), 1, "and which device of that kind comes back"
        )
        var other = gnu_dev_makedev(259, 7)
        assert_equal(
            gnu_dev_major(other), 259, "a larger major number is kept whole"
        )
        assert_equal(gnu_dev_minor(other), 7, "and its minor number with it")


def main() raises:
    test_a_device_number_taken_apart_and_put_back()
    print("test_sysmacros: ok")
