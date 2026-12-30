"""Import every public name in every sub-package.

Nothing is called. The point is to make the linker resolve every
symbol each binding asks for, which is what a caller gets when it
imports a package and what the JIT does at materialization time.
A name a platform does not export fails here, in a test, rather
than in whatever a caller was doing when it imported us.

Run it as the module the compiler starts from:

    mojo run -I src -I tests tests/test_import_all.mojo

which is what `pixi run test-imports` does, and what the lint job in CI
does. That matters more than it looks. Imported from `test_main.mojo`, none
of this is checked at all: Mojo resolves the names a function body *uses*
and these functions use none of them, so every `from ... import (...)` in
here is dropped before anything looks at it. The runner still calls it and
it still says ok, which is how `fflush` stayed in the list after `file`
stopped binding it and `close` after it moved to `unistd` -- the two were
found by running this file on its own, which nothing had done.
"""


def bring_in_libc_aio():
    from libc.aio import (
        AIO_ALLDONE,
        AIO_CANCELED,
        AIO_NOTCANCELED,
        Aiocb,
        LIO_NOP,
        LIO_NOWAIT,
        LIO_READ,
        LIO_WRITE,
        aio_cancel,
        aio_error,
        aio_fsync,
        aio_read,
        aio_return,
        aio_suspend,
        aio_write,
        lio_listio,
    )


def bring_in_libc_complex():
    from libc.complex import (
        cabs,
        cabsf,
        cacos,
        cacosf,
        cacosh,
        cacoshf,
        carg,
        cargf,
        casin,
        casinf,
        casinh,
        casinhf,
        catan,
        catanf,
        catanh,
        catanhf,
        ccos,
        ccosf,
        ccosh,
        ccoshf,
        cdouble,
        cexp,
        cexpf,
        cfloat,
        cimag,
        cimagf,
        clog,
        clogf,
        conj,
        conjf,
        cpow,
        cpowf,
        cproj,
        cprojf,
        creal,
        crealf,
        csin,
        csinf,
        csinh,
        csinhf,
        csqrt,
        csqrtf,
        ctan,
        ctanf,
        ctanh,
        ctanhf,
    )


def bring_in_libc_ctype():
    from libc.ctype import (
        fast_tolower,
        fast_toupper,
        isalnum,
        isalnum_l,
        isalpha,
        isalpha_l,
        isascii,
        isblank,
        isblank_l,
        iscntrl,
        iscntrl_l,
        isctype,
        isdigit,
        isdigit_l,
        isgraph,
        isgraph_l,
        islower,
        islower_l,
        isprint,
        isprint_l,
        ispunct,
        ispunct_l,
        isspace,
        isspace_l,
        isupper,
        isupper_l,
        isxdigit,
        isxdigit_l,
        toascii,
        tolower,
        tolower_l,
        toupper,
        toupper_l,
    )


def bring_in_libc_dirent():
    from libc.dirent import (
        alphasort,
        closedir,
        DIR,
        dirent,
        DIRENT_BYTES,
        DIRENT_NAME_OFFSET,
        DIRENT_RECLEN_OFFSET,
        DIRENT_SLOTS,
        DIRENT_TYPE_OFFSET,
        dirfd,
        fdopendir,
        opendir,
        readdir,
        readdir64_r,
        readdir_r,
        rewinddir,
        scandir,
        seekdir,
        telldir,
    )


def bring_in_libc_dlfcn():
    from libc.dlfcn import (
        RTLD_GLOBAL,
        RTLD_LAZY,
        RTLD_NOW,
        dlclose,
        dlerror,
        dlopen,
        dlsym,
    )


def bring_in_libc_errno():
    from libc.errno import (
        check,
        errno_message,
        errno_name,
        get_errno,
        set_errno,
    )


def bring_in_libc_fcntl():
    from libc.fcntl import (
        FD_CLOEXEC,
        F_DUPFD,
        F_GETFD,
        F_GETFL,
        F_GETLK,
        F_GETOWN,
        F_LOCK,
        F_RDLCK,
        F_SETFD,
        F_SETFL,
        F_SETLK,
        F_SETLKW,
        F_SETOWN,
        F_TEST,
        F_TLOCK,
        F_ULOCK,
        F_UNLCK,
        F_WRLCK,
        LOCK_EX,
        LOCK_NB,
        LOCK_SH,
        LOCK_UN,
        O_ACCMODE,
        O_APPEND,
        O_CLOEXEC,
        O_CREAT,
        O_DIRECT,
        O_DIRECTORY,
        O_DSYNC,
        O_EXCL,
        O_NOATIME,
        O_NOCTTY,
        O_NOFOLLOW,
        O_NONBLOCK,
        O_PATH,
        O_RDONLY,
        O_RDWR,
        O_SYNC,
        O_TMPFILE,
        O_TRUNC,
        O_WRONLY,
        creat,
        fcntl,
        flock,
        lockf,
        open,
        openat,
    )


def bring_in_libc_fenv():
    from libc.execinfo import (
        backtrace,
        backtrace_symbols,
        backtrace_symbols_fd,
    )
    from libc.fenv import (
        FE_ALL_EXCEPT,
        FE_DIVBYZERO,
        FE_DOWNWARD,
        FE_INEXACT,
        FE_INVALID,
        FE_OVERFLOW,
        FE_TONEAREST,
        FE_TOWARDZERO,
        FE_UNDERFLOW,
        FE_UPWARD,
        feclearexcept,
        fedisableexcept,
        feenableexcept,
        fegetenv,
        fegetexcept,
        fegetexceptflag,
        fegetround,
        feholdexcept,
        fenv_t,
        feraiseexcept,
        fesetenv,
        fesetexceptflag,
        fesetround,
        fetestexcept,
        feupdateenv,
        fexcept_t,
    )


def bring_in_libc_file():
    from libc.file import (
        FILE,
        clearerr,
        close,
        creat,
        dprintf,
        fclose,
        fcntl,
        feof,
        ferror,
        fgetc,
        fgets,
        fmemopen,
        fopen,
        fputc,
        fputs,
        fread,
        freopen,
        fscanf,
        fseek,
        fseeko,
        ftell,
        ftello,
        getdelim,
        getline,
        ioctl,
        lseek,
        open,
        openat,
        pread,
        preadv,
        printf,
        pwrite,
        pwritev,
        read,
        rewind,
        scanf,
        snprintf,
        sprintf,
        sscanf,
        write,
    )


def bring_in_libc_float():
    from libc.float import (
        DBL_DIG,
        DBL_EPSILON,
        DBL_MANT_DIG,
        DBL_MAX,
        DBL_MAX_10_EXP,
        DBL_MAX_EXP,
        DBL_MIN,
        DBL_MIN_10_EXP,
        DBL_MIN_EXP,
        DECIMAL_DIG,
        FLT_DIG,
        FLT_EPSILON,
        FLT_EVAL_METHOD,
        FLT_MANT_DIG,
        FLT_MAX,
        FLT_MAX_10_EXP,
        FLT_MAX_EXP,
        FLT_MIN,
        FLT_MIN_10_EXP,
        FLT_MIN_EXP,
        FLT_RADIX,
        FLT_ROUNDS,
        FLT_TRUE_MIN,
        LDBL_DIG,
        LDBL_EPSILON,
        LDBL_MANT_DIG,
        LDBL_MAX_10_EXP,
        LDBL_MAX_EXP,
        LDBL_MIN_10_EXP,
        LDBL_MIN_EXP,
    )


def bring_in_libc_fnmatch():
    from libc.fnmatch import (
        fnmatch,
    )


def bring_in_libc_glob():
    from libc.glob import (
        glob,
        glob_t,
        globfree,
    )


def bring_in_libc_fstab():
    from libc.fstab import (
        endfsent,
        getfsent,
        getfsfile,
        getfsspec,
    )


def bring_in_libc_getopt():
    from libc.getopt import (
        Option,
        getopt_long,
        getopt_long_only,
        no_argument,
        optarg,
        opterr,
        optind,
        optopt,
        optional_argument,
        required_argument,
        set_opterr,
        set_optind,
    )


def bring_in_libc_sys_un():
    from libc.sys.un import (
        SOCKADDR_UN_BYTES,
        SOCKADDR_UN_PATH_BYTES,
        SOCKADDR_UN_PATH_OFFSET,
        sockaddr_un,
    )


def bring_in_libc_tcp():
    from libc.tcp import (
        TCP_KEEPCNT,
        TCP_KEEPINTVL,
        TCP_MAXSEG,
        TCP_NODELAY,
    )

    _ = (
        TCP_KEEPCNT,
        TCP_KEEPINTVL,
        TCP_MAXSEG,
        TCP_NODELAY,
    )


def bring_in_libc_termios():
    from libc.termios import (
        B0,
        B110,
        B115200,
        B1200,
        B134,
        B150,
        B1800,
        B19200,
        B200,
        B230400,
        B2400,
        B300,
        B38400,
        B4800,
        B50,
        B57600,
        B600,
        B75,
        B9600,
        NCCS,
        TCIFLUSH,
        TCIOFLUSH,
        TCOFLUSH,
        TCSADRAIN,
        TCSAFLUSH,
        TCSANOW,
        TCOOFF,
        TCOON,
        TCIOFF,
        TCION,
        Termios,
        cfgetispeed,
        cfgetospeed,
        cfmakeraw,
        cfsetspeed,
        cfsetispeed,
        cfsetospeed,
        tcdrain,
        tcflow,
        tcflush,
        tcgetattr,
        tcgetsid,
        tcsendbreak,
        tcsetattr,
    )


def bring_in_libc_mutex():
    from libc.pthread import (
        PTHREAD_MUTEX_DEFAULT,
        PTHREAD_MUTEX_ERRORCHECK,
        PTHREAD_MUTEX_NORMAL,
        PTHREAD_MUTEX_RECURSIVE,
        PTHREAD_PRIO_INHERIT,
        PTHREAD_PRIO_NONE,
        PTHREAD_PRIO_PROTECT,
        PTHREAD_PROCESS_PRIVATE,
        PTHREAD_PROCESS_SHARED,
        pthread_kill,
        pthread_mutex_destroy,
        pthread_mutex_getprioceiling,
        pthread_mutex_init,
        pthread_mutex_lock,
        pthread_mutex_setprioceiling,
        pthread_mutex_t,
        pthread_mutex_trylock,
        pthread_mutex_unlock,
        pthread_mutexattr_destroy,
        pthread_mutexattr_getprioceiling,
        pthread_mutexattr_getprotocol,
        pthread_mutexattr_getpshared,
        pthread_mutexattr_gettype,
        pthread_mutexattr_init,
        pthread_mutexattr_setprioceiling,
        pthread_mutexattr_setprotocol,
        pthread_mutexattr_setpshared,
        pthread_mutexattr_settype,
        pthread_mutexattr_t,
        pthread_sigmask,
    )


def bring_in_libc_sync():
    from libc.pthread import (
        pthread_cond_broadcast,
        pthread_cond_destroy,
        pthread_cond_init,
        pthread_cond_signal,
        pthread_cond_t,
        pthread_cond_timedwait,
        pthread_cond_wait,
        pthread_condattr_destroy,
        pthread_condattr_getpshared,
        pthread_condattr_init,
        pthread_condattr_setpshared,
        pthread_rwlock_destroy,
        pthread_rwlock_init,
        pthread_rwlock_rdlock,
        pthread_rwlock_t,
        pthread_rwlock_tryrdlock,
        pthread_rwlock_trywrlock,
        pthread_rwlock_unlock,
        pthread_rwlock_wrlock,
        pthread_rwlockattr_destroy,
        pthread_rwlockattr_getpshared,
        pthread_rwlockattr_init,
        pthread_rwlockattr_setpshared,
        pthread_rwlockattr_t,
    )


def bring_in_libc_grp():
    from libc.grp import (
        endgrent,
        getgrent,
        getgrgid,
        getgrgid_r,
        getgrnam,
        getgrnam_r,
        group,
        setgrent,
    )


def bring_in_libc_iconv():
    from libc.iconv import (
        iconv,
        iconv_close,
        iconv_open,
        iconv_t,
    )


def bring_in_libc_ifaddrs():
    from libc.ifaddrs import (
        IFF_BROADCAST,
        IFF_LOOPBACK,
        IFF_POINTOPOINT,
        IFF_RUNNING,
        IFF_UP,
        freeifaddrs,
        getifaddrs,
        ifaddrs,
    )


def bring_in_libc_inttypes():
    from libc.inttypes import (
        imaxabs,
        imaxdiv,
        imaxdiv_t,
        strtoimax,
        strtoumax,
        wcstoimax,
        wcstoumax,
    )


def bring_in_libc_libgen():
    from libc.libgen import (
        basename,
        dirname,
        gnu_basename,
    )


def bring_in_libc_locale():
    from libc.locale import (
        duplocale,
        freelocale,
        LC_ALL,
        LC_ALL_MASK,
        LC_COLLATE,
        LC_COLLATE_MASK,
        LC_CTYPE,
        LC_CTYPE_MASK,
        LC_MESSAGES,
        LC_MESSAGES_MASK,
        LC_MONETARY,
        LC_MONETARY_MASK,
        LC_NUMERIC,
        LC_NUMERIC_MASK,
        LC_TIME,
        LC_TIME_MASK,
        lconv,
        Locale,
        locale_t,
        localeconv,
        newlocale,
        setlocale,
        strfmon,
        strfmon_l,
        uselocale,
    )


def bring_in_libc_limits():
    from libc.limits import (
        CHAR_BIT,
        CHAR_MAX,
        CHAR_MIN,
        INT_MAX,
        INT_MIN,
        LLONG_MAX,
        LLONG_MIN,
        LONG_MAX,
        LONG_MIN,
        MAX_CANON,
        MAX_INPUT,
        NAME_MAX,
        NGROUPS_MAX,
        PATH_MAX,
        PIPE_BUF,
        SCHAR_MAX,
        SCHAR_MIN,
        SHRT_MAX,
        SHRT_MIN,
        UCHAR_MAX,
        UINT_MAX,
        ULLONG_MAX,
        ULONG_MAX,
        USHRT_MAX,
    )


def bring_in_libc_logging():
    from libc.logging import (
        LOG_MASK,
        LOG_UPTO,
        closelog,
        openlog,
        setlogmask,
        syslog,
    )


def bring_in_libc_langinfo():
    from libc.langinfo import (
        ABDAY_1,
        ABMON_1,
        AM_STR,
        CODESET,
        DAY_1,
        D_FMT,
        D_T_FMT,
        MON_1,
        NOEXPR,
        PM_STR,
        RADIXCHAR,
        T_FMT,
        NL_CAT_LOCALE,
        NL_SETD,
        THOUSEP,
        YESEXPR,
        catclose,
        catgets,
        catopen,
        nl_langinfo,
        nl_langinfo_l,
    )


def bring_in_libc_math():
    from libc.math import (
        abs,
        acos,
        acosf,
        acosh,
        acoshf,
        asin,
        asinf,
        asinh,
        asinhf,
        atan,
        atan2,
        atan2f,
        atanf,
        atanh,
        atanhf,
        cbrt,
        cbrtf,
        ceil,
        ceilf,
        copysign,
        copysignf,
        cos,
        cosf,
        cosh,
        coshf,
        drem,
        dremf,
        erf,
        erfc,
        erfcf,
        erff,
        exp,
        exp2,
        exp2f,
        expf,
        expm1,
        expm1f,
        fabs,
        fabsf,
        fadd,
        fdim,
        fdimf,
        fdiv,
        ffma,
        floor,
        floorf,
        fma,
        fmaf,
        fmax,
        fmaxf,
        fmin,
        fminf,
        fmod,
        fmodf,
        fmul,
        frexp,
        frexpf,
        fsqrt,
        fsub,
        gamma,
        gammaf,
        hypot,
        hypotf,
        ilogb,
        ilogbf,
        imaxabs,
        imaxdiv,
        imaxdiv_t,
        isinf,
        isinff,
        isnan,
        isnanf,
        j0,
        j1,
        jn,
        labs,
        ldexp,
        ldexpf,
        lgamma,
        lgamma_r,
        lgammaf,
        lgammaf_r,
        llabs,
        llogb,
        llogbf,
        llrint,
        llrintf,
        llround,
        llroundf,
        log,
        log10,
        log10f,
        log1p,
        log1pf,
        log2,
        log2f,
        logb,
        logbf,
        logf,
        lrint,
        lrintf,
        lround,
        lroundf,
        modf,
        modff,
        nan,
        nanf,
        nearbyint,
        nearbyintf,
        nextafter,
        nextafterf,
        pow,
        powf,
        remainder,
        remainderf,
        remquo,
        remquof,
        rint,
        rintf,
        round,
        roundf,
        scalb,
        scalbf,
        scalbln,
        scalblnf,
        scalbn,
        scalbnf,
        significand,
        significandf,
        sin,
        sinf,
        sinh,
        sinhf,
        sqrt,
        sqrtf,
        tan,
        tanf,
        tanh,
        tanhf,
        tgamma,
        tgammaf,
        trunc,
        truncf,
        y0,
        y1,
        yn,
    )


def bring_in_libc_netdb():
    from libc.netdb import (
        addrinfo,
        endhostent,
        endnetent,
        endnetgrent,
        endprotoent,
        endrpcent,
        endservent,
        freeaddrinfo,
        gai_cancel,
        gai_error,
        gai_strerror,
        gai_suspend,
        getaddrinfo,
        getaddrinfo_a,
        gethostbyaddr,
        gethostbyaddr_r,
        gethostbyname,
        gethostbyname2,
        gethostent,
        getnameinfo,
        getnetbyaddr,
        getnetbyname,
        getnetent,
        getnetgrent,
        getprotobyname,
        getprotobynumber,
        getrpcbyname,
        getrpcbynumber,
        getrpcent,
        getservbyname,
        getservbyport,
        herror,
        hostent,
        hstrerror,
        innetgr,
        netent,
        protoent,
        rpcent,
        servent,
        sethostent,
        setnetent,
        setnetgrent,
        setprotoent,
        setrpcent,
        setservent,
    )


def bring_in_libc_netif():
    from libc.netif import (
        IF_NAMESIZE,
        IfNameindex,
        if_freenameindex,
        if_indextoname,
        if_nameindex,
        if_nametoindex,
    )


def bring_in_libc_network():
    from libc.network import (
        getsourcefilter,
        htonl,
        htons,
        in_addr,
        inet_addr,
        inet_aton,
        inet_lnaof,
        inet_makeaddr,
        inet_netof,
        inet_network,
        inet_nsap_addr,
        inet_nsap_ntoa,
        inet_ntoa,
        iruserok,
        iruserok_af,
        ntohl,
        ntohs,
        rcmd,
        rcmd_af,
        rexec,
        rexec_af,
        rresvport,
        rresvport_af,
        ruserok,
        ruserok_af,
        setsourcefilter,
    )


def bring_in_libc_poll():
    from libc.poll import (
        POLLERR,
        POLLHUP,
        POLLIN,
        POLLNVAL,
        POLLOUT,
        POLLPRI,
        POLLRDBAND,
        POLLRDNORM,
        POLLWRBAND,
        POLLWRNORM,
        POLL_TIMEOUT_INFINITE,
        poll,
        pollfd,
        ppoll,
    )


def bring_in_libc_pthread():
    from libc.pthread import (
        pthread_atfork,
        pthread_attr_destroy,
        pthread_attr_getdetachstate,
        pthread_attr_getguardsize,
        pthread_attr_getinheritsched,
        pthread_attr_getschedparam,
        pthread_attr_getschedpolicy,
        pthread_attr_getscope,
        pthread_attr_getstack,
        pthread_attr_getstacksize,
        pthread_attr_init,
        pthread_attr_setdetachstate,
        pthread_attr_setguardsize,
        pthread_attr_setinheritsched,
        pthread_attr_setschedparam,
        pthread_attr_setschedpolicy,
        pthread_attr_setscope,
        pthread_attr_setstack,
        pthread_attr_setstacksize,
        pthread_attr_t,
        pthread_cancel,
        PTHREAD_CANCEL_ASYNCHRONOUS,
        PTHREAD_CANCEL_DEFERRED,
        PTHREAD_CANCEL_DISABLE,
        PTHREAD_CANCEL_ENABLE,
        pthread_condattr_destroy,
        pthread_condattr_t,
        pthread_create,
        PTHREAD_CREATE_DETACHED,
        PTHREAD_CREATE_JOINABLE,
        pthread_detach,
        pthread_equal,
        pthread_exit,
        PTHREAD_EXPLICIT_SCHED,
        pthread_getschedparam,
        pthread_getspecific,
        PTHREAD_INHERIT_SCHED,
        pthread_join,
        pthread_key_create,
        pthread_key_delete,
        pthread_key_t,
        pthread_kill_other_threads_np,
        pthread_mutex_consistent_np,
        pthread_mutexattr_getrobust_np,
        pthread_mutexattr_setrobust_np,
        PTHREAD_PRIO_INHERIT,
        PTHREAD_PRIO_NONE,
        PTHREAD_PRIO_PROTECT,
        PTHREAD_PROCESS_PRIVATE,
        PTHREAD_PROCESS_SHARED,
        PTHREAD_SCOPE_SYSTEM,
        pthread_self,
        pthread_setcancelstate,
        pthread_setcanceltype,
        pthread_setschedparam,
        pthread_setspecific,
        pthread_t,
        pthread_testcancel,
    )


def bring_in_libc_pwd():
    from libc.pwd import (
        endpwent,
        getpwent,
        getpwnam,
        getpwnam_r,
        getpwuid,
        getpwuid_r,
        passwd,
        setpwent,
    )


def bring_in_libc_regex():
    from libc.regex import (
        regcomp,
        regerror,
        regex_t,
        regexec,
        regfree,
        regmatch_t,
    )


def bring_in_libc_sched():
    from libc.sched import (
        SCHED_FIFO,
        SCHED_OTHER,
        SCHED_RR,
        sched_get_priority_max,
        sched_get_priority_min,
        sched_getaffinity,
        sched_getparam,
        sched_getscheduler,
        sched_param,
        sched_rr_get_interval,
        sched_setaffinity,
        sched_setparam,
        sched_setscheduler,
        sched_yield,
        timespec,
    )


def bring_in_libc_search():
    from libc.search import (
        ENTER,
        ENTRY,
        FIND,
        hcreate,
        hdestroy,
        hsearch,
        insque,
        qelem,
        remque,
    )


def bring_in_libc_setjmp():
    from libc.setjmp import (
        longjmp,
        setjmp,
    )


def bring_in_libc_signal():
    from libc.signal import (
        craise,
        gsignal,
        kill,
        killpg,
        psignal,
        SA_RESTART,
        SIG_BLOCK,
        SIG_DFL,
        SIG_ERR,
        SIG_IGN,
        SIG_SETMASK,
        SIG_UNBLOCK,
        SIGABRT,
        sigaction,
        sigaction_t,
        sigaddset,
        SIGALRM,
        sigaltstack,
        sigblock,
        SIGBUS,
        SIGCHLD,
        SIGCONT,
        sigdelset,
        sigemptyset,
        sigfillset,
        SIGFPE,
        sighold,
        SIGHUP,
        sigignore,
        SIGILL,
        siginfo_t,
        SIGINT,
        siginterrupt,
        sigismember,
        SIGKILL,
        signal,
        sigpause,
        sigpending,
        SIGPIPE,
        sigprocmask,
        SIGQUIT,
        sigrelse,
        SIGSEGV,
        sigsetmask,
        sigstack,
        SIGSTKSZ,
        SIGSTOP,
        sigsuspend,
        SIGTERM,
        SIGTRAP,
        SIGTSTP,
        SIGUSR1,
        SIGUSR2,
        sigwait,
        SIGWINCH,
        ssignal,
        stack_t,
        tgkill,
    )


def bring_in_libc_spawn():
    from libc.spawn import (
        posix_spawn,
        posix_spawn_file_actions_addchdir_np,
        posix_spawn_file_actions_addclose,
        posix_spawn_file_actions_addclosefrom_np,
        posix_spawn_file_actions_adddup2,
        posix_spawn_file_actions_addfchdir_np,
        posix_spawn_file_actions_addopen,
        posix_spawn_file_actions_addtcsetpgrp_np,
        posix_spawn_file_actions_destroy,
        posix_spawn_file_actions_init,
        posix_spawn_file_actions_t,
        POSIX_SPAWN_RESETIDS,
        POSIX_SPAWN_SETPGROUP,
        POSIX_SPAWN_SETSCHEDPARAM,
        POSIX_SPAWN_SETSCHEDULER,
        POSIX_SPAWN_SETSIGDEF,
        POSIX_SPAWN_SETSIGMASK,
        posix_spawnattr_destroy,
        posix_spawnattr_getflags,
        posix_spawnattr_getpgroup,
        posix_spawnattr_getsigdefault,
        posix_spawnattr_getsigmask,
        posix_spawnattr_init,
        posix_spawnattr_setflags,
        posix_spawnattr_setpgroup,
        posix_spawnattr_setsigdefault,
        posix_spawnattr_setsigmask,
        posix_spawnattr_t,
        posix_spawnp,
    )


def bring_in_libc_stdio():
    from libc.stdio import (
        BUFSIZ,
        clearerr_unlocked,
        ctermid,
        feof_unlocked,
        ferror_unlocked,
        fgetpos,
        fileno,
        fileno_unlocked,
        flockfile,
        fpos_t,
        fputc,
        fsetpos,
        ftrylockfile,
        funlockfile,
        fwrite,
        getc,
        getc_unlocked,
        getchar,
        getchar_unlocked,
        getw,
        IOFBF,
        IOLBF,
        IONBF,
        obstack_printf,
        open_memstream,
        pclose,
        perror,
        popen,
        putc,
        putc_unlocked,
        putchar,
        putchar_unlocked,
        puts,
        putw,
        remove,
        rename,
        renameat,
        setbuf,
        setbuffer,
        setlinebuf,
        setvbuf,
        tempnam,
        tmpfile,
        tmpnam,
        ungetc,
    )


def bring_in_libc_threads():
    from libc.threads import (
        TSS_DTOR_ITERATIONS,
        call_once,
        cnd_broadcast,
        cnd_destroy,
        cnd_init,
        cnd_signal,
        cnd_timedwait,
        cnd_t,
        cnd_wait,
        mtx_destroy,
        mtx_init,
        mtx_lock,
        mtx_plain,
        mtx_recursive,
        mtx_t,
        mtx_timed,
        mtx_timedlock,
        mtx_trylock,
        mtx_unlock,
        once_flag,
        thrd_create,
        thrd_current,
        thrd_detach,
        thrd_equal,
        thrd_exit,
        thrd_join,
        thrd_sleep,
        thrd_success,
        thrd_t,
        thrd_timedout,
        thrd_yield,
        tss_create,
        tss_delete,
        tss_get,
        tss_set,
        tss_t,
    )


def bring_in_libc_stdlib():
    from libc.stdlib import (
        _Exit,
        a64l,
        abort,
        aligned_alloc,
        atof,
        atoi,
        atol,
        atoll,
        bsearch,
        calloc,
        div,
        div_t,
        drand48,
        ecvt,
        erand48,
        exit,
        fcvt,
        free,
        gcvt,
        getenv,
        getloadavg,
        getsubopt,
        grantpt,
        HUGE_VAL,
        HUGE_VALF,
        initstate,
        jrand48,
        l64a,
        lcong48,
        ldiv,
        ldiv_t,
        lldiv,
        lldiv_t,
        LONG_MAX,
        LONG_MIN,
        lrand48,
        malloc,
        mblen,
        mbtowc,
        mkdtemp,
        mkstemp,
        mkstemps,
        mktemp,
        mrand48,
        nrand48,
        PATH_MAX,
        posix_memalign,
        posix_openpt,
        ptsname,
        putenv,
        pvalloc,
        qsort,
        rand,
        RAND_MAX,
        rand_r,
        random,
        realloc,
        realpath,
        rpmatch,
        secure_getenv,
        seed48,
        setenv,
        setstate,
        srand,
        srand48,
        srandom,
        strfromd,
        strfromf,
        strtod,
        strtod_l,
        strtof,
        strtof_l,
        strtol,
        strtol_l,
        strtoll,
        strtoll_l,
        strtoq,
        strtoul,
        strtoul_l,
        strtoull,
        strtoull_l,
        strtouq,
        system,
        ULLONG_MAX,
        ULONG_MAX,
        unlockpt,
        unsetenv,
        valloc,
        wctomb,
    )


def bring_in_libc_string():
    from libc.string import (
        bcmp,
        bcopy,
        bzero,
        ffs,
        ffsl,
        ffsll,
        index,
        memccpy,
        memchr,
        memcmp,
        memcpy,
        memmem,
        memmove,
        mempcopy,
        memset,
        rindex,
        stpcpy,
        stpncpy,
        strcasecmp,
        strcasecmp_l,
        strcasestr,
        strcat,
        strchr,
        strcmp,
        strcoll,
        strcoll_l,
        strcpy,
        strcspn,
        strdup,
        strerror,
        strlen,
        strncasecmp,
        strncasecmp_l,
        strncat,
        strncmp,
        strncpy,
        strndup,
        strnlen,
        strpbrk,
        strrchr,
        strsep,
        strsignal,
        strspn,
        strstr,
        strtok,
        strtok_r,
        strxfrm,
        strxfrm_l,
    )


def bring_in_libc_sys_auxv():
    from libc.sys.auxv import (
        AT_NULL,
        AT_PAGESZ,
        getauxval,
    )


def bring_in_libc_sys_eventfd():
    from libc.sys.eventfd import (
        EFD_CLOEXEC,
        EFD_NONBLOCK,
        EFD_SEMAPHORE,
        eventfd,
        eventfd_read,
        eventfd_write,
    )


def bring_in_libc_sys_inotify():
    from libc.sys.inotify import (
        IN_ACCESS,
        IN_ALL_EVENTS,
        IN_ATTRIB,
        IN_CLOEXEC,
        IN_CLOSE_NOWRITE,
        IN_CLOSE_WRITE,
        IN_CREATE,
        IN_DELETE,
        IN_DELETE_SELF,
        IN_IGNORED,
        IN_ISDIR,
        IN_MODIFY,
        IN_MOVE_SELF,
        IN_MOVED_FROM,
        IN_MOVED_TO,
        IN_NONBLOCK,
        IN_OPEN,
        IN_Q_OVERFLOW,
        IN_UNMOUNT,
        inotify_add_watch,
        inotify_event,
        inotify_init,
        inotify_init1,
        inotify_rm_watch,
    )


def bring_in_libc_sys_sigqueue():
    from libc.sys.sigqueue import (
        SI_QUEUE,
        SI_USER,
        sigqueue,
        sigtimedwait,
        sigwaitinfo,
    )


def bring_in_libc_sys_timer():
    from libc.sys.timer import (
        SIGEV_NONE,
        SIGEV_SIGNAL,
        TIMER_ABSTIME,
        itimerspec,
        sigevent,
        timer_create,
        timer_delete,
        timer_getoverrun,
        timer_gettime,
        timer_settime,
        timer_t,
    )


def bring_in_libc_sys_epoll():
    from libc.sys.epoll import (
        epoll_create,
        epoll_create1,
        epoll_ctl,
        epoll_event,
        epoll_pwait,
        epoll_pwait2,
        epoll_wait,
        timespec,
    )


def bring_in_libc_sys_ipc():
    from libc.sys.ipc import (
        IPC_CREAT,
        IPC_EXCL,
        IPC_NOWAIT,
        IPC_PRIVATE,
        IPC_RMID,
        IPC_SET,
        IPC_STAT,
        ftok,
        key_t,
    )


def bring_in_libc_sys_mman():
    from libc.sys.mman import (
        madvise,
        mincore,
        mlock,
        mlock2,
        mlockall,
        mmap,
        mprotect,
        msync,
        munlock,
        munlockall,
        munmap,
        posix_madvise,
        remap_file_pages,
        shm_open,
        shm_unlink,
    )


def bring_in_libc_sys_msg():
    from libc.sys.msg import (
        MSG_NOERROR,
        msgctl,
        msgget,
        msgrcv,
        msqid_ds,
        msgsnd,
    )


def bring_in_libc_sys_prctl():
    from libc.sys.prctl import (
        PR_GET_DUMPABLE,
        PR_GET_NAME,
        PR_GET_PDEATHSIG,
        PR_GET_SECCOMP,
        PR_GET_SECUREBITS,
        PR_GET_TIMERSLACK,
        PR_GET_TIMING,
        PR_GET_TSC,
        PR_GET_UNALIGN,
        PR_SET_DUMPABLE,
        PR_SET_NAME,
        PR_SET_PDEATHSIG,
        PR_SET_SECCOMP,
        PR_SET_SECUREBITS,
        PR_SET_TIMERSLACK,
        PR_SET_TIMING,
        PR_SET_TSC,
        PR_SET_UNALIGN,
        prctl,
    )


def bring_in_libc_sys_random():
    from libc.sys.random import (
        GRND_INSECURE,
        getentropy,
        getrandom,
    )


def bring_in_libc_sys_resource():
    from libc.sys.resource import (
        PRIO_PGRP,
        PRIO_PROCESS,
        PRIO_USER,
        RLIMIT_AS,
        RLIMIT_NOFILE,
        RUSAGE_CHILDREN,
        RUSAGE_SELF,
        Rlimit,
        getpriority,
        getrlimit,
        getrusage,
        nice,
        prlimit,
        setpriority,
        setrlimit,
    )


def bring_in_libc_sys_select():
    from libc.sys.select import (
        FD_CLR,
        FD_ISSET,
        FD_SET,
        FD_SETSIZE,
        FD_ZERO,
        Timeval,
        fd_set,
        pselect,
        select,
    )


def bring_in_libc_sys_sem():
    from libc.sys.sem import (
        GETVAL,
        SEM_UNDO,
        sembuf,
        semctl,
        semget,
        semop,
        semtimedop,
    )


def bring_in_libc_sys_sendfile():
    from libc.sys.sendfile import (
        sendfile,
    )


def bring_in_libc_sys_shm():
    from libc.sys.shm import (
        SHM_RDONLY,
        SHM_RND,
        shmat,
        shmctl,
        shmdt,
        shmget,
        shmid_ds,
    )


def bring_in_libc_sys_socket():
    from libc.sys.socket import (
        SOCK_CLOEXEC,
        SOCK_NONBLOCK,
        accept,
        accept4,
        bind,
        connect,
        getpeername,
        getsockname,
        getsockopt,
        iovec,
        listen,
        msghdr,
        recv,
        recvmsg,
        recvfrom,
        send,
        sendmsg,
        sendto,
        setsockopt,
        shutdown,
        sockatmark,
        socket,
        socketaddr,
        socketpair,
    )


def bring_in_libc_sys_stat():
    from libc.sys.stat import (
        chmod,
        fchmod,
        fchmodat,
        fstat,
        fstatat,
        futimens,
        futimes,
        futimesat,
        lstat,
        lutimes,
        mkdir,
        mkdirat,
        mkfifo,
        mknod,
        mknodat,
        Stat,
        stat,
        timespec,
        timeval,
        umask,
        utimbuf,
        utime,
        utimensat,
        utimes,
    )

    from libc.sys.times import (
        times,
        tms,
    )


def bring_in_libc_sys_mqueue():
    from libc.sys.mqueue import (
        MqAttr,
        mq_close,
        mq_getattr,
        mq_open,
        mq_receive,
        mq_send,
        mq_setattr,
        mq_timedreceive,
        mq_timedsend,
        mq_unlink,
    )


def bring_in_libc_sys_statvfs():
    from libc.sys.statvfs import (
        Statvfs,
        fstatvfs,
        statvfs,
    )


def bring_in_libc_sys_utsname():
    from libc.sys.utsname import (
        Utsname,
        uname,
    )


def bring_in_libc_sys_wait():
    from libc.sys.wait import (
        CLD_DUMPED,
        CLD_EXITED,
        CLD_KILLED,
        P_ALL,
        P_PGID,
        P_PID,
        WCONTINUED,
        WCOREDUMP,
        WEXITSTATUS,
        WEXITED,
        WIFEXITED,
        WIFSIGNALED,
        WIFSTOPPED,
        WNOHANG,
        WNOWAIT,
        WSTOPPED,
        WSTOPSIG,
        WTERMSIG,
        WUNTRACED,
        rusage,
        wait,
        wait3,
        wait4,
        waitid,
        waitpid,
    )


def bring_in_libc_time():
    from libc.time import (
        adjtime,
        asctime,
        asctime_r,
        clock,
        clock_adjtime,
        clock_getres,
        clock_gettime,
        CLOCK_MONOTONIC,
        CLOCK_REALTIME,
        clock_settime,
        CLOCKS_PER_SEC,
        ctime,
        ctime_r,
        difftime,
        getdate_r,
        getitimer,
        gettimeofday,
        gmtime,
        gmtime_r,
        ITIMER_PROF,
        ITIMER_REAL,
        ITIMER_VIRTUAL,
        itimerval,
        localtime,
        localtime_r,
        mktime,
        nanosleep,
        setitimer,
        strftime,
        strftime_l,
        strptime,
        strptime_l,
        time,
        TIME_UTC,
        timegm,
        timelocal,
        timespec,
        timespec_get,
        timespec_getres,
        tm,
        tzset,
    )


def bring_in_libc_unistd():
    from libc.unistd import (
        _exit,
        access,
        alarm,
        brk,
        chdir,
        chown,
        close,
        dup,
        dup2,
        dup3,
        endusershell,
        execl,
        execle,
        execlp,
        execv,
        execve,
        execvp,
        fchdir,
        fchown,
        fchownat,
        fork,
        fpathconf,
        fsync,
        ftruncate,
        getcwd,
        getdomainname,
        getdtablesize,
        getegid,
        geteuid,
        getgid,
        getgroups,
        gethostid,
        gethostname,
        getlogin,
        getlogin_r,
        getopt,
        getpagesize,
        getpgid,
        getpgrp,
        getpid,
        getppid,
        getpw,
        getsid,
        gettid,
        getuid,
        getusershell,
        getwd,
        isatty,
        lchmod,
        lchown,
        link,
        linkat,
        lseek,
        mount,
        nice,
        pause,
        pipe,
        pread,
        profil,
        pwrite,
        read,
        readlink,
        readlinkat,
        readv,
        revoke,
        rmdir,
        sbrk,
        SC_PAGESIZE,
        setegid,
        seteuid,
        setgid,
        setgroups,
        setlogin,
        setpgid,
        setregid,
        setreuid,
        setsid,
        settimeofday,
        setuid,
        setusershell,
        sleep,
        swab,
        symlink,
        symlinkat,
        sync,
        SYS_getpid,
        syscall,
        sysconf,
        tcgetpgrp,
        tcsetpgrp,
        truncate,
        ttyname,
        ttyname_r,
        ttyslot,
        ualarm,
        umount,
        umount2,
        unlink,
        unlinkat,
        usleep,
        write,
        writev,
    )


def bring_in_libc_utmpx():
    from libc.utmpx import (
        EMPTY,
        UTMPX_BYTES,
        UTMPX_SLOTS,
        UT_HOST_OFFSET,
        UT_ID_OFFSET,
        UT_LINE_OFFSET,
        UT_PID_OFFSET,
        UT_TYPE_OFFSET,
        UT_USER_OFFSET,
        endutxent,
        getutxent,
        getutxid,
        getutxline,
        pututxline,
        setutxent,
        utmpx,
        utmpxname,
    )


def bring_in_libc_uchar():
    from libc.uchar import (
        c16rtomb,
        c32rtomb,
        mbrtoc16,
        mbrtoc32,
    )


def bring_in_libc_wchar():
    from libc.wchar import (
        btowc,
        fgetwc,
        fgetwc_unlocked,
        fgetws,
        fgetws_unlocked,
        fputwc,
        fputwc_unlocked,
        fputws,
        fputws_unlocked,
        fwide,
        fwprintf,
        fwscanf,
        getwc,
        getwc_unlocked,
        getwchar,
        iswalnum,
        iswalnum_l,
        iswalpha,
        iswalpha_l,
        iswblank,
        iswblank_l,
        iswcntrl,
        iswcntrl_l,
        iswdigit,
        iswdigit_l,
        iswgraph,
        iswgraph_l,
        iswlower,
        iswlower_l,
        iswprint,
        iswprint_l,
        iswpunct,
        iswpunct_l,
        iswspace,
        iswspace_l,
        iswupper,
        iswupper_l,
        iswxdigit,
        iswxdigit_l,
        mbrlen,
        mbrtowc,
        mbsinit,
        mbsnrtowcs,
        mbsrtowcs,
        mbstate_t,
        mbstowcs,
        open_wmemstream,
        putwc,
        putwc_unlocked,
        putwchar,
        swscanf,
        towlower,
        towlower_l,
        towupper,
        towupper_l,
        ungetwc,
        wcpcpy,
        wcpncpy,
        wcrtomb,
        wcscasecmp,
        wcscasecmp_l,
        wcscat,
        wcschr,
        wcschrnul,
        wcscmp,
        wcscoll,
        wcscoll_l,
        wcscpy,
        wcscspn,
        wcsdup,
        wcsftime,
        wcsftime_l,
        wcslen,
        wcsncasecmp,
        wcsncasecmp_l,
        wcsncat,
        wcsncmp,
        wcsncpy,
        wcsnrtombs,
        wcsrchr,
        wcsrtombs,
        wcsspn,
        wcsstr,
        wcstod,
        wcstod_l,
        wcstof,
        wcstof_l,
        wcstok,
        wcstol,
        wcstol_l,
        wcstoll,
        wcstoll_l,
        wcstombs,
        wcstoq,
        wcstoul,
        wcstoul_l,
        wcstoull,
        wcstoull_l,
        wcstouq,
        wcswcs,
        wcswidth,
        wcsxfrm,
        wcsxfrm_l,
        wctob,
        wcwidth,
        WEOF,
        wmemchr,
        wmemcmp,
        wmemcpy,
        wmemmove,
        wmempcpy,
        wmemset,
        wprintf,
        wscanf,
    )


def bring_in_libc_wordexp():
    from libc.wordexp import (
        WRDE_APPEND,
        WRDE_DOOFFS,
        WRDE_NOCMD,
        wordfree,
        wordexp,
        wordexp_t,
    )


def bring_in_libc_wctype():
    from libc.wctype import (
        iswctype,
        iswctype_l,
        towctrans,
        towctrans_l,
        wctrans,
        wctrans_l,
        wctype,
        wctype_l,
    )


def main() raises:
    bring_in_libc_complex()
    bring_in_libc_aio()
    bring_in_libc_ctype()
    bring_in_libc_dirent()
    bring_in_libc_dlfcn()
    bring_in_libc_errno()
    bring_in_libc_fcntl()
    bring_in_libc_fenv()
    bring_in_libc_file()
    bring_in_libc_float()
    bring_in_libc_fnmatch()
    bring_in_libc_glob()
    bring_in_libc_getopt()
    bring_in_libc_fstab()
    bring_in_libc_termios()
    bring_in_libc_mutex()
    bring_in_libc_sync()
    bring_in_libc_grp()
    bring_in_libc_iconv()
    bring_in_libc_ifaddrs()
    bring_in_libc_inttypes()
    bring_in_libc_langinfo()
    bring_in_libc_libgen()
    bring_in_libc_limits()
    bring_in_libc_locale()
    bring_in_libc_logging()
    bring_in_libc_math()
    bring_in_libc_netdb()
    bring_in_libc_netif()
    bring_in_libc_network()
    bring_in_libc_poll()
    bring_in_libc_pthread()
    bring_in_libc_pwd()
    bring_in_libc_regex()
    bring_in_libc_sched()
    bring_in_libc_search()
    bring_in_libc_setjmp()
    bring_in_libc_signal()
    bring_in_libc_stdio()
    bring_in_libc_spawn()
    bring_in_libc_stdlib()
    bring_in_libc_string()
    bring_in_libc_sys_auxv()
    bring_in_libc_sys_eventfd()
    bring_in_libc_sys_inotify()
    bring_in_libc_sys_sigqueue()
    bring_in_libc_sys_timer()
    bring_in_libc_sys_epoll()
    bring_in_libc_uchar()
    bring_in_libc_sys_ipc()
    bring_in_libc_sys_mman()
    bring_in_libc_sys_msg()
    bring_in_libc_sys_prctl()
    bring_in_libc_sys_random()
    bring_in_libc_sys_resource()
    bring_in_libc_sys_select()
    bring_in_libc_sys_sem()
    bring_in_libc_sys_sendfile()
    bring_in_libc_sys_shm()
    bring_in_libc_sys_socket()
    bring_in_libc_sys_stat()
    bring_in_libc_sys_statvfs()
    bring_in_libc_sys_mqueue()
    bring_in_libc_sys_utsname()
    bring_in_libc_sys_wait()
    bring_in_libc_sys_un()
    bring_in_libc_tcp()
    bring_in_libc_time()
    bring_in_libc_unistd()
    bring_in_libc_wchar()
    bring_in_libc_wordexp()
    bring_in_libc_utmpx()
    bring_in_libc_wctype()
    print("test_import_all: ok")
