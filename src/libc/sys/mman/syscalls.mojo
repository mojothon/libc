from std.sys import CompilationTarget
from libc.constant import c_int, c_uint, c_size_t, c_void

# -----------------------------------
# author: llango
# email: rontomai@gmail.com
# github: github.com/llango
# ----------------------------------
from std.ffi import external_call
from std.memory import Pointer
from libc.constant import c_ptr


def madvise(addr: c_ptr[UInt8], length: Int64, advice: Int32) -> Int32:
    """C library <sys/mman.h> function `madvise`.

    Reference:
        https://man7.org/linux/man-pages/man2/madvise.2.html

    Args:
        addr: The address to madvise.
        length: The length of the region to madvise.
        advice: The advice to give to the kernel.

    Description:
        madvise() lets the kernel know if the application is interested in the specified region of
        memory.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["madvise", Int32, c_ptr[UInt8], Int64, Int32](
        addr, length, advice
    )


def mincore(addr: c_ptr[UInt8], length: Int64, vec: c_ptr[UInt8]) -> Int32:
    """C library <sys/mman.h> function `mincore`.

    Reference:
        https://man7.org/linux/man-pages/man2/mincore.2.html

    Args:
        addr: The address to mincore.
        length: The length of the region to mincore.
        vec: The vector to store the result in.

    Description:
        mincore() returns a vector of bytes indicating which pages are resident in physical memory,
        i.e. if the page is present in the page tables of the process.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["mincore", Int32, c_ptr[UInt8], Int64, c_ptr[UInt8]](
        addr, length, vec
    )


def mlock(addr: c_ptr[UInt8], length: Int64) -> Int32:
    """C library <sys/mman.h> function `mlock`.

    Reference:
        https://man7.org/linux/man-pages/man2/mlock.2.html

    Args:
        addr: The address to mlock.
        length: The length of the region to mlock.

    Description:
        mlock() locks the specified region of memory in physical memory, preventing it from being
        paged to disk.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["mlock", Int32, c_ptr[UInt8], Int64](addr, length)


def mlock2(addr: c_ptr[UInt8], length: Int64, flags: Int32) -> Int32:
    """C library <sys/mman.h> function `mlock2`.

    Reference:
        https://man7.org/linux/man-pages/man2/mlock2.2.html

    Args:
        addr: The address to mlock2.
        length: The length of the region to mlock2.
        flags: The flags to use for mlock2.

    Description:
        mlock2() is similar to mlock(), but it allows the caller to specify additional flags.

    Returns:
        0 on success, -1 on error.

    Notes:
        mlock2(2) is Linux-specific, the man page says so on its first
        line. It is `mlock` with extra flags, none of which are set
        with a 0 argument.
    """
    return external_call["mlock2", Int32, c_ptr[UInt8], Int64, Int32](
        addr, length, flags
    )


def munlock(addr: c_ptr[UInt8], length: Int64) -> Int32:
    """C library <sys/mman.h> function `munlock`.

    Reference:
        https://man7.org/linux/man-pages/man2/munlock.2.html

    Args:
        addr: The address to munlock.
        length: The length of the region to munlock.

    Description:
        munlock() unlocks the specified region of memory, allowing it to be paged to disk again.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["munlock", Int32, c_ptr[UInt8], Int64](addr, length)


def mlockall(flags: Int32) -> Int32:
    """C library <sys/mman.h> function `mlockall`.

    Reference:
        https://man7.org/linux/man-pages/man2/mlockall.2.html

    Args:
        flags: The flags to use for mlockall.

    Description:
        mlockall() locks all the pages of the process's address space in physical memory, preventing
        them from being paged to disk.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["mlockall", Int32, Int32](flags)


def munlockall() -> Int32:
    """C library <sys/mman.h> function `munlockall`.

    Reference:
        https://man7.org/linux/man-pages/man2/munlockall.2.html

    Description:
        munlockall() unlocks all the pages of the process's address space, allowing them to be
        paged to disk again.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["munlockall", Int32]()


def mmap(
    addr: c_ptr[UInt8],
    length: Int64,
    prot: Int32,
    flags: Int32,
    fd: Int32,
    offset: Int64,
) -> c_ptr[UInt8]:
    """C library <sys/mman.h> function `mmap`.

    Reference:
        https://man7.org/linux/man-pages/man2/mmap.2.html

    Args:
        addr: The address to mmap.
        length: The length of the region to mmap.
        prot: The protection to use for the region.
        flags: The flags to use for the mapping.
        fd: The file descriptor to map from.
        offset: The offset to map from.

    Description:
        mmap() maps the specified region of memory in the calling process's address space.

    Returns:
        The address of the mapped region, or MAP_FAILED on error.
    """
    return external_call[
        "mmap", c_ptr[UInt8], c_ptr[UInt8], Int64, Int32, Int32, Int32, Int64
    ](addr, length, prot, flags, fd, offset)


def mprotect(addr: c_ptr[UInt8], length: Int64, prot: Int32) -> Int32:
    """C library <sys/mman.h> function `mprotect`.

    Reference:
        https://man7.org/linux/man-pages/man2/mprotect.2.html

    Args:
        addr: The address to mprotect.
        length: The length of the region to mprotect.
        prot: The protection to use for the region.

    Description:
        mprotect() changes the protection of the specified region of memory in the calling process's
        address space.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["mprotect", Int32, c_ptr[UInt8], Int64, Int32](
        addr, length, prot
    )


def msync(addr: c_ptr[UInt8], length: Int64, flags: Int32) -> Int32:
    """C library <sys/mman.h> function `msync`.

    Reference:
        https://man7.org/linux/man-pages/man2/msync.2.html

    Args:
        addr: The address to msync.
        length: The length of the region to msync.
        flags: The flags to use for msync.

    Description:
        msync() flushes changes to the specified region of memory to the underlying storage device.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["msync", Int32, c_ptr[UInt8], Int64, Int32](
        addr, length, flags
    )


def munmap(addr: c_ptr[UInt8], length: Int64) -> Int32:
    """C library <sys/mman.h> function `munmap`.

    Reference:
        https://man7.org/linux/man-pages/man2/munmap.2.html

    Args:
        addr: The address to munmap.
        length: The length of the region to munmap.

    Description:
        munmap() unmaps the specified region of memory from the calling process's address space.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["munmap", Int32, c_ptr[UInt8], Int64](addr, length)


def shm_open(name: c_ptr[UInt8], oflag: Int32, mode: Int32) -> Int32:
    """C library <sys/mman.h> function `shm_open`.

    Reference:
        https://man7.org/linux/man-pages/man2/shm_open.2.html

    Args:
        name: The name of the shared memory object: a NUL-terminated
            string, and one that begins with a `/`. A Mojo `String` is
            not what C is given here, for all that `String` is what the
            rest of this package writes; C wants the bytes.
        oflag: The flags to use for opening the shared memory object.
        mode: The mode to use for creating the shared memory object.

    Description:
        shm_open() opens a shared memory object.

    Returns:
        A descriptor for the shared memory object, like the other opens
        give: a small number that is not a success code, or -1 on failure
        with `errno` set. Zero is a descriptor too, so this is asked about
        with -1 and nothing else.
    """
    return external_call["shm_open", Int32, c_ptr[UInt8], Int32, Int32](
        name, oflag, mode
    )


def shm_unlink(name: c_ptr[UInt8]) -> Int32:
    """C library <sys/mman.h> function `shm_unlink`.

    Reference:
        https://man7.org/linux/man-pages/man2/shm_unlink.2.html

    Args:
        name: The name of the shared memory object, a NUL-terminated
            string beginning with a `/`, as `shm_open` was given it.

    Description:
        shm_unlink() removes a shared memory object.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["shm_unlink", Int32, c_ptr[UInt8]](name)


def remap_file_pages(
    addr: c_ptr[UInt8], size: Int64, prot: Int32, pgoff: Int64, flags: Int32
) -> Int32:
    """C library <sys/mman.h> function `remap_file_pages`.

    Reference:
        https://man7.org/linux/man-pages/man2/remap_file_pages.2.html

    Args:
        addr: The address to remap_file_pages.
        size: The size of the region to remap_file_pages.
        prot: The protection to use for the region.
        pgoff: The offset to remap_file_pages.
        flags: The flags to use for remap_file_pages.

    Description:
        remap_file_pages() changes the mapping of the specified region of a file into the calling
        process's address space.

    Returns:
        0 on success, -1 on error.
    """
    return external_call[
        "remap_file_pages", Int32, c_ptr[UInt8], Int64, Int32, Int64, Int32
    ](addr, size, prot, pgoff, flags)


def posix_madvise(addr: c_ptr[UInt8], length: Int64, advice: Int32) -> Int32:
    """C library <sys/mman.h> function `posix_madvise`.

    Reference:
        https://man7.org/linux/man-pages/man2/posix_madvise.2.html

    Args:
        addr: The address to posix_madvise.
        length: The length of the region to posix_madvise.
        advice: The advice to use for posix_madvise.

    Description:
        posix_madvise() lets the kernel know if the application is interested in the specified region
        of memory.

    Returns:
        0 on success, -1 on error.
    """
    return external_call["posix_madvise", Int32, c_ptr[UInt8], Int64, Int32](
        addr, length, advice
    )


# The two bits of `mremap`'s flag word, and the one the kernel added
# for a caller that wants the old pages left standing behind the new
# map: the word is the kernel's own, Linux only, which is where the
# call itself lives.
comptime MREMAP_MAYMOVE: Int32 = 1
comptime MREMAP_FIXED: Int32 = 2
comptime MREMAP_DONTUNMAP: Int32 = 4


def mremap(
    old_address: c_ptr[UInt8], old_size: Int64, new_size: Int64, flags: Int32
) -> c_ptr[UInt8]:
    """C library <sys/mman.h> function `mremap`, taken without the
    fifth argument, which only the `MREMAP_FIXED` ask needs.

    Reference:
        https://man7.org/linux/man-pages/man3/mremap.3.html

    Description:
        Grows or shrinks a mapping the kernel made, keeping what was
        in it: the pages the caller had are the pages the caller has
        again, at whatever address the kernel can hold the wider or
        the narrower map -- which may be the address the caller gave
        and may not, the flag word saying whether the kernel may
        move it.

    Args:
        old_address: The map the caller has, as `mmap` gave it.
        old_size: How many bytes the old map holds; the kernel rounds
            up to whole pages, which is why a size smaller than one
            page is the same ask as one page.
        new_size: How many bytes the caller wants the map to be.
        flags: `MREMAP_MAYMOVE` to let the kernel move the map where
            it fits, which is the asking a grow usually needs.

    Returns:
        The address of the map as it now stands, or the old one
        returned unchanged when it could stand, and a pointer that
        fails the caller's check for failure with `errno` saying
        why.

    Notes:
        Linux-specific; the wrapper has been in the C library since
        2.2.5. C's own prototype takes a fifth argument, a new
        address for the `MREMAP_FIXED` ask, and the asking here is
        the four-argument form: the fixed ask wants a spot the
        caller names, which this binding does not take, and a
        caller that wants it asks the kernel directly with what
        this package does not pretend to hand it. What a refused
        ask comes back as is a pointer no check passes -- the call
        returning the map or the word for failure, in the same
        slot.

        The sizes are promises about pages: the kernel rounds both
        up, so a grow by a byte is a grow by a page, and a size
        the caller says is smaller than the map really holds is
        the caller's mistake to unmap the rest.

        What the kernel keeps is the content, whatever it moves:
        the bytes the caller wrote before the ask are the bytes it
        reads after it, at the address the answer names.
    """
    return external_call[
        "mremap", c_ptr[UInt8], c_ptr[UInt8], Int64, Int64, Int32
    ](old_address, old_size, new_size, flags)


def pkey_alloc(p0: c_uint, p1: c_uint) -> c_int:
    """Libc C function `pkey_alloc`.

    Prototype:
        int pkey_alloc(unsigned int, unsigned int)

    Description:
        Allocates a protection key with the given flags and rights.

    Args:
        p0: The unsigned int C takes.
        p1: The unsigned int C takes.

    Returns:
        Zero on success, -1 when the kernel refuses it.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["pkey_alloc", c_int, c_uint, c_uint](p0, p1)
    else:
        return Int32(-1)


def pkey_free(p0: c_int) -> c_int:
    """Libc C function `pkey_free`.

    Prototype:
        int pkey_free(int)

    Description:
        Releases a protection key.

    Args:
        p0: The int C takes.

    Returns:
        Zero on success, -1 when the kernel refuses it.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["pkey_free", c_int, c_int](p0)
    else:
        return Int32(-1)


def pkey_get(p0: c_int) -> c_int:
    """Libc C function `pkey_get`.

    Prototype:
        int pkey_get(int)

    Description:
        Reads the access rights of a protection key.

    Args:
        p0: The int C takes.

    Returns:
        Zero on success, -1 when the kernel refuses it.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["pkey_get", c_int, c_int](p0)
    else:
        return Int32(-1)


def pkey_mprotect(
    p0: c_ptr[c_void], p1: c_size_t, p2: c_int, p3: c_int
) -> c_int:
    """Libc C function `pkey_mprotect`.

    Prototype:
        int pkey_mprotect(void *, size_t, int, int)

    Description:
        Applies a protection key to a range of memory.

    Args:
        p0: The void * C takes.
        p1: The size_t C takes.
        p2: The int C takes.
        p3: The int C takes.

    Returns:
        Zero on success, -1 when the kernel refuses it.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "pkey_mprotect", c_int, c_ptr[c_void], c_size_t, c_int, c_int
        ](p0, p1, p2, p3)
    else:
        return Int32(-1)


def pkey_set(p0: c_int, p1: c_uint) -> c_int:
    """Libc C function `pkey_set`.

    Prototype:
        int pkey_set(int, unsigned int)

    Description:
        Sets the access rights for a protection key.

    Args:
        p0: The int C takes.
        p1: The unsigned int C takes.

    Returns:
        Zero on success, -1 when the kernel refuses it.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["pkey_set", c_int, c_int, c_uint](p0, p1)
    else:
        return Int32(-1)
