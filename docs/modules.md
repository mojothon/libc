# Modules

`Symbols` counts the public declarations in each sub-package. Treat a low count
as "only the essentials are wired up"; the calls left unasked and the
platform gaps are named at the bottom.

| Module | C header | Symbols |
| --- | --- | --- |
| `libc.math` | `<math.h>` | 192 |
| `libc.stdlib` | `<stdlib.h>` | 124 |
| `libc.float` | `<float.h>` | 30 |
| `libc.limits` | `<limits.h>` the widths of the integer types, and what a process may have | 24 |
| `libc.unistd` | `<unistd.h>` | 256 |
| `libc.file` | `<stdio.h>` file operations | 41 |
| `libc.ctype` | `<ctype.h>` | 33 |
| `libc.sys.socket` | `<sys/socket.h>` | 53 |
| `libc.sys.swap` | `<sys/swap.h>` the places the machine swaps to | 2 |
| `libc.sys.uio` | `<sys/uio.h>` | 2 |
| `libc.sys.stat` | `<sys/stat.h>` | 74 |
| `libc.sys.times` | `<sys/times.h>` | 2 |
| `libc.time` | `<time.h>` | 48 |
| `libc.fenv` | `<fenv.h>` | 31 |
| `libc.sys.mman` | `<sys/mman.h>` | 24 |
| `libc.sys.sigqueue` | `<signal.h>` a signal sent with a number, and the two waits | 5 |
| `libc.sys.inotify` | `<sys/inotify.h>` watching files for what happens | 24 |
| `libc.sys.eventfd` | `<sys/eventfd.h>` a counter behind a descriptor | 6 |
| `libc.sys.timerfd` | `<sys/timerfd.h>` a timer behind a descriptor | 6 |
| `libc.aio` | `<aio.h>` I/O handed over rather than waited for | 26 |
| `libc.argz` | `<argz.h>` strings held in one room | 12 |
| `libc.envz` | `<envz.h>` names and values held in a room | 6 |
| `libc.sys.sysinfo` | `<sys/sysinfo.h>` | 18 |
| `libc.sys.sysmacros` | `<sys/sysmacros.h>` the two numbers inside a device number | 3 |
| `libc.sys.timer` | `<time.h>` the timers Darwin does not have | 12 |
| `libc.pthread` | `<pthread.h>` | 175 |
| `libc.threads` | `<threads.h>` Linux only, the C11 threads | 40 |
| `libc.string` | `<string.h>` | 61 |
| `libc.stdio` | `<stdio.h>` output, buffering, pipes | 61 |
| `libc.complex` | `<complex.h>` | 46 |
| `libc.sched` | `<sched.h>` | 21 |
| `libc.signal` | `<signal.h>` an action, and a handler as its number | 79 |
| `libc.spawn` | `<spawn.h>` start a process without fork | 33 |
| `libc.locale` | `<locale.h>` | 25 |
| `libc.sys.epoll` | `<sys/epoll.h>` | 9 |
| `libc.search` | `<search.h>` | 25 |
| `libc.dirent` | `<dirent.h>` | 50 |
| `libc.sys.wait` | `<sys/wait.h>` | 25 |
| `libc.inttypes` | `<inttypes.h>` | 7 |
| `libc.sys.resource` | `<sys/resource.h>` | 17 |
| `libc.network` | `<arpa/inet.h>` byte order and address conversion | 54 |
| `libc.netdb` | `<netdb.h>` name and service lookup | 88 |
| `libc.netif` | `<net/if.h>` interface names and numbers | 17 |
| `libc.regex` | `<regex.h>` POSIX regular expressions | 41 |
| `libc.glob` | `<glob.h>` pathname matching | 24 |
| `libc.grp` | `<grp.h>` the group database | 19 |
| `libc.ttys` | `<ttyent.h>` the ttys database | 13 |
| `libc.iconv` | `<iconv.h>` character encoding conversion | 4 |
| `libc.ifaddrs` | `<ifaddrs.h>` network interfaces | 16 |
| `libc.langinfo` | `<langinfo.h>` strings the locale decides | 64 |
| `libc.fnmatch` | `<fnmatch.h>` matching a single name | 7 |
| `libc.libgen` | `<libgen.h>` cutting a path in two | 3 |
| `libc.gettext` | `<libintl.h>` messages in the language of a locale | 9 |
| `libc.logging` | `<syslog.h>` | 6 |
| `libc.pty` | `<pty.h>` a terminal a program can hold | 4 |
| `libc.fcntl` | `<fcntl.h>` | 73 |
| `libc.getopt` | `<getopt.h>` taking a command line apart | 12 |
| `libc.dlfcn` | `<dlfcn.h>` | 14 |
| `libc.wchar` | `<wchar.h>` | 119 |
| `libc.wordexp` | `<wordexp.h>` shell-style word splitting | 6 |
| `libc.wctype` | `<wctype.h>` | 9 |
- `ecvt_r` and `fcvt_r` write a number out as digits into a room
  the caller owns, alongside where the point stands and the sign.
  Both are GNU words, and Darwin's library has neither.

| `libc.uchar` | `<uchar.h>` the UTF-16 and UTF-32 conversions | 4 |
| `libc.sys.statfs` | `<sys/statfs.h>` the kernel's own account of a file system | 15 |
| `libc.sys.mqueue` | `<mqueue.h>` | 11 |
| `libc.sys.memfd` | `<sys/memfd.h>` a file the kernel holds and nothing names | 4 |
| `libc.sys.xattr` | `<sys/xattr.h>` the words a caller keeps with a file | 12 |
| `libc.sys.statvfs` | `<sys/statvfs.h>` | 15 |
| `libc.sys.select` | `<sys/select.h>` | 9 |
| `libc.sys.shm` | `<sys/shm.h>` shared memory | 7 |
| `libc.sys.sem` | `<sys/sem.h>` counters that wait | 7 |
| `libc.poll` | `<poll.h>` | 14 |
| `libc.setjmp` | `<setjmp.h>` | 2 |
| `libc.execinfo` | `<execinfo.h>` the stack the process is on | 3 |
| `libc.sys.utsname` | `<sys/utsname.h>` | 8 |
| `libc.sys.sendfile` | `<sys/sendfile.h>` | 1 |
| `libc.sys.random` | `<sys/random.h>` | 3 |
| `libc.sys.prctl` | `<sys/prctl.h>` | 19 |
| `libc.sys.auxv` | `<sys/auxv.h>` | 3 |
| `libc.sys.io` | `<sys/io.h>` the ports of the machine | 2 |
| `libc.errno` | `<errno.h>` | 6 |
| `libc.pwd` | `<pwd.h>` | 22 |
| `libc.termios` | `<termios.h>` how a terminal line is set | 59 |
| `libc.tcp` | `<netinet/tcp.h>` the options a connection keeps | 4 |
| `libc.sys.un` | `<sys/un.h>` an address that is a path | 4 |
| `libc.sys.ipc` | `<sys/ipc.h>` keys for System V objects | 9 |
| `libc.sys.msg` | `<sys/msg.h>` message queues | 6 |
| `libc.utmpx` | `<utmpx.h>` who is logged in, and where | 29 |
| `libc.utmp` | `<utmp.h>` the older login records | 18 |
| `libc.fstab` | `<fstab.h>` the file system table | 6 |
| `libc.gnu` | `<gnu/libc-version.h>` the GNU library naming itself | 2 |
| `libc.constant` | C type aliases and constants | — |
| `libc.utils` | String/pointer helpers | — |

## Not started yet

`libc.threads` (`<threads.h>`) is Linux only: Apple never shipped C11
threads, and no Darwin SDK has the header. A header that one platform
does not have has never disqualified a module here — `libc.sys.epoll`,
`libc.uchar` and others are Linux-only on purpose, and say so — and this
one is the same kind of thing, so importing it on Darwin will not link.

It is also the module that waited longest, and the reason was one
argument: `thrd_create` takes a function pointer, and for most of this
package's life nothing here could hand C one. That reading was wrong —
a `def` that captures nothing converts to a `thin` function value, which
is a code address, and `thrd_create` takes it where C takes its
`thrd_start_t` — and once it was wrong, the whole module came with it:
all twenty-five functions, including `call_once` and the thread-local
`destructor`, are bound on the same discovery. `tests/test_threads.mojo`
starts threads, hands a mutex and a condition variable to two of them at
once, and proves a wake that cannot be lost.

What `libc.pthread` owns and `libc.threads` does not is everything POSIX
added on top: attributes, cancellation, process-shared mutexes, barriers
once the other side has them. `threads.h` is the smaller vocabulary, and
a program that wants C11 spellings — or wants to read C11 code — gets it
here over the same libcs.

One call this page used to name alongside the missing module was never
behind that wall: `atexit` has no symbol in glibc, which exports
`__cxa_atexit` and `on_exit` in its place, so on this platform there is
nothing for a binding to link against whatever the callback situation is.

`libc.math` has no `long double` variants — no `fabsl`, no `nexttoward` —
because Mojo has no type to pass: on x86-64 the C type is the 80-bit x87
format. The C23 `fromfp` family is left out for a different reason: glibc
2.35 lets GCC answer it without a declaration and return an integer, while
glibc 2.39's header makes it answer a floating-point number, so one binding
cannot say what it gets on both. `libc.locale` has no `FE_DFL_ENV`, see `fenv_t`.

`libc.sys.epoll`, `libc.sys.prctl`, `libc.sys.sendfile`, `libc.sys.eventfd`, `libc.sys.timerfd`, `libc.sys.memfd`,
`libc.sys.xattr`, `libc.sys.inotify`, `libc.sys.sigqueue`, `libc.sys.timer`, `libc.sys.auxv`,
`libc.sys.uio`,
`libc.threads` and `libc.uchar`
wrap Linux-only
calls; importing them on Darwin will not link. `libc.uchar` is there because
Darwin has no `<uchar.h>` — not in the 10.15 SDK, not in 14.4, and not in
Apple's Libc sources — rather than because one call is missing from it.
`libc.sys.random` holds one of each: `getentropy`, which both platforms
have, and `getrandom`, which answers -1 on Darwin rather than going
missing.

`libc.stdio` covers the `<stdio.h>` entry points that `libc.file` does not
already own; see the note at the top of `src/libc/stdio/syscalls.mojo`.
`libc.complex` models `double complex` and `float complex` as the two-field
structs the ABI actually passes; `long double complex` is left out because
Mojo has no 80-bit type.

## What the suite does not ask

Fifty bindings are not asked anything, and the reason is about the call rather
than about the suite:

- `ioctl` is variadic, and its third argument is the address that nearly every
  request writes its answer through. `external_call` emits a call whose
  arguments are all in registers, and arm64 hands a variadic callee its
  anonymous arguments on the stack instead: what the callee reads is a slot
  nobody wrote. `FIONREAD` through this binding answers 0 on Apple silicon and
  leaves the integer it was asked about untouched. It is the same wall that
  makes the call that opens a file here be openat rather than open.

It is not known to be broken; it is simply not asked.
- `atexit` and `at_quick_exit` are the sayings of the going, and a just-in-time run
  looks their names up in vain: this machine's C library keeps them in what stands
  beside it and links them from there, which a built form asks and this run cannot.
  The going they say -- quick exit, whose name the library does hand over -- is
  asked, and the sayings are in the package on purpose.

The wide putwchar call used to be on this list, on the reading that a fork only hands a
child the stream the suite has already oriented. That was wrong twice over:
the C library exports its standard output as a variable that the dynamic
loader reaches, and reopening that stream starts it over -- unoriented, and
pointed at whatever descriptor 1 holds. A child that points descriptor 1 at
a pipe, reopens, turns the stream wide, and only then makes the wide write
gets a real wide standard output to write to, and the pipe receives what
the call wrote. The reasons on this page are claims, and claims get tested.

1551 bindings are asked something, and the 50 that are not have a reason.
Both numbers are read back out of this page by
`scripts/check-tests.py`, and so is every call named above: the page fails
the run as soon as it says a call is not asked and a test starts asking it.
- `clock_adjtime`, `execl`, `execle`, `execlp`, `gai_cancel`, `gai_error`, `gai_suspend`, `getaddrinfo_a`, `getdate_r`, `gsignal`, `iruserok`, `iruserok_af`, `mount`, `obstack_printf`, `rcmd`, `rcmd_af`, `rexec`, `rexec_af`, `rresvport`, `rresvport_af`, `ruserok`, `ruserok_af`, `setgroups`, `setlogin`, `setsourcefilter`, `settimeofday`, `strfmon`, `strfmon_l`, `umount`, `umount2`, `wprintf`, `wscanf`, `getsourcefilter` -- not asked, for the reasons named in the script

## What the built form asks

`pthread_atfork` registers the three fork handlers and answers 0, and no
test of this suite can ask it: the just-in-time run every test goes
through looks the bare name up and finds nothing, glibc exporting it with
no default version -- `Symbols not found: [ pthread_atfork ]`, the run
dead on the lookup. A binary built out of this source links it, which the
answer beside the suite had been claiming on trust. The claim is a test
now: `tests/test_atfork.mojo` registers three no-op handlers and takes
the 0, and the recipe builds it first and runs the binary -- the one form
the question can be asked in, and the one claim the asking retired.

## What only one platform asks

A test whose calls sit inside a `comptime if` naming one platform asks its
question there and nowhere else, and the count of asked bindings reads the
same text on both platforms -- which is how `putwchar` and `timespec_get`
were bound on both and asked on one without a tripwire to pull. The count
knows which guards the calls sit under now, and a binding whose every call
sits inside one platform's guard is listed with the reason the other
platform is not asked. All ten have the same shape of an answer: the
other platform's C library has no such call.

- `epoll_create`, `gettid`, `prlimit` and `sched_getaffinity` are Linux's
  own -- epoll has no half on Darwin, which answers the same need with
  kqueue, and the thread id, the pid form of the resource limits and the
  scheduler's CPU mask are the Linux kernel's ideas.
- `getauxval` reads the auxiliary vector, which is ELF's, and Darwin's
  loader keeps no such table.
- `get_nprocs` and `secure_getenv` are glibc names; Darwin answers the
  processor question through `sysconf` under different names, and the same
  `getenv` there with no setuid distinction to ask about.
- `thrd_detach`, `thrd_equal` and `tss_create` are C11 threads, which
  Darwin's libSystem does not provide.
- `timerfd_create` is a timer held as a descriptor -- Linux's own family,
- `sched_getcpu` reads which processor the thread runs on, which is the scheduler's own idea; Darwin has no such call to ask, and its pthread calls keep the answer where they keep the rest of the thread's state.
- `clock_getcpuclockid` and `pthread_getcpuclockid` name the clock that counts one
  process's or one thread's own processor time; Darwin's libSystem declares the calls
  and has no symbol for either.
- `pthread_spin_init`, `pthread_spin_destroy`, `pthread_spin_lock`, `pthread_spin_trylock`
  and `pthread_spin_unlock` are the lock whose wait is spun and not slept; Darwin's
  libSystem has no symbols for the spin family.
- `pthread_barrier_init`, `pthread_barrier_wait`, `pthread_barrier_destroy`,
  `pthread_barrierattr_init`, `pthread_barrierattr_destroy`,
  `pthread_barrierattr_getpshared` and `pthread_barrierattr_setpshared`
  are the place where threads wait for one another; Darwin's libSystem
  has no symbols for the barrier family.
- `versionsort` is the comparator that sorts two names by the
  numbers in them; it is a GNU word of `<dirent.h>`, and Darwin's
  library has no symbol for it.
- `pthread_condattr_getclock` and `pthread_condattr_setclock`
  choose which clock a condition variable counts time by; Darwin's
  libSystem declares neither and has no symbol for either.
- `pthread_rwlock_timedrdlock` and `pthread_rwlock_timedwrlock`
  take a read-write lock or give up at a moment; Darwin's
  libSystem has no symbols for either.
- `pthread_mutex_timedlock` and `pthread_mutex_clocklock` take a
  mutex or give up at a moment, on the clock named where one is;
  Darwin's libSystem declares neither and has no symbol for
  either.
- `pthread_cond_clockwait` and `sem_clockwait` wait on a
  condition variable or a semaphore until a moment on the clock
  named; Darwin's libSystem has no symbol for either.
- `pthread_mutexattr_getrobust`, `pthread_mutexattr_setrobust`
  and `pthread_mutex_consistent` read, choose and repair a
  mutex whose owner ended while holding it; Darwin's libSystem
  declares no robust mutex calls and has no symbol for any.
- `pthread_tryjoin_np`, `pthread_timedjoin_np` and
  `pthread_clockjoin_np` join a thread only once it has
  ended or give up at a moment, on the clock named where one
  is; Darwin's libSystem has no symbols for any of them.
- `pthread_rwlock_clockrdlock` and `pthread_rwlock_clockwrlock`
  take a read-write lock or give up at a moment on the clock
  named; Darwin's libSystem has no symbols for either.
- `pthread_rwlockattr_getkind_np` and
  `pthread_rwlockattr_setkind_np` read and choose what a
  read-write lock prefers where readers and a writer both
  wait; Darwin's libSystem has no symbols for either.
- `pthread_getaffinity_np`, `pthread_setaffinity_np`,
  `pthread_attr_getaffinity_np` and
  `pthread_attr_setaffinity_np` read and choose the
  processors a thread may run on; Darwin's libSystem declares
  no affinity calls and has no symbol for any of them.
- `pthread_getattr_np` fills attributes from an already running
  thread, and `pthread_attr_getsigmask_np` /
  `pthread_attr_setsigmask_np` read and choose the signal mask
  a thread made from attributes begins with; Darwin's libSystem
  has no symbols for any of them.
- `pthread_getattr_default_np` and
  `pthread_setattr_default_np` read and replace the default
  attributes used by `pthread_create`; Darwin's libSystem has
  no symbols for either.
- `pthread_setschedprio` sets one thread's scheduling priority
  without naming a policy, and `pthread_sigqueue` queues a
  signal and an eight-byte value to one thread; Darwin's
  libSystem has no symbols for either.
- `posix_spawnattr_getschedpolicy`,
  `posix_spawnattr_setschedpolicy`,
  `posix_spawnattr_getschedparam` and
  `posix_spawnattr_setschedparam` read and choose the scheduling of
  a spawned process; Darwin's <spawn.h> puts them behind `#if 0`
  and libSystem has no symbol for any of them.
- `pthread_setname_np` is the naming again of one thread by the name it is given; Darwin's
  libSystem has a call of the same name that takes only the name -- the naming of the
  thread that asks and no other -- so the thread-taking one is asked where the kernel
  takes the thread as well, and `pthread_getname_np`, which Darwin has, is asked
  on both.
- `malloc_usable_size` is the length one allocation is good for, which is the allocator's own
  word and not a promise -- what one allocator keeps is not what another keeps, and a
  caller that writes the whole of the answer is a caller whose asking is not portable;
  Darwin's libSystem keeps the same word under another name (`malloc_size`), so the
  asking is had where the C library has it.
- `getresuid` and `getresgid` write the three numbers of the user and of the group -- the
  one the process was born with, the one its permissions are read by, and the one it was
  and could be again -- and the third is the kernel's own keeping; Darwin's libSystem has
  no such call to ask.
- `group_member` says whether a group id is among the ones the process was let in by --
  the ones the kernel gave it at the beginning, not what the database says of the user;
  the saying is what a checking of permissions asks before the kernel does. The saying
  is the kernel's own keeping; Darwin's library has no call that says it.
- `setresuid` and `setresgid` say the three numbers again -- each to what the caller says,
  the word for leave what is there being the biggest number there is, and a number the
  process is not being refused with `EPERM`; Darwin's libSystem has no such call
  to say.
- `personality` is the word of how the kernel presents itself to what the process does -- the
  asking of the biggest number there is says what it is and leaves it, and the saying of
  another word says back the one it replaced; Darwin's libSystem has no such call
  to ask.
- `ioperm` and `iopl` are the word for the ports of the machine, for some of them and for all of
  them at once -- the asking to have the ports is refused with `EPERM` to a process that is
  not allowed to ask, and the asking to give up what it never had is answered with nothing
  done; Darwin's libSystem has no such call to say.
- `atexit` and `at_quick_exit` say what the process is to do when it goes, the one when it
  exits the way an exit is and the other when it goes the quick way, the functions said
  later being called earlier, and `quick_exit` goes the quick way -- the two sayings kept
  apart, a function said to the one not being called by the other. The two sayings are
  asked by no line of this suite: their names are what this machine's C library does not
  hand a just-in-time run to look up.
- `setdomainname` is the saying again of the name of the network domain the machine stands in --
  the NIS domain and not the hostname; a process that is not allowed to say it is refused
  with `EPERM` whatever the name it says, and Darwin's libSystem has no such call
  to say.
- `ptsname_r` says the name of the far end of a pseudo-terminal in the room the caller
  gives rather than where the library keeps it -- the room-given form a thread's own
  asking cannot have another thread's asking overwrite, a room too narrow refused
  with `ERANGE` and the writing all or nothing; Darwin's libSystem has no such
  call to say.
- `twalk_r` is the walk that brings the asker's own word along -- the same
  depth-first passing as `twalk`, every node with children handed over three
  times and a leaf once, with a room the asking itself says handed with every
  node, so a thread's own walk cannot have another thread's walk handing over
  into the same place; Darwin's libSystem has no such call to say.
- `tdestroy` takes the tree apart, every node handed over to the saying the
  asker brings -- the member, which is the key the node points at, coming
  back for the asker to put away -- and the tree that holds nothing coming
  apart without a single handing-over; Darwin's libSystem has no such call
  to say.
- `qsort_r` is the sorting that brings the asker's own word along -- the same
  in-place ordering `qsort` does, with the room the asking itself said handed
  to the comparator as a third argument, so a thread's own sorting cannot have
  another thread's sorting reading the same place; glibc's own word, and
  Darwin's libSystem says another word with the sayings in the other order.
- `malloc_trim` gives the free bytes at the top of what the allocator keeps back
  to the machine, keeping a slack the asking names, and says whether anything
  was given back; `malloc_stats` says how many bytes of the machine's own the
  allocator keeps and how many are in use, into the errors channel, which is
  the channel a caller can point at another room for; and `malloc_info` says
  the whole of what the allocator keeps in the XML saying the machine's own
  tools read, into the stream the caller opens. All three are glibc's own
  words; Darwin's libSystem has no such call to say.
- `canonicalize_file_name` is the canonical saying of a path, the way
  `realpath` says it with a room the caller gives, kept in a room of its own
  that the caller puts away with `free` -- a symlink and a `.` on the way
  said as what they really are, and a place that is not there refused with
  nothing coming back and `errno` saying why; glibc's own word, and Darwin's
  libSystem has no such call to say.
- `sync_file_range` is the seeing-to of the middle of a file's bytes -- wait
  for the writing already asked for, ask for the writing, and wait for the
  writing this asking made, all three together being what `fdatasync` does
  of the middle of a file without the metadata a caller may not be waiting
  for; Linux's own word, and Darwin has no call that takes it.
- `execveat` is what `execve` does of a path, said by way of a directory
  descriptor -- the saying looked for in the directory `fd` opens, or, with
  `AT_EMPTY_PATH` and an empty saying, in the very file `fd` itself opens;
  Linux's own word, and Darwin has no call that takes it.
- `fsetxattr`, `fgetxattr`, `flistxattr` and `fremovexattr` are the words a
  caller keeps with a file, under names of the caller's own -- a word kept,
  taken back the same, counted, read by its size alone, and let go, after
  which asking for it is refused the way it would be if it had never been
  kept. All four are Linux's own words; Darwin answers different words with
  the sayings in the other order.
- The path sayings of the same -- `setxattr`, `getxattr`, `listxattr` and
  `removexattr`, each by way of a path whose symlinks are followed, and
  `lsetxattr`, `lgetxattr`, `llistxattr` and `lremovexattr`, each by way of
  a path whose symlinks are not. The kernel keeps none of the caller's kind
  on a link itself, so the sayings that ask the link answer with nothing
  and `errno` saying why.
- `fexecve` is what `execve` does of a path, said by way of the very file
  itself, with no path at all -- the program is the file `fd` opens, which
  is the way a program that cannot trust the directories on the way says
  itself. What the asking of one that works says is the same as `execveat`
  with `AT_EMPTY_PATH` and an empty saying, spelled without the word that
  carries it; Linux links it from what a just-in-time run looks words up
  in, and Darwin's libSystem keeps no such symbol to look up.
- `getpt` is a pseudo-terminal master, given out with no saying at all --
  what `posix_openpt` does of the flag word, said without one, the kernel
  taking the flags it likes and leaving the caller with what it gives: a
  descriptor that does not close itself when a program is said. The word
  is GNU's own, and Darwin has no call that says it.
- `execvpe` is what `execvp` does of a file said with no path, looked for
  in the directories the PATH keeps, said with the caller's own room of
  names -- the program the file becomes is told what the caller says, not
  what the shell around it keeps. The word is GNU's own, and Darwin has
  no call that says it.
- `name_to_handle_at` and `open_by_handle_at` are a handle said of a file,
  kept by the filesystem itself -- not a saying the caller makes, but the
  filesystem's own name of the file, as long as the filesystem says; a
  room too small is refused with the size said where the answer will fit,
  and the file said back by the handle alone is the cap the kernel keeps
  for the privileged. Both are Linux's own words, and Darwin has no call
  that takes either.
- `syncfs` is what `sync` does of every file at once, said of one -- the
  writing the file `fd` opens waits for is waited for, all of it, the
  whole mount the file lives on. The word is GNU's own, and Darwin has
  no call that says it.
- `strverscmp` is what `strcmp` does of letters, said of the numbers
  inside: a run of digits is said as the number it is, not as the
  letters it is made of, so that versions sort the way versions do. What
  a difference is made of is not said -- only which side of zero it
  falls on. The word is GNU's own, and Darwin has no call that says it.
- `setfsuid` and `setfsgid` say who the file-keeping is said as -- the
  user and the group the kernel checks a file's keeping against when a
  file is opened, kept beside the asking's own. Said with nothing -- a
  -1 -- they only say who it is; said with who it already is, the
  answer is who it was. Nothing they refuse is said as a refusal.
  Both words are GNU's own, and Darwin has no call that says either.
- `chroot` is where / begins, said again -- the directory the saying
  says becomes the asking's own root, and everything said after is
  looked for under it, whatever stands above being no longer part of
  the view. What the asking has open stays open, which is what a jail
  is careful about. Both platforms say it.
- `sethostname` is who the machine says it is, said again -- the name
  the asking of a host comes back with is what the saying makes it.
  Who may say it is the kernel's own keeping; a caller without it is
  refused with `errno` saying so, and the name is what it was. Both
  platforms say it.
- `get_current_dir_name` is what the asking's own room of names is said
  as now -- the way `getcwd` says it, with the room made for the saying
  and handed back, which is the asking's to take back with `free`. The
  word is GNU's own, and Darwin has no call that says it.
- `sigset` is what standing before the saying was, coming back as the
  answer: the action said for a signal is what the saying makes it, and
  the answer is the action that was there. Said again, the answer is
  what the last saying left. The word is System V's own, and Darwin has
  no call that says it.
- `getdents64` is what a directory keeps, read raw: the room the asking
  gives is filled with the saying the directory keeps itself, entry after
  entry, each with the length that takes the asking to the next -- which
  the asking walks and proves comes out even. The word is Linux's own,
  and Darwin has no call that says it.
- `dysize` is how many days the saying of a year keeps: three hundred and
  sixty-six where the year is said long, three hundred and sixty-five
  where it is not -- the four-year saying, the hundred refusing, the four
  hundred taking back. The word is GNU's own, and Darwin has no call
  that says it.
- `ftw` and `nftw` are the tree, walked: for each thing the walking stands
  on, the saying the asking gave is said with the name, the file's own
  keeping, and the kind -- `nftw` adding where the walk stood and how
  deep, which is what the asking of a tree wants when the asking has to
  know where it is. What the saying answers is what the walk brings
  back. The newer word is the one to say now; both are POSIX's own, and
  Darwin has no call that says either.
- `siggetmask` is what stands between the asking and the saying, as a
  word: the blocked set said in the one machine word the old sayings
  trade in, with one bit for each signal. `sigprocmask` is what to say
  now; this is the word the old sayings keep saying.
- `sysv_signal` is what standing before the saying was, comes back as the
  answer, the round `signal` walks, walked with the saying System V keeps:
  a signal that comes in while its saying runs sets the saying back to
  what stood before it. The word is GNU's own saying of System V's
  saying, and Darwin has no call that says it.
- `ftw64` and `nftw64` are the same walks `ftw` and `nftw` walk, said
  with the file's own keeping as the word the wide room says it in, which
  on this platform is the word the tree's own keeping says. The words are
  GNU's own, and Darwin has no call that says either.
- `ulimit` is what the asking says a name it says may keep, as a count:
  the largest word a file may be said in, asked with the command that asks
  and changed with the command that says the new count, the answer being
  what the count is either way. `setrlimit` is what to say now; this is
  the older word, which says of one kind only. The word is POSIX's own,
  and Darwin has no call that says it.
- `vhangup` is the terminal, hung up: the asking that holds the talking
  place says to every holder but itself that the line is gone, and what
  may say it is the tree's own keeping. The word is Linux's own, and
  Darwin has no call that says it.
- `getrlimit64` and `setrlimit64` are the room between, said with the two
  counts it holds, said in the wide word, which on this platform says it
  in the same room either way. The words are GNU's own, and Darwin has no
  call that says either.
- `fdatasync` is what the saying of a file wrote, said down as far as the
  data: the words the saying said are down on the disk, and the saying of
  where the file is said to stand waits, where `fsync` says both.
- `swapon` and `swapoff` are the places the machine swaps to: what the
  asking names joins the places the kernel keeps pages it does not hold in
  memory, and stops being one again when the word is said the other way.
  The words are Linux's own, and Darwin has no call that says either.
- `acct` is the account the machine keeps of itself: what every saying on
  the machine ran is laid in the file the asking names, and a null name says
  the account stops being kept. The word the kernel only says for the keeper
  of the machine.
- `clearenv` is the table the sayings read their names from: what the asking
  inherited, every name of it taken away, so nothing is said again -- and
  what the saying says next goes back in by `setenv`.
- `cuserid` is who is at the line, said the way the old sayings say it: the
  name of the one the asking runs as, said into the room the asking brings.
  The word is the saying's keeping; Darwin's library has no call that says
  it, and `getlogin` is what to say.
- `eaccess` is what the asking may do, asked again of what it may do rather
  than what the one behind it may: the permission bits are read the same way,
  but against what the asking runs as.
- `euidaccess` asks the same thing of the effective user, and Darwin has no
  such symbol: the asking is made only where the symbol is there.
- `argz_create_sep`, `argz_count` and `argz_stringify` are GNU words of
  `<argz.h>`, and Darwin's library has no symbols for them.
- `argz_create` and `argz_extract` are GNU words of `<argz.h>`,
  and Darwin's library has no symbols for either.
- `argz_add`, `argz_append` and `argz_next` are GNU words of
  `<argz.h>`, and Darwin's library has no symbols for them.
- `argz_add_sep` is a GNU word of `<argz.h>`, and Darwin's
  library has no symbol for it.
- `argz_delete`, `argz_insert` and `argz_replace` are GNU words
  of `<argz.h>`, and Darwin's library has no symbols for them.
- `envz_entry` and `envz_get` are GNU words of `<envz.h>`,
  and Darwin's library has no symbols for either.
- `envz_add` and `envz_remove` are GNU words of `<envz.h>`,
  and Darwin's library has no symbols for either.
- `envz_merge` and `envz_strip` are GNU words of `<envz.h>`,
  and Darwin's library has no symbols for either.
- `ecvt_r` and `fcvt_r` are GNU words of `<stdlib.h>`, and Darwin's
  library has no symbols for either.
- `dlmopen` is a GNU word of `<dlfcn.h>`, and Darwin's library
  has no symbol for it.
- `dladdr1` is a GNU word of `<dlfcn.h>`, and Darwin's library
  has no symbol for it.
- `dlinfo` is a GNU word of `<dlfcn.h>`, and Darwin's library
  has no symbol for it.
- `glob_pattern_p` is a GNU word of `<glob.h>`, and Darwin's
  library has no symbol for it.
- `gettext`, `dgettext`, `ngettext`, `textdomain` and
  `bindtextdomain` are GNU words of `<libintl.h>`, and
  Darwin's library has no symbols for them.
- `dcgettext`, `dngettext`, `dcngettext` and
  `bind_textdomain_codeset` are GNU words of `<libintl.h>`,
  and Darwin's library has no symbols for them.
- `explicit_bzero` is the word `bzero` says, said again where the saying will not
  be taken back: the room is said to nothing, and the saying stands even when
  nothing reads the room again.
- `posix_fallocate` is the room of a file kept: the bytes between the offset and
  the length are made the file's own. Unlike most of the sayings, this one does
  not say why by `errno` -- the number it returns is the saying itself.
- `fallocate` is the word `posix_fallocate` says, said again with a word of how:
  the mode says whether the file reads as the room it keeps. The word is the
  kernel's own; Darwin's library has no call that says it.
- `memalign` is the word `malloc` says, said again of where the room begins: it
  begins at an address the alignment divides, and what the word gives is given
  back by `free`, as `malloc`'s is. The word is the saying's keeping; Darwin's
  library has no call that says it.
- `mallopt` is the word said to the keeper of rooms: which word of the keeping
  to change, said as the number the keeper knows it by, and what it is to say
  from now on. The word is the keeper's own; Darwin's library has no call that
  says it.
- `memfrob` is a room of bytes said to its other: every byte is answered with
  what forty-two says the other of it is, and the word said again answers what
  it was. The word is GNU's own; Darwin's library has no call that says it.
- `strfry` is a saying said in the order chance gives it: the same letters in
  the same count, whatever order they are said in. The word is GNU's own;
  Darwin's library has no call that says it.
- `rawmemchr` is the word `memchr` says, said without the word of how far: the
  byte is trusted to be there, and the looking goes until it is found. The word
  is GNU's own; Darwin's library has no call that says it.
- `fmtmsg` is a saying of trouble, said the way the saying says trouble: who it
  comes from, how bad it is, what it says, what it is called, and what to do
  about it. The word is the saying's own; Darwin's library has no call that says
  it.
- `sigorset`, `sigandset` and `sigisemptyset` say what two rooms of signals say
  together -- one of what is in either, one of what is in both -- and whether a
  room says nothing at all. The words are GNU's own; Darwin's library has no
  calls that say them.
- `strchrnul` is the word `strchr` says, said so that it never comes back with
  nothing: where the byte is not there, the word that ends the saying is what
  is answered, and the asking need not ask again. The word is GNU's own;
  Darwin's library has no call that says it.
- `finite` and `finitef` answer whether a number can be counted -- not the one
  without end, and not the one that is no number at all. The words come before
  the wider one that the standard says; where they are not had, the saying is
  said by the asking itself.
- `fcloseall` closes the doors the asking has opened and lets the rooms say what
  was held in them before the doors shut. The word is GNU's own; Darwin's
  library has no call that says it.
- `fpurge` empties a room without saying what was held in it: what was buffered
  and not yet said is dropped. The word is had on both, said by GNU with two
  underscores and by Darwin under its own name.
- `psiginfo` writes what a signal *said* happened, under a line of the caller's
  own: not what the signal's number means, which `psignal` writes, but what the
  information the signal carried says.
- `fts_open` and `fts_close` start a walk of a directory and end it.
  The stream is opaque: the caller owns it, and says when the walk
  is over.
- `setutent` and `endutent` open and close the walk of the older
  login records, in `<utmp.h>`. Darwin has no such call: its login
  walk begins and ends with `setutxent` and `endutxent`, which
  are the words of `<utmpx.h>`.
- `strerror_l` says an `errno` in the language of a locale object.
  Darwin's library has no such symbol, so where it is the library
  the asking is answered with nothing.

- `sigabbrev_np` and `sigdescr_np` say what a signal is called
  and what it means: the short name the headers spell, and the
  words a person reads. Both are GNU words, and a number that
  names no signal is answered with nothing.

- `gnu_dev_major`, `gnu_dev_minor` and `gnu_dev_makedev` take a
  device number apart into the two numbers inside it and pack
  them back together. All three are GNU words behind the macros
  of `<sys/sysmacros.h>`, and Darwin's library has none of them.
- `euidaccess` asks the same question as `access`, but against the
  effective user rather than the real one. Darwin has no such
  symbol, so the asking is made only where the symbol is there.
- `argz_create_sep`, `argz_count` and `argz_stringify` make a room
  of strings laid end to end out of a string with a separator
  in it, count what is in one, and put the separators back.
  All three are GNU words, and Darwin's library has none.
- `argz_create` lays an array of strings end to end in a room the
  library makes, and `argz_extract` writes a pointer to each one
  back into an array the caller owns. Both are GNU words, and
  Darwin's library has neither.
- `argz_add` puts a string at the end of a room, `argz_append`
  puts a whole room there, and `argz_next` walks what is in one.
  All three are GNU words, and Darwin's library has none.
- `argz_add_sep` cuts a string at a separator and puts every
  piece at the end of a room. It is a GNU word, and Darwin's
  library has no symbol for it.
- `argz_delete` takes a string out of a room, `argz_insert`
  puts one in at a chosen place, and `argz_replace` puts one
  string in the place of another. All three are GNU words, and
  Darwin's library has none.
- `glob_pattern_p` says whether a pattern holds a character
  that makes `glob` match more than one name; a backslash
  counts only when quoting is asked for. It is a GNU word,
  and Darwin's library has no symbol for it.
- `dladdr1` says what an address is in, as `dladdr` does, and
  can hand back more through a room the caller gives it when
  the flags ask. It is a GNU word, and Darwin's library has
  no symbol for it.
- `dlinfo` says something about an object that was opened,
  such as which namespace it stands in. It is a GNU word,
  and Darwin's library has no symbol for it.
- `gettext` and `dgettext` find a message in the current or a
  named domain, `ngettext` chooses one for one or many,
  `textdomain` sets the standing domain and `bindtextdomain`
  says where its catalogues are looked for. All are GNU words;
  Darwin's library has none of them.
- `dcgettext`, `dngettext` and `dcngettext` ask in a named
  domain and category, choosing a message for one or for
  many; `bind_textdomain_codeset` names the encoding a
  domain's messages are handed back in. All are GNU words;
  Darwin's library has none of them.
- `envz_entry` and `envz_get` find a name in a room of
  `NAME=value` strings, and the value inside its entry.
  Both are GNU words; Darwin's library has neither.
- `envz_add` puts a name and its value into such a room, taking
  out an entry of the same name first; `envz_remove` takes one
  out. Both are GNU words, and Darwin's library has neither.
- `envz_merge` puts every entry of another such room into one,
  and `envz_strip` takes out the entries that hold no value.
  Both are GNU words, and Darwin's library has neither.
- `swprintf` writes wide text into a room the caller owns, said the
  way `snprintf` says narrow text. It is a variadic call, and Mojo
  cannot pass a variadic argument, so only the format is handed
  over: a format with nothing to convert writes the text as it
  stands, and anything with a `%` in it is not asked.
- `asprintf` writes text into a room the library makes and hands
  that room back through a pointer to a pointer. It is a GNU
  variadic call, and only the format is handed over; the caller
  gives the room back with `free`.

- `gnu_get_libc_version` and `gnu_get_libc_release` say which
  version of the GNU C library the program is linked against,
  and whether that version is a released one. Both are GNU
  words, and neither takes an argument.

- `setfsent` and `endfsent` open and close the walk of the
  machine's file system table, in `<fstab.h>`. The opening
  answers 1 when the table was opened and 0 when it was not.

- `strerror_l` says what an `errno` number means in the language
  of a locale handed to it, where `strerror` says it in the one
  language the library has. Darwin's library has no symbol for it,
  so the asking is made where the symbol is there.

- `sincos` writes the sine and the cosine of an angle at one asking,
  through the two pointers given. It is a GNU word, and Darwin's
  library has no symbol behind it.

- `strerror_r` says what an `errno` number means with a room the
  caller owns: the answer is a pointer to the words, which is the
  GNU library's answer. Darwin answers the name with the XSI word,
  which returns a number, so the asking is made only where the
  pointer is the answer.

- **`libc.math` gains 24 C23 floating-point words** (twelve doubles and
  twelve floats), all of them glibc's own where Darwin's libSystem has
  no such symbols:

  - `exp10`, `exp10f`, `roundeven`, `roundevenf`, `nextup`, `nextupf`, `nextdown`, `nextdownf` -- the C23 exponentials, even rounding and neighbour steps
  
  - `fmaxmag`, `fmaxmagf`, `fminmag`, `fminmagf` -- the C23 choice of the number with the greater or smaller magnitude
  
  - `canonicalize`, `canonicalizef`, `getpayload`, `getpayloadf` -- the C23 canonical form and the reading of a NaN's payload
  
  - `setpayload`, `setpayloadf`, `setpayloadsig`, `setpayloadsigf` -- the C23 writing of quiet and signalling NaNs with a payload
  
  - `totalorder`, `totalorderf`, `totalordermag`, `totalordermagf` -- the C23 total ordering of numbers and of their magnitudes

- `readahead` tells the system to bring a file's pages in before
  an asking needs them: a hint answered with zero, while a number
  that names no file is refused. It is Linux's own word.

- `dlvsym` looks up a symbol at a version the loaded object names,
  rather than the default one `dlsym` answers with; a version the
  object does not carry answers nothing. It is a GNU word.

- `fegetmode` and `fesetmode` save and put back the floating-point
  control modes in a `femode_t`, leaving the raised exception flags
  alone; `fesetexcept` raises a flag without an operation and without
  tripping an enabled trap, and `fetestexceptflag` tests the flags
  saved earlier by `fegetexceptflag`. `femode_t` carries the control
  modes alone, and all four are glibc's C23 words, which Darwin's
  library does not provide.

- `initgroups` sets the groups a process answers to, taking those of a
  named user along with the one the asking gives; naming a user nothing
  knows, or lacking the privilege, is refused.

- `posix_fadvise` says how a file will be read -- one piece after
  another, at random, all of it soon, or not again -- and the six
  `POSIX_FADV_*` numbers it is said with; the answer is zero when the
  saying was taken.

- `getpwent_r` walks the password database into room the caller gives it,
  the way `getpwnam_r` and `getpwuid_r` look one user up there; a room too
  small is refused with `ERANGE`. This walk is glibc's own.

- the `ttys` module, `<ttyent.h>`: `setttyent` opens the ttys database,
  `getttyent` walks it, `endttyent` ends the walk and `getttynam` asks it
  for a name; a machine that keeps no ttys file answers the walk with
  nothing and the closing even so. Darwin keeps two more members in the
  row than glibc does, and starts a fresh walk when asked after the close.

- `ether_hostton` and `ether_ntohost` ask the ethers file for the card a
  name stands for and for the name a card is called by; a name, and an
  address, the file says nothing of are refused.

- `scandirat` reads a whole directory at a number the asking names rather
  than at the one the process stands at: an absolute path is read as such,
  and a name that is not needs the number. glibc's own.

- `getgrouplist` reads the list of the groups a user is one of, the one the
  asking names put first whether the file said so or not; a room that is not
  enough is refused, with what is wanted said where the room was.

- `setpgrp` makes this one its own: the asking leaves the group it was put in
  and leads the one that carries its number.

- `mkostemps` is `mkstemps` with a way to say more about the descriptor: what
  the open is to carry, said with the same flags `open` says them with, the
  suffix left as it was.

- `ether_line` reads one of the sayings the ethers file keeps -- what a card
  answers by, and the name the file calls it by -- and puts what it read
  where the asking points. A line that says nothing of either is refused.

- `memrchr` looks for a byte the way `memchr` looks, and looks from the far
  end: what it hands back is the last of what was asked for, not the first.
  The word is GNU's own.

- `re_comp` and `re_exec` keep what is to be matched and ask after it: the
  keeping is of the last pattern read, the asking of what was kept, and a
  pattern that cannot be read is answered with the saying of why.

- `unshare` and `setns`, with the `CLONE_FILES` and `CLONE_FS` flags that say
  what to keep apart: the tables, the files and the desks the asking keeps
  with the others, kept apart so what this one does from here is not what
  the others see. The words are Linux's own.

- `on_exit` says what the process is to do when it goes, and what to say then:
  the function said here is called with the number the process goes with and
  with what was said beside the saying. The word is GNU's own.

- `ether_aton` and `ether_ntoa` read and say what a card answers by: the six
  bytes between the colons, read in and said out again, each keeping its own
  answer while the word is asked. A name that cannot be read is answered
  with nothing.

- `daemon` cuts a process loose from the asking that started it: the asking
  goes away, and the one that goes on has a session of its own, at the desk
  and with the streams the asking says.

- `getdirentries` fills a room with what a directory holds, entry after entry,
  each saying how long it is, and where the next reading starts. A directory
  read to the end says nothing the second time.

- `mkfifoat` makes a pipe named the way `openat` names: relative to the
  directory the number says, or, when the number says nowhere in particular,
  relative to where the asking stands. A bad directory number refuses the
  name.

- `aio_init` says how many hands the library may keep for its asynchronous
  asks, said once before any of them is handed over. What it tunes is the
  library's own to keep, so the word says nothing back.

- `getdate` turns what a person wrote into a time: the template named by
  `DATEMSK` says what a date looks like, and the first line of it that the
  string fits is the one that reads it. A string that fits no line at all is
  read by nothing.

- `addseverity` gives a saying of trouble a way of saying how bad it is of the
  asking's own: a number is given a name, and a saying at that number is said
  under the name. A number that is not a level to be had cannot be named.

- `mq_notify` asks to be told when a queue that stood empty has something to be
  read: a signal, a thread, or nothing, said in a `sigevent`, with nothing
  taking the asking back. An asking is taken back before it is said
  differently.

- `strerrorname_np` and `strerrordesc_np` say what an `errno` value is called
  and what it means: the name the headers spell, and the words a person reads,
  without the number and the bracketing words `strerror` writes around it. A
  number that is not one is called and described by nothing.
- `creat64` is the asking `creat` says, said in the wide word: the file the
  asking names is laid down for writing. The word is GNU's own; Darwin's
  library has no call that says it, and `creat` is what to say.
- `gtty` and `stty` are how a terminal line is set, said the way the old
  sayings say it: the room the two old sayings of the line trade in, read
  out of the line the asking names and said back to it. This machine's
  word keeps the sayings and never answers them; `tcgetattr` and
  `tcsetattr` are what to say now.
- `sethostid` is what the asking says it is, as a number, said again:
  the saying is written where the asking of it later reads, and who may
  say it is the tree's own keeping. Said back where it was, the number
  is what it was either way. The word is Linux's own, and Darwin has no
  call that says it.
- `pipe2` is a pipe made with its flag word applied as it is
  made -- close-on-exec and non-blocking set before the
  descriptors exist to be raced for, which is the kernel's own
  speedup of what a caller sets with `fcntl` afterwards, and
  Darwin has no call that takes the word.
  of which eventfd's counter is the other half, and Darwin answers the same
  need with kqueue, which is a different call with different answers.

Linux asks 401 bindings that Darwin passes over, and Darwin 0 that Linux
passes over. Both numbers are read back out of this page too, and so is
every call named here: the page fails the run when a binding goes
one-platform without a reason, and when one of these starts being asked
without a guard, which is the list being paid.

- `fmaximum`, `fmaximum_mag`, `fmaximum_mag_num`, `fmaximum_mag_numf`, `fmaximum_magf`, `fmaximum_num`, `fmaximum_numf`, `fmaximumf`, `fminimum`, `fminimum_mag`, `fminimum_mag_num`, `fminimum_mag_numf`, `fminimum_magf`, `fminimum_num`, `fminimum_numf`, `fminimumf`, `j0f`, `j1f`, `jnf`, `sincosf`, `y0f`, `y1f`, `ynf` -- the math words asked under a Linux guard only
- `pkey_alloc`, `pkey_free`, `pkey_mprotect` -- the pkey words asked under a Linux guard only
- `fflush_unlocked`, `fgetc_unlocked`, `fgets_unlocked`, `fopencookie`, `fputc_unlocked`, `fputs_unlocked`, `fread_unlocked`, `fwrite_unlocked`, `getwchar_unlocked`, `putwchar_unlocked`, `tmpnam_r` -- the stdio words asked under a Linux guard only
- `bindresvport`, `inet6_opt_append`, `inet6_opt_find`, `inet6_opt_finish`, `inet6_opt_get_val`, `inet6_opt_init`, `inet6_opt_next`, `inet6_opt_set_val`, `inet6_option_space`, `inet6_rth_add`, `inet6_rth_getaddr`, `inet6_rth_init`, `inet6_rth_reverse`, `inet6_rth_segments`, `inet6_rth_space` -- the inet6 words asked under a Linux guard only
- `ether_aton_r`, `ether_ntoa_r`, `isfdtype` -- the glibc netif and descriptor words asked under a Linux guard only
- `fts64_children`, `fts64_close`, `fts64_open`, `fts64_read`, `fts64_set`, `fts_children`, `fts_read`, `fts_set` -- the fts words asked under a Linux guard only
- `drand48_r`, `erand48_r`, `hcreate_r`, `hdestroy_r`, `hsearch_r`, `initstate_r`, `jrand48_r`, `lcong48_r`, `lrand48_r`, `mrand48_r`, `nrand48_r`, `random_r`, `seed48_r`, `setstate_r`, `srand48_r`, `srandom_r` -- the random words asked under a Linux guard only
- `getutent`, `getutent_r`, `getutid`, `getutid_r`, `getutline`, `getutline_r`, `getutmp`, `getutmpx`, `utmpname` -- the utmp words asked under a Linux guard only
- `fgetgrent`, `fgetgrent_r`, `fgetpwent`, `fgetpwent_r`, `getgrent_r`, `gethostbyname2_r`, `gethostbyname_r`, `gethostent_r`, `getnetbyaddr_r`, `getnetbyname_r`, `getnetent_r`, `getnetgrent_r`, `getprotobyname_r`, `getprotobynumber_r`, `getprotoent_r`, `getrpcbyname_r`, `getrpcbynumber_r`, `getrpcent_r`, `getservbyname_r`, `getservbyport_r`, `getservent_r`, `putgrent`, `putpwent` -- the db words asked under a Linux guard only
- `re_compile_fastmap`, `re_compile_pattern`, `re_match`, `re_match_2`, `re_search`, `re_search_2`, `re_set_registers`, `re_set_syntax` -- the regex words asked under a Linux guard only

- `getpass` reads a password from the controlling terminal or standard input,
  which would steal the input the suite's own child-process tests expect.
- `inet6_option_init`, `inet6_option_append`, `inet6_option_next`,
  `inet6_option_find` and `inet6_option_alloc` are glibc's obsolete option
  words: they never fill in the control-message pointer, so asking them
  anything ends in a fault.
- `pkey_get` and `pkey_set` use protection-key instructions that are absent
  on some processors, where asking ends the process with an illegal instruction.
- `login`, `logout`, `logwtmp`, `pututline`, `updwtmp` and `updwtmpx` write
  to the system login-record database, which a test must not touch.
- `_exit`, `drem`, `dremf`, `fadd`, `fast_tolower`, `fast_toupper`, `fdiv`, `ffma`, `fmul`, `fsqrt`, `fsub`, `futimesat`, `getfsent`, `getfsfile`, `getfsspec`, `gethostbyaddr_r`, `getpw`, `gnu_basename`, `isctype`, `isinf`, `isinff`, `isnan`, `isnanf`, `lchmod`, `llogb`, `llogbf`, `posix_spawn_file_actions_addchdir_np`, `posix_spawn_file_actions_addclosefrom_np`, `posix_spawn_file_actions_addfchdir_np`, `posix_spawn_file_actions_addtcsetpgrp_np`, `profil`, `pvalloc`, `readdir64_r`, `revoke`, `scalb`, `scalbf`, `significand`, `significandf`, `sigstack`, `ssignal`, `strfromd`, `strfromf`, `tgkill`, `timespec_getres`, `ufromfpxf` -- the remnant words asked under a Linux guard only

