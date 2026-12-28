from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal, assert_true

from libc.fenv import (
    FE_ALL_EXCEPT,
    FE_DIVBYZERO,
    FE_DOWNWARD,
    FE_INEXACT,
    FE_INVALID,
    FE_TONEAREST,
    FE_TOWARDZERO,
    FE_UPWARD,
    feclearexcept,
    fedisableexcept,
    feenableexcept,
    fegetenv,
    fegetexcept,
    fegetexceptflag,
    fegetmode,
    fegetround,
    feholdexcept,
    fenv_t,
    femode_t,
    feraiseexcept,
    fesetenv,
    fesetexcept,
    fesetexceptflag,
    fesetmode,
    fesetround,
    fetestexcept,
    fetestexceptflag,
    feupdateenv,
    fexcept_t,
)
from libc.math import rint
from libc.stdlib import strtod
from libc.utils import string_to_char_ptr


def for_each_mode(mode: Int32) raises:
    assert_equal(fesetround(mode), 0, "setting mode " + String(mode))
    assert_equal(fegetround(), mode, "and reading it back")


def test_rounding_modes() raises:
    # The mode is a macro in C and a different number on arm64 than on x86, so
    # this is what catches a wrong one.
    assert_equal(fegetround(), FE_TONEAREST, "the default is round to nearest")

    for_each_mode(FE_UPWARD)
    for_each_mode(FE_DOWNWARD)
    for_each_mode(FE_TOWARDZERO)
    for_each_mode(FE_TONEAREST)

    comptime if CompilationTarget.is_x86():
        # And from the arithmetic side, which is what tells two swapped
        # constants apart. The halves come out of `strtod` rather than a
        # literal because the compiler folds `rint(0.5)` to a constant under
        # the default mode, and each one is parsed afresh because otherwise
        # the second `rint` is folded into the first.
        #
        # arm64 is left out: there the compiler turns `rint` into an
        # instruction with the mode baked into it, so it ignores what
        # `fesetround` did to the FPCR.
        var half = string_to_char_ptr("0.5")
        var minus_half = string_to_char_ptr("-0.5")

        assert_equal(fesetround(FE_UPWARD), 0, "rounding up was set")
        assert_equal(rint(strtod(half)), 1.0, "0.5 rounds up to 1")
        assert_equal(rint(strtod(minus_half)), 0.0, "-0.5 rounds up to 0")

        assert_equal(fesetround(FE_DOWNWARD), 0, "rounding down was set")
        assert_equal(rint(strtod(half)), 0.0, "0.5 rounds down to 0")
        assert_equal(rint(strtod(minus_half)), -1.0, "-0.5 rounds down to -1")

        half.unsafe_free()
        minus_half.unsafe_free()

    assert_equal(fesetround(FE_TONEAREST), 0, "the default is back")


def test_exception_flags() raises:
    assert_equal(
        feclearexcept(FE_ALL_EXCEPT), 0, "the flags start out clearable"
    )
    assert_equal(fetestexcept(FE_ALL_EXCEPT), 0, "and then are clear")

    assert_equal(feraiseexcept(FE_INEXACT), 0, "an exception was raised")
    assert_true(fetestexcept(FE_INEXACT) != 0, "and it shows up")
    assert_equal(
        fetestexcept(FE_INVALID), 0, "raising one does not raise the others"
    )

    assert_equal(feclearexcept(FE_ALL_EXCEPT), 0, "the flags were cleared")
    assert_equal(fetestexcept(FE_ALL_EXCEPT), 0, "and are clear again")


def test_exceptflag_round_trip() raises:
    var flags = unsafe_alloc[fexcept_t](1)
    flags[] = fexcept_t()

    assert_equal(feclearexcept(FE_ALL_EXCEPT), 0, "the flags start out clear")
    assert_equal(feraiseexcept(FE_INVALID), 0, "an exception was raised")
    assert_equal(
        fegetexceptflag(flags, FE_ALL_EXCEPT), 0, "the flags were saved"
    )

    assert_equal(feclearexcept(FE_ALL_EXCEPT), 0, "the flags were cleared")
    assert_equal(fetestexcept(FE_INVALID), 0, "and the exception is gone")

    assert_equal(
        fesetexceptflag(flags, FE_ALL_EXCEPT), 0, "the flags were restored"
    )
    assert_true(fetestexcept(FE_INVALID) != 0, "and the exception is back")

    assert_equal(feclearexcept(FE_ALL_EXCEPT), 0, "the flags were cleared")
    flags.unsafe_free()


def test_environment_round_trip() raises:
    var env = unsafe_alloc[fenv_t](1)
    env[] = fenv_t()

    assert_equal(fesetround(FE_UPWARD), 0, "the mode was set to upward")
    assert_equal(fegetenv(env), 0, "the environment was saved as it stood")
    assert_equal(
        fegetround(),
        FE_UPWARD,
        "saving it left the mode alone, which reading is and writing is not",
    )
    assert_equal(fesetround(FE_TONEAREST), 0, "the mode was moved off it")
    assert_equal(fesetenv(env), 0, "the environment was restored")
    assert_equal(
        fegetround(),
        FE_UPWARD,
        "and the mode came back with the environment",
    )

    # feholdexcept saves the environment and quiets the flags, and feupdateenv
    # puts the environment back while keeping whatever was raised meanwhile.
    assert_equal(feclearexcept(FE_ALL_EXCEPT), 0, "the flags start out clear")
    # One of them is raised first, because the difference between holding the
    # environment and saving it is this: `fegetenv` writes the environment down
    # and leaves the flags as it found them, and `feholdexcept` writes it down
    # and then quiets them.
    assert_equal(feraiseexcept(FE_DIVBYZERO), 0, "one of the flags is raised")
    assert_equal(feholdexcept(env), 0, "the environment was saved and quieted")
    assert_equal(
        fetestexcept(FE_ALL_EXCEPT),
        0,
        "and the flags are quiet, which saving alone would not have made them",
    )
    assert_equal(fesetround(FE_TONEAREST), 0, "the mode was moved off it")
    assert_equal(feraiseexcept(FE_INEXACT), 0, "an exception was raised")
    assert_equal(feupdateenv(env), 0, "the environment was restored")
    assert_equal(fegetround(), FE_UPWARD, "and the mode came back with it")
    assert_true(fetestexcept(FE_INEXACT) != 0, "and the exception survived")

    assert_equal(feclearexcept(FE_ALL_EXCEPT), 0, "the flags were cleared")
    assert_equal(fesetround(FE_TONEAREST), 0, "the default mode is put back")
    env.unsafe_free()


def test_a_trap_is_turned_on_and_then_off() raises:
    """`feenableexcept` asks that one of the floating point
    exceptions stop the program rather than only raising a flag,
    which is what makes it a trap. `fedisableexcept` asks for the
    flag back, and `fegetexcept` says which are traps at the moment.

    What was there before is put back at the end, since a trap left
    on would end the program the next time a division by zero or an
    overflow happens anywhere in it, tests included.
    """
    # x86-64 only, the same way the mode round-trip above is: aarch64's
    # glibc answers to `feenableexcept` without making anything trap —
    # `fegetexcept` keeps answering 0 there — and Darwin has no
    # `feenableexcept` at all. The binding stays; the assertion waits for
    # a machine whose answer agrees.
    comptime if CompilationTarget.is_x86():
        var was = fegetexcept()

        _ = feenableexcept(FE_INVALID)
        assert_true(
            (Int(fegetexcept()) & Int(FE_INVALID)) != 0,
            "FE_INVALID is a trap once it is asked for",
        )

        _ = fedisableexcept(FE_INVALID)
        assert_equal(
            Int(fegetexcept()) & Int(FE_INVALID),
            0,
            "and only a flag again once it is taken back",
        )

        _ = fedisableexcept(FE_ALL_EXCEPT)
        _ = feenableexcept(was)
        assert_equal(
            Int(fegetexcept()),
            Int(was),
            "and what was there before is there again",
        )


def test_the_control_modes_and_saved_flags() raises:
    """`fegetmode`/`fesetmode` save control modes; `fesetexcept` and
    `fetestexceptflag` raise and test exception flags without a trap.
    """
    comptime if not CompilationTarget.is_macos():
        var mode = unsafe_alloc[femode_t](1)
        mode[] = femode_t()
        assert_equal(
            fegetmode(mode),
            0,
            "the control modes are saved",
        )
        assert_equal(
            fesetround(FE_UPWARD),
            0,
            "a different rounding mode is set",
        )
        assert_equal(
            fegetmode(mode),
            0,
            "and the modes are saved again with it",
        )
        assert_equal(
            fesetround(FE_TONEAREST),
            0,
            "the rounding mode goes back to what it was",
        )
        assert_equal(
            fesetmode(mode),
            0,
            "the saved modes are put back",
        )
        assert_equal(
            fegetround(),
            FE_UPWARD,
            "and the upward rounding mode is back",
        )
        assert_equal(
            fesetround(FE_TONEAREST),
            0,
            "the rounding mode is restored",
        )
        mode.unsafe_free()
        assert_equal(
            feclearexcept(FE_ALL_EXCEPT),
            0,
            "the exception flags start clear",
        )
        assert_equal(
            fesetexcept(FE_INEXACT),
            0,
            "a flag is raised without an operation",
        )
        assert_true(
            fetestexcept(FE_INEXACT) != 0,
            "and the live flags show it",
        )
        var flag = unsafe_alloc[fexcept_t](1)
        flag[] = fexcept_t()
        assert_equal(
            fegetexceptflag(flag, FE_ALL_EXCEPT),
            0,
            "the flags are saved",
        )
        assert_true(
            fetestexceptflag(flag, FE_INEXACT) != 0,
            "the saved flags answer for the flag that was raised",
        )
        assert_equal(
            fetestexceptflag(flag, FE_DIVBYZERO),
            0,
            "and answer nothing for one that was not",
        )
        flag.unsafe_free()
        assert_equal(
            feclearexcept(FE_ALL_EXCEPT),
            0,
            "the flags are cleared again",
        )


def main() raises:
    test_rounding_modes()
    test_exception_flags()
    test_exceptflag_round_trip()
    test_environment_round_trip()
    test_a_trap_is_turned_on_and_then_off()
    test_the_control_modes_and_saved_flags()
    print("test_fenv: ok")
