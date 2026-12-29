from std.ffi import c_char
from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal, assert_true

from libc.constant import AT_FDCWD, c_long, c_ptr, c_void, ENOTDIR
from libc.errno import EBADF, get_errno, set_errno
from libc.fcntl import O_CREAT, O_RDONLY, O_TRUNC, O_WRONLY, O_RDWR, O_DIRECTORY
from libc.dirent import (
    DT_DIR,
    fts_close,
    fts_open,
    getdirentries,
    getdents64,
    ftw64,
    ftw,
    nftw64,
    nftw,
    FTW_F,
    FTW_D,
    FTW,
    DT_REG,
    DIRENT_BYTES,
    DIRENT_NAME_OFFSET,
    alphasort,
    closedir,
    dirent,
    dirfd,
    fdopendir,
    opendir,
    readdir,
    readdir_r,
    rewinddir,
    scandir,
    scandirat,
    seekdir,
    telldir,
    versionsort,
)
from libc.fcntl import open
from libc.stdlib import free
from libc.string import strcmp
from libc.sys.stat import Stat, mkdir, stat
from libc.unistd import close, rmdir, unlink
from libc.utils import is_null, null_ptr, string_to_char_ptr
from libc.dirent import (
    fts_children,
    fts_read,
    fts_set,
    fts64_children,
    fts64_close,
    fts64_open,
    fts64_read,
    fts64_set,
    FTSENT,
    FTSENT64,
    FTS64,
)


def test_opendir_readdir() raises:
    """A stream handed every entry until there are none left.

    Which entries there are is the directory's business, but two of them
    are not: `.` and `..` are in every directory, which is the one thing
    that can be asserted about a listing without knowing what is being
    listed. Reaching the end and finding them there is what says the loop
    walked the stream, and the `NULL` that ends it is what says when.
    """
    var path = string_to_char_ptr("/tmp")
    var dirp = opendir(path)
    assert_true(not is_null(dirp), "/tmp opens")

    var dot = string_to_char_ptr(".")
    var dotdot = string_to_char_ptr("..")
    var seen_dot = False
    var seen_dotdot = False
    var count = 0
    # The inode in the `.` entry is the directory's own, which `stat`
    # answers independently: two readers of one fact, so a layout constant
    # that names the wrong byte gives a number that disagrees with the one
    # the kernel wrote. Comparing two `readdir` reads against each other
    # would not: they read through the same constant, and would agree on
    # being wrong.
    var about = unsafe_alloc[Stat](1)
    assert_equal(stat(path, about), 0, "and /tmp can be asked about, so")
    var seen_ino = False
    while True:
        var entry = readdir(dirp)
        if is_null(entry):
            break
        count += 1
        var name = entry.unsafe_bitcast[UInt8]().unsafe_offset(
            DIRENT_NAME_OFFSET
        )
        if Int(strcmp(name, dot)) == 0:
            seen_dot = True
            assert_equal(
                Int(entry.unsafe_offset(0)[].ino()),
                Int(about[].ino()),
                "the inode it carries is the one stat gives",
            )
            seen_ino = True
        if Int(strcmp(name, dotdot)) == 0:
            seen_dotdot = True
    assert_true(seen_ino, "and the entry it was read from was there")

    assert_true(count > 0, "and it has entries in it, and")
    assert_true(seen_dot, "the one every directory has, and")
    assert_true(seen_dotdot, "the other one every directory has")

    assert_equal(closedir(dirp), 0)
    dot.unsafe_free()
    dotdot.unsafe_free()
    path.unsafe_free()


def test_dirfd() raises:
    """`dirfd` answers with the descriptor the stream reads through.

    For a stream made by `fdopendir` that is the descriptor it was handed
    and not a copy of it — taking ownership is exactly that — so the
    number is known in advance and is asked for exactly. What follows from
    it is asked as well: `closedir` closes that descriptor, which the
    `close` after it says, since a descriptor already closed is one `close`
    refuses.
    """
    var path = string_to_char_ptr("/tmp")
    var fd = open(path, O_RDONLY)
    assert_true(fd >= 0, "/tmp opens")

    var dirp = fdopendir(fd)
    assert_true(not is_null(dirp), "and makes a stream of it")
    assert_equal(
        dirfd(dirp), fd, "which reads through that descriptor and no other"
    )

    assert_equal(closedir(dirp), 0, "and closing the stream closes it, so")
    assert_equal(close(fd), -1, "the descriptor it took is not there any more")
    path.unsafe_free()


def test_telldir_and_seekdir() raises:
    var path = string_to_char_ptr("/tmp")
    var dirp = opendir(path)

    var start = telldir(dirp)
    assert_true(start >= 0, "a fresh stream is somewhere")

    _ = readdir(dirp)
    assert_true(telldir(dirp) != start, "reading an entry moves it on")

    seekdir(dirp, start)
    assert_equal(telldir(dirp), start, "seekdir goes back to where it was")

    # What rewinding promises is that the stream is at the beginning
    # again. What it does not promise is the number `telldir` gives for
    # that: on Darwin it is not the one it gave before the rewind, so
    # asking for the same number is asking for more than POSIX says.
    rewinddir(dirp)
    assert_true(Int(UInt(readdir(dirp))) != 0, "there is an entry to read")

    assert_equal(closedir(dirp), 0)
    path.unsafe_free()


def test_fdopendir() raises:
    """A stream from a descriptor rather than from a path."""
    var path = string_to_char_ptr("/tmp")
    var fd = open(path, O_RDONLY)
    assert_true(fd >= 0, "/tmp opens")

    var dirp = fdopendir(fd)
    assert_true(Int(UInt(dirp)) != 0, "and the descriptor opens a stream")

    # `closedir` closes the descriptor that came with it, so this is the
    # last thing to do with either of them.
    assert_equal(closedir(dirp), 0)
    path.unsafe_free()


def test_scandir() raises:
    """A whole directory in one call: the entries come back as a vector
    of their own, every one of them readable at once rather than one
    buffer used over and over as `readdir` does it.
    """
    var path = string_to_char_ptr("/tmp")
    var list = unsafe_alloc[c_ptr[c_ptr[dirent]]](1)
    list.unsafe_offset(0)[] = null_ptr[c_ptr[dirent]]()

    var n = scandir(path, list, null_ptr[UInt8](), null_ptr[UInt8]())
    assert_true(n > 0, "/tmp has entries in it")

    var vector = list[]
    for i in range(Int(n)):
        var entry = vector.unsafe_offset(i)[]
        assert_true(entry[].name().byte_length() > 0, "and each one is named")

    # The vector and every entry in it were allocated for this call, so
    # releasing them is on the caller and on nothing else.
    for i in range(Int(n)):
        _ = free(vector.unsafe_offset(i)[].unsafe_bitcast[c_void]())
    _ = free(vector.unsafe_bitcast[c_void]())

    list.unsafe_free()
    path.unsafe_free()


def test_scandir_on_something_that_is_not_a_directory() raises:
    """A file is not a directory, and the way this says so is -1 rather
    than a vector of nothing: a zero-length answer means an empty
    directory, which is not the same thing at all.
    """
    var path = string_to_char_ptr("/dev/null")
    var list = unsafe_alloc[c_ptr[c_ptr[dirent]]](1)
    list.unsafe_offset(0)[] = null_ptr[c_ptr[dirent]]()

    assert_equal(
        scandir(path, list, null_ptr[UInt8](), null_ptr[UInt8]()),
        -1,
        "a file is not a directory",
    )

    list.unsafe_free()
    path.unsafe_free()


def test_alphasort_puts_two_names_where_strcmp_puts_them() raises:
    """The comparator `scandir` would have used, asked of two entries it
    actually handed back. `/dev` is the directory because a pair is
    wanted and that one always has one; nothing else about it is assumed.

    Asked by name rather than by the number, since which number comes
    back is the platform's business — only the sign is promised, and
    `strcmp` on the same two names is what it is checked against.
    """
    var path = string_to_char_ptr("/dev")
    var list = unsafe_alloc[c_ptr[c_ptr[dirent]]](1)
    list.unsafe_offset(0)[] = null_ptr[c_ptr[dirent]]()

    var n = scandir(path, list, null_ptr[UInt8](), null_ptr[UInt8]())
    assert_true(n >= 2, "/dev has a pair of entries in it")

    var vector = list[]
    var a = vector.unsafe_offset(0)
    var b = vector.unsafe_offset(1)
    var name_a = a[].unsafe_bitcast[UInt8]().unsafe_offset(DIRENT_NAME_OFFSET)
    var name_b = b[].unsafe_bitcast[UInt8]().unsafe_offset(DIRENT_NAME_OFFSET)

    var by_name = Int(strcmp(name_a, name_b))
    var by_sort = Int(alphasort(a, b))
    assert_true(
        (by_name < 0 and by_sort < 0)
        or (by_name > 0 and by_sort > 0)
        or (by_name == 0 and by_sort == 0),
        "the two names sort the way strcmp puts them",
    )

    for i in range(Int(n)):
        _ = free(vector.unsafe_offset(i)[].unsafe_bitcast[c_void]())
    _ = free(vector.unsafe_bitcast[c_void]())

    list.unsafe_free()
    path.unsafe_free()


def test_versionsort_compares_names_by_version() raises:
    """`versionsort` orders two names by the numbers in them: "file2"
    sorts before "file10" where `alphasort` puts "file10" first. The
    records are built here rather than read from a directory, so the
    pair is the same on every machine. It is a GNU word and Darwin's
    library has no symbol for it.
    """
    comptime if not CompilationTarget.is_macos():
        var a = unsafe_alloc[dirent](1)
        var b = unsafe_alloc[dirent](1)
        a.unsafe_offset(0)[] = dirent()
        b.unsafe_offset(0)[] = dirent()
        var name_a = "file2"
        var name_b = "file10"
        var bytes_a = a.unsafe_bitcast[UInt8]().unsafe_offset(
            DIRENT_NAME_OFFSET
        )
        var bytes_b = b.unsafe_bitcast[UInt8]().unsafe_offset(
            DIRENT_NAME_OFFSET
        )
        for i in range(name_a.byte_length()):
            bytes_a.unsafe_offset(i)[] = UInt8(ord(name_a[byte=i]))
        bytes_a.unsafe_offset(name_a.byte_length())[] = 0
        for i in range(name_b.byte_length()):
            bytes_b.unsafe_offset(i)[] = UInt8(ord(name_b[byte=i]))
        bytes_b.unsafe_offset(name_b.byte_length())[] = 0
        var pair = unsafe_alloc[c_ptr[dirent]](2)
        pair.unsafe_offset(0)[] = a
        pair.unsafe_offset(1)[] = b
        var pa = pair.unsafe_offset(0)
        var pb = pair.unsafe_offset(1)
        assert_true(
            Int(versionsort(pa, pb)) < 0,
            "file2 sorts before file10 by version",
        )
        assert_true(
            Int(versionsort(pb, pa)) > 0,
            "and file10 sorts after it",
        )
        assert_equal(
            Int(versionsort(pa, pa)),
            0,
            "a name is equal to itself",
        )
        assert_true(
            Int(alphasort(pa, pb)) > 0,
            "where the plain name order puts file10 first",
        )
        pair.unsafe_free()
        a.unsafe_free()
        b.unsafe_free()


def test_readdir_r_reads_what_readdir_reads() raises:
    """`readdir_r` reads the next entry of a directory into room the
    caller gives, rather than into one of its own.

    It is asked about the same directory `readdir` is asked about,
    and what is asked of the two is that they name the same file:
    two entries read one after the other from the top of a directory
    that is not empty carry the same inode. A call that filled the
    wrong room, or read the number out of the wrong place in it,
    names a different file or none at all.

    `/dev` is the directory, being one every machine has and one
    that is never empty.
    """
    var path = string_to_char_ptr("/dev")

    var plain = opendir(path)
    assert_true(not is_null(plain), "/dev opens, and")
    var first = readdir(plain)
    assert_true(not is_null(first), "readdir reads an entry in it")

    var again = opendir(path)
    assert_true(not is_null(again), "and opened again, readdir_r reads one too")

    var entry = unsafe_alloc[dirent](1)
    var result = unsafe_alloc[c_ptr[dirent]](1)
    assert_equal(
        readdir_r(again, entry, result), 0, "without anything going wrong, and"
    )
    assert_true(
        not is_null(result.unsafe_offset(0)[]),
        "there was an entry to read, and",
    )
    assert_equal(
        entry.unsafe_offset(0)[].ino(),
        first.unsafe_offset(0)[].ino(),
        "it is the same file readdir named",
    )

    path.unsafe_free()
    entry.unsafe_free()
    result.unsafe_free()


def test_the_type_of_each_entry_and_the_room_its_record_takes() raises:
    """Two more members of the record, and one of them is answered by
    a room this test builds: a directory made in `/tmp` with an
    ordinary file in it, walked with the accessors rather than with
    raw offsets.

    The type byte of the `.` and the `..` every directory carries is
    `DT_DIR`, and the file the test puts there answers `DT_REG` —
    which is what says the type reader is over the type byte and not
    over the name. The room the record takes is asked of every entry:
    it has to hold the header in front of the name and the name
    itself, and — on glibc, whose records are packed — it cannot hold
    much more than that, which is the bound that keeps `reclen`
    reading its own two bytes and not some other member's. Darwin's
    filesystems pad the record to a grain of their own, so the only
    bound asked of it there is that it fit the buffer it was read
    into.
    """
    comptime ROOM = "/tmp/libc_dirent_room"
    var room = string_to_char_ptr(ROOM)
    _ = mkdir(room, 0o755)
    var inside = string_to_char_ptr(ROOM + "/inside")
    var made = open(inside, O_WRONLY | O_CREAT | O_TRUNC, 0o644)
    assert_true(made >= 0, "the ordinary file is put in the room")
    assert_equal(close(made), 0, "and is closed")

    var dirp = opendir(room)
    assert_true(not is_null(dirp), "the room opens")

    var seen_the_file = False
    var count = 0
    while True:
        var entry = readdir(dirp)
        if is_null(entry):
            break
        count += 1

        var named = entry[].name()
        var held = named.byte_length()
        var takes = Int(entry[].reclen())
        assert_true(
            takes >= DIRENT_NAME_OFFSET + held,
            "the record holds the header and the name",
        )
        comptime if CompilationTarget.is_macos():
            assert_true(
                takes <= DIRENT_BYTES,
                "and it fits the buffer, APFS padding records to its "
                + "own grain",
            )
        else:
            assert_true(takes <= held + 28, "and not much more than that")

        if named == "." or named == "..":
            assert_equal(
                Int(entry[].type()),
                Int(DT_DIR),
                "the two every directory has are directories",
            )
        if named == "inside":
            assert_equal(
                Int(entry[].type()),
                Int(DT_REG),
                "and the file the test put there is an ordinary file",
            )
            seen_the_file = True

    assert_true(seen_the_file, "the file is among the entries")
    assert_true(count >= 3, "and there were the dots and the file to walk")

    assert_equal(closedir(dirp), 0, "the room is closed again")
    assert_equal(unlink(inside), 0, "the file is taken out")
    assert_equal(rmdir(room), 0, "and the room with it")


def test_what_the_directory_says_raw() raises:
    """`getdents64` -- what a directory keeps, read
    raw: the room the asking gives is filled with
    the saying the directory keeps itself, entry
    after entry, each with the length that takes
    the asking to the next. The asking walks the
    room by that length and proves the walk comes
    out even at the byte the saying said it filled.
    The names it said are there, and the kinds the
    saying gives are the ones the files are. A room
    read to the end says nothing the second time.
    A fd that is not a directory is refused with
    `errno` saying so. The word is Linux's own, and
    Darwin has no call that says it.
    """
    comptime if not CompilationTarget.is_macos():
        # a directory of the asking's own, with names said in it
        _ = mkdir(string_to_char_ptr("/tmp/mojo_gd64"), Int32(0o700))
        var made = string_to_char_ptr("/tmp/mojo_gd64/alpha")
        var a = open(made, O_CREAT | O_RDWR, 0o600)
        assert_true(a >= 0, "a name said into the directory")
        _ = close(a)
        var fd = open(
            string_to_char_ptr("/tmp/mojo_gd64"), O_RDONLY | O_DIRECTORY, 0
        )
        assert_true(fd >= 0, "the directory, open for the reading")
        var room = unsafe_alloc[UInt8](4096)
        var said = Int(getdents64(Int32(fd), room, 4096))
        assert_true(
            said > 0, "the saying fills the room with what the directory keeps"
        )
        # walk by the length each entry says, and find the names
        var walked = 0
        var off = 0
        var found_alpha = False
        while off < said:
            # the length stands at byte 16, two bytes little-endian
            var reclen = Int(room.unsafe_offset(off + 16)[]) + (
                Int(room.unsafe_offset(off + 17)[]) << 8
            )
            assert_true(
                reclen >= 24, "an entry is at least the room the saying says"
            )
            # the kind stands at byte 18, one byte, after the length
            var kind = room.unsafe_offset(off + 18)[]
            var nm = room.unsafe_offset(off + 19)
            if strcmp(nm, string_to_char_ptr("alpha")) == 0:
                found_alpha = True
                assert_equal(
                    Int(kind), 8, "the name said as a file is said as one"
                )
            walked += reclen
            off += reclen
        assert_true(found_alpha, "the name said into it comes back out of it")
        assert_equal(
            walked, said, "the walk comes out even where the saying stopped"
        )
        # a room read to the end says nothing the second time
        var second = Int(getdents64(Int32(fd), room, 4096))
        assert_equal(
            second, 0, "a room read to the end says nothing the second time"
        )
        _ = close(fd)
        # a fd that is not a directory
        var plain = open(string_to_char_ptr("/etc/hostname"), O_RDONLY, 0)
        assert_true(plain >= 0, "a file that is not a directory, open")
        set_errno(0)
        assert_equal(
            Int(getdents64(Int32(plain), room, 4096)),
            -1,
            "a fd that is not a directory is refused",
        )
        assert_equal(Int(get_errno()), Int(ENOTDIR), "with errno saying so")
        _ = close(plain)
        _ = unlink(made)
        _ = rmdir(string_to_char_ptr("/tmp/mojo_gd64"))


def test_what_the_directory_says_with_where_next_starts() raises:
    """`getdirentries` -- what a directory
    keeps, read raw, with where the next
    reading starts: the room is filled
    entry after entry, each saying how
    long it is, and the names said into
    the directory come back out of it. A
    directory read to the end says
    nothing the second time, and a fd
    that is not a directory is refused
    with `errno` saying so.
    """
    # The raw room is read the way glibc lays it out, byte by
    # byte; what Darwin keeps for its own reading is proved by
    # the stream tests, which is where the same room is read
    # the way the platform says.
    comptime if not CompilationTarget.is_macos():
        # a directory of the asking's own, with names said in it
        _ = mkdir(string_to_char_ptr("/tmp/mojo_gde"), Int32(0o700))
        var made = string_to_char_ptr("/tmp/mojo_gde/alpha")
        var a = open(made, O_CREAT | O_RDWR, 0o600)
        assert_true(a >= 0, "a name said into the directory")
        _ = close(a)
        var fd = open(
            string_to_char_ptr("/tmp/mojo_gde"), O_RDONLY | O_DIRECTORY, 0
        )
        assert_true(fd >= 0, "the directory, open for the reading")
        var room = unsafe_alloc[UInt8](4096)
        var where_next = unsafe_alloc[c_long](1)
        var said = Int(getdirentries(Int32(fd), room, 4096, where_next))
        assert_true(
            said > 0, "the saying fills the room with what the directory keeps"
        )
        # walk by the length each entry says, and find the names
        var walked = 0
        var off = 0
        var found_alpha = False
        while off < said:
            # the length stands at byte 16, two bytes little-endian
            var reclen = Int(room.unsafe_offset(off + 16)[]) + (
                Int(room.unsafe_offset(off + 17)[]) << 8
            )
            # the name sits where the platform says its name sits
            var nm = room.unsafe_offset(off + DIRENT_NAME_OFFSET)
            if strcmp(nm, string_to_char_ptr("alpha")) == 0:
                found_alpha = True
            walked += reclen
            off += reclen
        assert_true(found_alpha, "the name said into it comes back out of it")
        assert_equal(
            walked, said, "the walk comes out even where the saying stopped"
        )
        # a directory read to the end says nothing the second time
        var second = Int(getdirentries(Int32(fd), room, 4096, where_next))
        assert_equal(
            second,
            0,
            "a directory read to the end says nothing the second time",
        )
        _ = close(fd)
        # a fd that is not a directory
        var plain = open(string_to_char_ptr("/etc/hostname"), O_RDONLY, 0)
        assert_true(plain >= 0, "a file that is not a directory, open")
        set_errno(0)
        assert_equal(
            Int(getdirentries(Int32(plain), room, 4096, where_next)),
            -1,
            "a fd that is not a directory is refused",
        )
        assert_equal(Int(get_errno()), Int(ENOTDIR), "with errno saying so")
        _ = close(plain)
        _ = unlink(made)
        _ = rmdir(string_to_char_ptr("/tmp/mojo_gde"))
        room.unsafe_free()
        where_next.unsafe_free()


# The sayings the walk is given, one to keep
# walking and one to stop where the deep name is
# said: what the walk brings back proves what the
# saying was said of, without the saying keeping
# anything of its own.
def keep_walking(path: c_ptr[UInt8], about: c_ptr[Stat], kind: Int32) -> Int32:
    return 0


def keep_walking_deep(
    path: c_ptr[UInt8], about: c_ptr[Stat], kind: Int32, flag: c_ptr[FTW]
) -> Int32:
    return 0


def stop_at_the_deep_name(
    path: c_ptr[UInt8], about: c_ptr[Stat], kind: Int32, flag: c_ptr[FTW]
) -> Int32:
    if strcmp(path, string_to_char_ptr("/tmp/mojo_ftw/sub/beta")) == 0:
        # the name said deep in the room: the walk has
        # to have stood two levels down to say it
        if Int(flag.unsafe_offset(0)[].level) == 2:
            return 42
        return 7
    return 0


def stop_at_the_root_name(
    path: c_ptr[UInt8], about: c_ptr[Stat], kind: Int32
) -> Int32:
    if strcmp(path, string_to_char_ptr("/tmp/mojo_ftw/alpha")) == 0:
        return 42
    return 0


def test_the_tree_walked() raises:
    """`ftw` and `nftw` -- the tree, walked: for
    each thing the walking stands on, the saying
    the asking gave is said with the name, what
    the file is said as, and the kind. What the
    saying answers is what the walk brings back,
    and the asking of a tree of its own proves
    the walk was walked by the answers: a saying
    that keeps walking brings back nothing, and
    a saying that stops at a name brings the
    answer it gave -- at the root with `ftw`, and
    two levels down with `nftw`, which is the
    one that says where the walk stood.
    """
    comptime if not CompilationTarget.is_macos():
        _ = mkdir(string_to_char_ptr("/tmp/mojo_ftw"), Int32(0o700))
        _ = mkdir(string_to_char_ptr("/tmp/mojo_ftw/sub"), Int32(0o700))
        var a = open(
            string_to_char_ptr("/tmp/mojo_ftw/alpha"), O_CREAT | O_RDWR, 0o600
        )
        assert_true(a >= 0, "a name said at the root")
        _ = close(a)
        var b = open(
            string_to_char_ptr("/tmp/mojo_ftw/sub/beta"),
            O_CREAT | O_RDWR,
            0o600,
        )
        assert_true(b >= 0, "a name said into the room")
        _ = close(b)
        # the newer word: a saying that keeps walking brings back nothing
        assert_equal(
            Int(
                nftw(
                    string_to_char_ptr("/tmp/mojo_ftw"), keep_walking_deep, 8, 0
                )
            ),
            0,
            "a saying that keeps walking is walked whole",
        )
        # a saying that stops at the name said two levels down,
        # which the walk reaches and the `FTW` it is said proves
        assert_equal(
            Int(
                nftw(
                    string_to_char_ptr("/tmp/mojo_ftw"),
                    stop_at_the_deep_name,
                    8,
                    0,
                )
            ),
            42,
            "the walk stands two levels down where the deep name is",
        )
        # the older word: the same walk, stopped at the name at the root
        assert_equal(
            Int(
                ftw(
                    string_to_char_ptr("/tmp/mojo_ftw"),
                    stop_at_the_root_name,
                    8,
                )
            ),
            42,
            "the older word walks the same walk and answers what it is told",
        )
        _ = unlink(string_to_char_ptr("/tmp/mojo_ftw/alpha"))
        _ = unlink(string_to_char_ptr("/tmp/mojo_ftw/sub/beta"))
        _ = rmdir(string_to_char_ptr("/tmp/mojo_ftw/sub"))
        _ = rmdir(string_to_char_ptr("/tmp/mojo_ftw"))


def stop_at_the_deep_name_wide(
    path: c_ptr[UInt8], about: c_ptr[Stat], kind: Int32, flag: c_ptr[FTW]
) -> Int32:
    if strcmp(path, string_to_char_ptr("/tmp/mojo_ftw64/sub/beta")) == 0:
        if Int(flag.unsafe_offset(0)[].level) == 2:
            return 42
        return 7
    return 0


def stop_at_the_root_name_wide(
    path: c_ptr[UInt8], about: c_ptr[Stat], kind: Int32
) -> Int32:
    if strcmp(path, string_to_char_ptr("/tmp/mojo_ftw64/alpha")) == 0:
        return 42
    return 0


def test_the_wide_room_walk() raises:
    """`ftw64` and `nftw64` -- the same walk
    `ftw` and `nftw` walk, said with the file's
    own keeping as the word the wide room says
    it in, which on this platform is the word
    the tree's own keeping says. The asking of
    a tree of its own proves the walk by the
    answers, the same way: a saying that stops
    at the name at the root, and one that stops
    at the name two levels down. The words are
    GNU's own, and Darwin has no call that says
    either.
    """
    comptime if not CompilationTarget.is_macos():
        _ = mkdir(string_to_char_ptr("/tmp/mojo_ftw64"), Int32(0o700))
        _ = mkdir(string_to_char_ptr("/tmp/mojo_ftw64/sub"), Int32(0o700))
        var a = open(
            string_to_char_ptr("/tmp/mojo_ftw64/alpha"), O_CREAT | O_RDWR, 0o600
        )
        assert_true(a >= 0, "a name said at the root")
        _ = close(a)
        var b = open(
            string_to_char_ptr("/tmp/mojo_ftw64/sub/beta"),
            O_CREAT | O_RDWR,
            0o600,
        )
        assert_true(b >= 0, "a name said into the room")
        _ = close(b)
        # the newer word, said in the wide room's word
        assert_equal(
            Int(
                nftw64(
                    string_to_char_ptr("/tmp/mojo_ftw64"),
                    stop_at_the_deep_name_wide,
                    8,
                    0,
                )
            ),
            42,
            "the wide room's word walks the same walk and stands two deep",
        )
        # the older word, said the same way
        assert_equal(
            Int(
                ftw64(
                    string_to_char_ptr("/tmp/mojo_ftw64"),
                    stop_at_the_root_name_wide,
                    8,
                )
            ),
            42,
            "the older word walks the same walk and answers what it is told",
        )
        _ = unlink(string_to_char_ptr("/tmp/mojo_ftw64/alpha"))
        _ = unlink(string_to_char_ptr("/tmp/mojo_ftw64/sub/beta"))
        _ = rmdir(string_to_char_ptr("/tmp/mojo_ftw64/sub"))
        _ = rmdir(string_to_char_ptr("/tmp/mojo_ftw64"))


def test_the_reading_done_at_a_number() raises:
    """`scandirat` -- the reading
    `scandir` does, done at a desk
    the asking names rather than at
    the one the process stands at:
    a name that is an absolute path
    is read as such and the number
    is not looked at, and a name
    that is not needs the number,
    so a number that is no file is
    refused.
    """
    # The call is glibc's own; Darwin's library has `scandir` and no word
    # that reads a name at a number, so there the asking is answered with
    # the one that cannot say.
    comptime if not CompilationTarget.is_macos():
        var list = unsafe_alloc[c_ptr[c_ptr[dirent]]](1)
        list.unsafe_offset(0)[] = null_ptr[c_ptr[dirent]]()
        var path = string_to_char_ptr("/tmp")
        # an absolute path is read as such: the number is not looked at
        var n = scandirat(
            Int32(-1), path, list, null_ptr[UInt8](), null_ptr[UInt8]()
        )
        assert_true(
            Int(n) > 0, "an absolute path is read whoever the number is"
        )
        var vector = list.unsafe_offset(0)[]
        for i in range(Int(n)):
            assert_true(
                vector.unsafe_offset(i)[][].name().byte_length() > 0,
                "and each one is named",
            )
        for i in range(Int(n)):
            _ = free(vector.unsafe_offset(i)[].unsafe_bitcast[c_void]())
        _ = free(vector.unsafe_bitcast[c_void]())
        # a name that is not an absolute path needs the number, and a
        # number that is no file is refused, saying why
        var dot = string_to_char_ptr(".")
        list.unsafe_offset(0)[] = null_ptr[c_ptr[dirent]]()
        set_errno(0)
        assert_equal(
            Int(
                scandirat(
                    Int32(-1), dot, list, null_ptr[UInt8](), null_ptr[UInt8]()
                )
            ),
            -1,
            "a name that needs the number is refused when there is no number",
        )
        assert_equal(
            Int(get_errno()),
            EBADF,
            "and the saying of why is that there is no file",
        )
        # the number's own directory, by ".": what `scandir` reads from
        # the way the process stands at, read from the number instead
        var fd = open(string_to_char_ptr("/tmp"), O_RDONLY | O_DIRECTORY)
        assert_true(fd >= 0, "the asking holds a desk of its own")
        list.unsafe_offset(0)[] = null_ptr[c_ptr[dirent]]()
        var m = scandirat(fd, dot, list, null_ptr[UInt8](), null_ptr[UInt8]())
        assert_true(
            Int(m) > 0, "and the desk's own directory is read at the number"
        )
        vector = list.unsafe_offset(0)[]
        for i in range(Int(m)):
            _ = free(vector.unsafe_offset(i)[].unsafe_bitcast[c_void]())
        _ = free(vector.unsafe_bitcast[c_void]())
        _ = close(fd)
        # AT_FDCWD is the desk the process stands at, said as a number
        list.unsafe_offset(0)[] = null_ptr[c_ptr[dirent]]()
        var k = scandirat(
            AT_FDCWD, dot, list, null_ptr[UInt8](), null_ptr[UInt8]()
        )
        assert_true(
            Int(k) > 0, "the desk the process stands at is said by its number"
        )
        vector = list.unsafe_offset(0)[]
        for i in range(Int(k)):
            _ = free(vector.unsafe_offset(i)[].unsafe_bitcast[c_void]())
        _ = free(vector.unsafe_bitcast[c_void]())
        list.unsafe_free()
        path.unsafe_free()
        dot.unsafe_free()


def test_a_walk_opened_and_closed() raises:
    """`fts_open` starts a walk and `fts_close` ends it.

    A walk of a directory that is there is opened, and closed again
    without asking for an entry: the stream belongs to the caller,
    and closing an opened one is nothing done wrong.
    """
    var paths = unsafe_alloc[c_ptr[UInt8]](2)
    paths.unsafe_offset(0)[] = string_to_char_ptr("/tmp")
    paths.unsafe_offset(1)[] = null_ptr[UInt8]()
    var stream = fts_open(paths, 0, null_ptr[NoneType]())
    assert_true(not is_null(stream), "a walk of a directory is opened")
    assert_equal(fts_close(stream), 0, "and the opened walk is closed")
    paths.unsafe_free()


def test_the_fts_entry_and_large_file_words() raises:
    """The entry-reading and large-file halves of a file-tree walk."""
    comptime if not CompilationTarget.is_macos():
        var fd = open(
            string_to_char_ptr("/tmp/libc276_fts_file"),
            O_CREAT | O_RDWR | O_TRUNC,
            0o644,
        )
        assert_true(fd >= 0, "a file to walk is made")
        close(fd)
        var paths = unsafe_alloc[c_ptr[UInt8]](2)
        paths.unsafe_offset(0)[] = string_to_char_ptr("/tmp/libc276_fts_file")
        paths.unsafe_offset(1)[] = null_ptr[UInt8]()
        var ft = fts_open(paths, 0x10, null_ptr[NoneType]())
        assert_true(Int(UInt(ft)) != 0, "a walk is opened")
        var entry = fts_read(ft)
        assert_true(Int(UInt(entry)) != 0, "an entry is read")
        var kids = fts_children(ft, 0)
        assert_true(is_null(kids), "a file has no children")
        assert_equal(fts_set(ft, entry, 0x01), 0, "the entry is skipped")
        assert_equal(fts_close(ft), 0, "the walk closes")
        var ft64 = fts64_open(paths, 0x10, null_ptr[NoneType]())
        assert_true(Int(UInt(ft64)) != 0, "a large-file walk is opened")
        var entry64 = fts64_read(ft64)
        assert_true(Int(UInt(entry64)) != 0, "a large-file entry is read")
        assert_true(is_null(fts64_children(ft64, 0)), "with no children")
        assert_equal(fts64_set(ft64, entry64, 0x01), 0, "and skips it")
        assert_equal(fts64_close(ft64), 0, "and closes")
        paths.unsafe_free()


def main() raises:
    test_a_walk_opened_and_closed()
    test_opendir_readdir()
    test_dirfd()
    test_telldir_and_seekdir()
    test_fdopendir()
    test_scandir()
    test_scandir_on_something_that_is_not_a_directory()
    test_the_reading_done_at_a_number()
    test_alphasort_puts_two_names_where_strcmp_puts_them()
    test_versionsort_compares_names_by_version()
    test_readdir_r_reads_what_readdir_reads()
    test_the_type_of_each_entry_and_the_room_its_record_takes()
    test_what_the_directory_says_raw()
    test_what_the_directory_says_with_where_next_starts()
    test_the_tree_walked()
    test_the_wide_room_walk()
    test_the_tree_walked()
    print("test_dirent: ok")
    test_the_fts_entry_and_large_file_words()
