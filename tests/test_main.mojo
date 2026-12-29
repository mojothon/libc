"""Test runner for the `libc` package.

Run every suite with:

    mojo run -I src -I tests tests/test_main.mojo

or simply `pixi run test`.
"""
from test_aio import main as run_aio
from test_argz import main as run_argz
from test_envz import main as run_envz
from test_complex import main as run_complex
from test_inotify import main as run_inotify
from test_import_all import main as run_import_all
from test_constant import main as run_constant
from test_ctype import main as run_ctype
from test_dirent import main as run_dirent
from test_fcntl import main as run_fcntl
from test_file import main as run_file
from test_mman import main as run_mman
from test_mutex import main as run_mutex
from test_dlfcn import main as run_dlfcn
from test_sched import main as run_sched
from test_pthread import main as run_pthread
from test_prctl import main as run_prctl
from test_eventfd import main as run_eventfd
from test_epoll import main as run_epoll
from test_limits import main as run_limits
from test_sysinfo import main as run_sysinfo
from test_sysmacros import main as run_sysmacros
from test_uchar import main as run_uchar
from test_socket import main as run_socket
from test_sigqueue import main as run_sigqueue
from test_threads import main as run_threads
from test_timer import main as run_timer
from test_signal import main as run_signal
from test_random import main as run_random
from test_memfd import main as run_memfd
from test_splice import main as run_splice
from test_uio import main as run_uio
from test_setjmp import main as run_setjmp
from test_shm import main as run_shm
from test_wait import main as run_wait
from test_auxv import main as run_auxv
from test_statvfs import main as run_statvfs
from test_mqueue import main as run_mqueue
from test_sync import main as run_sync
from test_logging import main as run_logging
from test_sendfile import main as run_sendfile
from test_errno import main as run_errno
from test_execinfo import main as run_execinfo
from test_fenv import main as run_fenv
from test_float import main as run_float
from test_fnmatch import main as run_fnmatch
from test_glob import main as run_glob
from test_gnu import main as run_gnu
from test_getopt import main as run_getopt
from test_gettext import main as run_gettext
from test_getgrouplist import main as run_getgrouplist
from test_grp import main as run_grp
from test_tcp import main as run_tcp
from test_unix import main as run_unix
from test_termios import main as run_termios
from test_iconv import main as run_iconv
from test_ifaddrs import main as run_ifaddrs
from test_inttypes import main as run_inttypes
from test_ipc import main as run_ipc
from test_langinfo import main as run_langinfo
from test_layout import main as run_layout
from test_libgen import main as run_libgen
from test_locale import main as run_locale
from test_math import main as run_math
from test_msg import main as run_msg
from test_netdb import main as run_netdb
from test_netif import main as run_netif
from test_ether_line import main as run_ether_line
from test_network import main as run_network
from test_poll import main as run_poll
from test_pty import main as run_pty
from test_pwd import main as run_pwd
from test_acct import main as run_acct
from test_clearenv import main as run_clearenv
from test_cuserid import main as run_cuserid
from test_creat64 import main as run_creat64
from test_eaccess import main as run_eaccess
from test_explicit_bzero import main as run_explicit_bzero
from test_posix_fallocate import main as run_posix_fallocate
from test_fallocate import main as run_fallocate
from test_memalign import main as run_memalign
from test_mallopt import main as run_mallopt
from test_memfrob import main as run_memfrob
from test_strfry import main as run_strfry
from test_group_member import main as run_group_member
from test_rawmemchr import main as run_rawmemchr
from test_fmtmsg import main as run_fmtmsg
from test_sigops import main as run_sigops
from test_strchrnul import main as run_strchrnul
from test_finite import main as run_finite
from test_fcloseall import main as run_fcloseall
from test_fpurge import main as run_fpurge
from test_psiginfo import main as run_psiginfo
from test_strerror_np import main as run_strerror_np
from test_getdate import main as run_getdate
from test_daemon import main as run_daemon
from test_ether import main as run_ether
from test_on_exit import main as run_on_exit
from test_regex import main as run_regex
from test_resource import main as run_resource
from test_swap import main as run_swap
from test_search import main as run_search
from test_sem import main as run_sem
from test_stdio import main as run_stdio
from test_spawn import main as run_spawn
from test_setpgrp import main as run_setpgrp
from test_stat import main as run_stat
from test_timerfd import main as run_timerfd
from test_sys import main as run_sys
from test_stdlib import main as run_stdlib
from test_string import main as run_string
from test_time import main as run_time
from test_ttys import main as run_ttys
from test_times import main as run_times
from test_fstab import main as run_fstab
from test_unistd import main as run_unistd
from test_utmp import main as run_utmp
from test_utils import main as run_utils
from test_wchar import main as run_wchar
from test_utmpx import main as run_utmpx
from test_wctype import main as run_wctype
from test_wordexp import main as run_wordexp
from test_xattr import main as run_xattr
from test_version import main as run_version
from test_remaining import main as run_remaining


def main() raises:
    run_aio()
    run_argz()
    run_envz()
    run_complex()
    run_inotify()
    run_import_all()
    run_constant()
    run_ctype()
    run_dirent()
    run_fcntl()
    run_file()
    run_mman()
    run_mutex()
    run_dlfcn()
    run_sched()
    run_pthread()
    run_prctl()
    run_eventfd()
    run_epoll()
    run_sysinfo()
    run_sysmacros()
    run_socket()
    run_sigqueue()
    run_threads()
    run_timer()
    run_signal()
    run_random()
    run_memfd()
    run_splice()
    run_uio()
    run_setjmp()
    run_shm()
    run_wait()
    run_auxv()
    # `run_mqueue` walked after `run_mman` and died in the run time's
    # own `free` for it -- and the same order passes now, twice over.
    # The machine's libc moved under the tree that week, and the red
    # this order held, and the mutation self-test's red with it, both
    # went when the libc settled: what the order was guarding against
    # is not here to point at anymore. The call stays where it is --
    # the move costs nothing -- and the comment is the record of a red
    # that was real, whose cause left before it could be named.
    run_mqueue()
    run_statvfs()
    run_sync()
    run_logging()
    run_sendfile()
    run_errno()
    run_execinfo()
    run_fenv()
    run_float()
    run_fnmatch()
    run_glob()
    run_gnu()
    run_getopt()
    run_gettext()
    run_getgrouplist()
    run_grp()
    run_tcp()
    run_unix()
    run_termios()
    run_iconv()
    run_ifaddrs()
    run_inttypes()
    run_ipc()
    run_langinfo()
    run_layout()
    run_libgen()
    run_limits()
    run_locale()
    run_math()
    run_msg()
    run_netdb()
    run_netif()
    run_ether_line()
    run_network()
    run_poll()
    run_pty()
    run_pwd()
    run_acct()
    run_cuserid()
    run_creat64()
    run_eaccess()
    run_explicit_bzero()
    run_posix_fallocate()
    run_fallocate()
    run_memalign()
    run_mallopt()
    run_memfrob()
    run_strfry()
    run_group_member()
    run_rawmemchr()
    run_fmtmsg()
    run_sigops()
    run_strchrnul()
    run_finite()
    run_fcloseall()
    run_fpurge()
    run_psiginfo()
    run_strerror_np()
    run_getdate()
    run_daemon()
    run_ether()
    run_on_exit()
    run_regex()
    run_resource()
    run_search()
    run_swap()
    run_sem()
    run_stdio()
    run_spawn()
    run_setpgrp()
    run_stat()
    run_timerfd()
    run_sys()
    run_stdlib()
    run_string()
    run_time()
    run_ttys()
    run_times()
    run_fstab()
    run_unistd()
    run_utmp()
    run_uchar()
    run_utils()
    run_wchar()
    run_wctype()
    run_wordexp()
    run_utmpx()
    run_xattr()
    run_version()
    run_clearenv()
    run_remaining()
    print("all tests passed")
