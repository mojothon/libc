# -----------------------------------
# author: llango
# email: rontomai@gmail.com
# github: github.com/llango
# ----------------------------------
from std.ffi import external_call
from std.memory import Pointer
from libc.constant import c_ptr


def swapon(path: c_ptr[UInt8], flags: Int32) -> Int32:
    """Libc Linux `swapon` function.

    Reference:
        https://man7.org/linux/man-pages/man2/swapon.2.html

    Description:
        The saying that makes a file or a block
        device the room the machine swaps to: what
        the asking names joins the places the
        kernel keeps pages it does not hold in
        memory. A word the kernel only says for
        the keeper of the machine -- an asking
        from anyone else is refused, and `errno`
        says so -- and a word the machine's
        library keeps, which Darwin's library has
        no such call to say.

    Args:
        path: The path of the file or device to
            swap on.
        flags: The words the asking says of how
            the swap place is kept.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["swapon", Int32, c_ptr[UInt8], Int32](path, flags)


def swapoff(path: c_ptr[UInt8]) -> Int32:
    """Libc Linux `swapoff` function.

    Reference:
        https://man7.org/linux/man-pages/man2/swapon.2.html

    Description:
        The saying that takes a swap place away:
        what the asking names stops being a place
        the kernel keeps pages it does not hold in
        memory, and what is swapped out there is
        read back in first. A word the kernel only
        says for the keeper of the machine -- an
        asking from anyone else is refused, and
        `errno` says so -- and a word the machine's
        library keeps, which Darwin's library has
        no such call to say.

    Args:
        path: The path of the swap place to take
            away.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["swapoff", Int32, c_ptr[UInt8]](path)
