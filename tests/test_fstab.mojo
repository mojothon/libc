from std.testing import assert_true

from libc.fstab import endfsent, setfsent


def test_the_table_walk_opens_and_closes() raises:
    """`setfsent` and `endfsent` -- the opening and the closing of the
    walk of the machine's file system table. The opening answers 1 when
    the table was opened and 0 when it was not, and a machine without
    the file answers 0 rather than an error. What is certain either way
    is that a walk opened and ended twice does not crash.
    """
    var opened = setfsent()
    assert_true(
        opened == 0 or opened == 1,
        "opening the table answers one of its two answers",
    )
    endfsent()
    _ = setfsent()
    endfsent()


def main() raises:
    test_the_table_walk_opens_and_closes()
