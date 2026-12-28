from std.sys import CompilationTarget
from std.ffi import external_call

from libc.constant import c_int, c_ptr
from libc.utils import char_ptr_to_string, ptr_from_address


# Where each member of C's `struct ttyent` sits. Both platforms agree on
# every one of them, which is worth checking rather than asserting: six
# eight-byte members at 0, 8, 16, 24, 32 and 40, forty-eight bytes and
# eight-aligned either way.
#
# Numbers from glibc's `ttyent.h` and XNU's, and all six are compared with
# C's `offsetof` on both platforms by `scripts/check-layouts.py`.
comptime TTYS_NAME_OFFSET: Int = 0
comptime TTYS_GETTY_OFFSET: Int = 8
comptime TTYS_TYPE_OFFSET: Int = 16
comptime TTYS_STATUS_OFFSET: Int = 24
comptime TTYS_WINDOW_OFFSET: Int = 32
# glibc ends the row with `ty_comment`; Darwin has two more members
# first -- `ty_class`, then `ty_group` -- and `ty_comment` last of all.
comptime TTYS_CLASS_OFFSET: Int = 40
comptime TTYS_GROUP_OFFSET: Int = 48
comptime TTYS_COMMENT_OFFSET: Int = 56 if CompilationTarget.is_macos() else 40


struct ttyent:
    """A C `struct ttyent`: one row of the ttys database.

    Both platforms keep the first five members in the same places:
    `ty_name`, `ty_getty`, `ty_type`, `ty_status` and `ty_window` at
    0, 8, 16, 24 and 32. The one the platforms do not say the same way
    is `ty_status`: glibc keeps an `int` of flags there and Darwin
    keeps a pointer to the words the file says, and this package says
    nothing that would read it, because what is true of it depends on
    whoever is compiling. What follows differs too: glibc ends the row
    with `ty_comment` at 40, forty-eight bytes in all; Darwin has two
    more members first, `ty_class` and `ty_group`, and `ty_comment`
    last of all at 56, sixty-four bytes in all. The buffer holds the
    bigger of the two, and the offsets above say where each member is
    for whoever is compiling, which `scripts/check-layouts.py` checks
    against the headers both ways round.

    libc owns the object this points at, and may hand every caller the
    same one: two calls overwrite each other's answer, and nothing here
    frees it.
    """

    var _bytes: Array[UInt64, 8]

    def __init__(out self):
        """Zeroes the block, which is the state of one nothing has filled."""
        self._bytes = Array[UInt64, 8](fill=0)

    def _member(self, offset: Int) -> UInt64:
        """The eight bytes at `offset`, where each of these members begins."""
        return self._bytes[offset // 8]

    def _text_at(self, offset: Int) raises -> String:
        """What the `char *` stored at `offset` points at."""
        var held = self._member(offset)
        if held == 0:
            return String("")
        return char_ptr_to_string(ptr_from_address[UInt8](Int(held)))

    def ty_name(self) raises -> String:
        """The terminal's name, as in `console` or `ttyv0`."""
        return self._text_at(TTYS_NAME_OFFSET)

    def ty_getty(self) raises -> String:
        """The program to run on the terminal, or nothing where there is
        no program to run.
        """
        return self._text_at(TTYS_GETTY_OFFSET)

    def ty_type(self) raises -> String:
        """The terminal's type, as in `vt220` or `dialup`."""
        return self._text_at(TTYS_TYPE_OFFSET)


def setttyent() -> c_int:
    """C library <ttyent.h> function `setttyent`.

    Reference:
        https://man7.org/linux/man-pages/man3/getttyent.3.html

    Description:
        Opens the ttys database and winds it to the top, so the next
        `getttyent` is the first row again. A file the machine does not
        keep is not opened, and the asking is told so.

    Returns:
        1 when the file was opened, or 0 when it was not.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/setttyent.3p.html).
        Fn signature: `int setttyent(void)`.
    """
    return external_call["setttyent", c_int]()


def getttyent() -> c_ptr[ttyent]:
    """C library <ttyent.h> function `getttyent`.

    Reference:
        https://man7.org/linux/man-pages/man3/getttyent.3.html

    Description:
        The next row of the ttys database, from the top if `setttyent`
        just opened it and from wherever the last call left off
        otherwise.

    Returns:
        The row, or null when the database is at its end -- which is
        also the answer when there was no file to read at all.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/getttyent.3p.html).
        Fn signature: `struct ttyent *getttyent(void)`.

        What it points at belongs to libc and the next call overwrites
        it, so take what is wanted out of it before asking again.
    """
    return external_call["getttyent", c_ptr[ttyent]]()


def endttyent() -> c_int:
    """C library <ttyent.h> function `endttyent`.

    Reference:
        https://man7.org/linux/man-pages/man3/getttyent.3.html

    Description:
        Ends the walk through the ttys database and releases whatever it
        was holding open. Asking when nothing was open is not a wrong
        thing to do: the closing is said even so.

    Returns:
        1 when the walk was ended.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/endttyent.3p.html).
        Fn signature: `int endttyent(void)`.
    """
    return external_call["endttyent", c_int]()


def getttynam(name: c_ptr[UInt8]) -> c_ptr[ttyent]:
    """C library <ttyent.h> function `getttynam`.

    Reference:
        https://man7.org/linux/man-pages/man3/getttyent.3.html

    Description:
        The row of the ttys database that a name stands for, found by
        walking the file from the top and left where the walk was
        before. A name nothing in the file says is answered with a
        null.

    Args:
        name: The terminal's name, as in `console`.

    Returns:
        The row, or null when the file says nothing of the name.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/getttynam.3p.html).
        Fn signature: `struct ttyent *getttynam(const char *name)`.
    """
    return external_call["getttynam", c_ptr[ttyent], c_ptr[UInt8]](name)
