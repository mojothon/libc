from std.memory.alloc import unsafe_alloc
from std.sys import CompilationTarget
from std.testing import assert_equal, assert_true

from libc.utils import string_to_char_ptr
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
    fdim,
    fdimf,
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
    frexp,
    frexpf,
    gamma,
    gammaf,
    hypot,
    hypotf,
    ilogb,
    ilogbf,
    j0,
    j1,
    jn,
    labs,
    ldexp,
    ldexpf,
    ldiv,
    lgamma,
    lgamma_r,
    lgammaf,
    lgammaf_r,
    llabs,
    lldiv,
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
    rintf,
    round,
    roundf,
    scalbln,
    scalblnf,
    scalbn,
    scalbnf,
    sin,
    sincos,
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
    canonicalize,
    canonicalizef,
    exp10,
    exp10f,
    fmaxmag,
    fmaxmagf,
    fminmag,
    fminmagf,
    getpayload,
    getpayloadf,
    nextdown,
    nextdownf,
    nextup,
    nextupf,
    roundeven,
    roundevenf,
    setpayload,
    setpayloadf,
    setpayloadsig,
    setpayloadsigf,
    totalorder,
    totalorderf,
    totalordermag,
    totalordermagf,
)
from libc.math import fabs
from libc.math import (
    j0f,
    j1f,
    jnf,
    y0f,
    y1f,
    ynf,
    sincosf,
    fmaximum,
    fmaximumf,
    fmaximum_num,
    fmaximum_numf,
    fmaximum_mag,
    fmaximum_magf,
    fmaximum_mag_num,
    fmaximum_mag_numf,
    fminimum,
    fminimumf,
    fminimum_num,
    fminimum_numf,
    fminimum_mag,
    fminimum_magf,
    fminimum_mag_num,
    fminimum_mag_numf,
)


def test_abs() raises:
    assert_equal(abs(-42), 42)
    assert_equal(abs(42), 42)


def test_sqrt_and_rounding() raises:
    # Every one of these was `answer - expected < epsilon`, which is true of
    # every answer below the expected one: `fabs(-2.5)` answers 2.5 and so does
    # the `ceil` three lines down, and `ceil(2.1)` answered by `fabs` is 2.1,
    # which is under 3 by more than the epsilon allows for. The distance is
    # what is asked for, and a distance has no sign.
    assert_true(fabs(sqrt(16.0) - 4.0) < 1e-12)
    assert_true(fabs(fabs(-2.5) - 2.5) < 1e-12)
    assert_true(fabs(ceil(2.1) - 3.0) < 1e-12)
    assert_true(fabs(floor(2.9) - 2.0) < 1e-12)


def test_pow() raises:
    # `x - expected < epsilon` is true of every x below expected, which is what
    # a binding handing the two over swapped answers: 10 to the 2 is 100, and
    # 100 - 1024 is well under 1e-6.
    assert_true(fabs(Float64(powf(2.0, 10.0)) - 1024.0) < 1e-6)


def test_the_right_symbol_is_called() raises:
    # `fabs` used to call `fabsl`, `fmod` called `fmodl`, `fdimf` called `fdim`
    # and `erf` called `erff`: one letter apart, and `erf(1.0)` came back as 1.0
    # instead of 0.8427. `atan2` was declared with a single argument.
    assert_equal(fabs(-3.5), 3.5, "fabs is fabs")
    assert_equal(fmod(10.5, 3.0), 1.5, "fmod is fmod")
    assert_equal(fdimf(5.0, 2.0), 3.0, "fdimf is fdimf")
    assert_true(erf(1.0) > 0.84 and erf(1.0) < 0.85, "erf(1) is about 0.8427")
    assert_true(
        atan2(1.0, 1.0) > 0.785398 and atan2(1.0, 1.0) < 0.785399,
        "atan2(1, 1) is a quarter of pi",
    )
    # On the diagonal the two arguments are the same number and the answer is
    # the same either way round. Off it, the sign of the answer is the sign of
    # the first argument: three quarters of pi, and the same below zero.
    assert_true(
        atan2(1.0, -1.0) > 2.35619 and atan2(1.0, -1.0) < 2.35620,
        "atan2(1, -1) is three quarters of pi",
    )
    assert_true(
        atan2(-1.0, 1.0) > -0.785399 and atan2(-1.0, 1.0) < -0.785398,
        "and atan2(-1, 1) is a quarter of pi the other side of zero",
    )


def test_remquo() raises:
    """`remquo` takes a pointer to write the quotient into."""
    var quo = unsafe_alloc[Int32](1)
    quo.unsafe_offset(0)[] = 0

    var remainder = remquo(3.0, 2.0, quo)

    # 3 / 2 is 2 to the nearest, with -1 left over. What matters here is
    # that the quotient comes back through the pointer, which it cannot do
    # while the binding declares it as an `Int32`.
    assert_equal(quo.unsafe_offset(0)[], 2, "the quotient is written out")
    assert_true(
        remainder == 1.0 or remainder == -1.0, "the remainder is 3 - 2 * 2"
    )


def test_arguments_in_order() raises:
    """Two arguments of the same type can be handed over in the wrong order
    and nothing says so: it still compiles, still matches the prototype and
    still returns a number. Each of these is asked for something that only
    comes out one way round.
    """
    # Two to the tenth is exact in binary, and a bound from above alone is
    # nothing: `fmod(2, 10)` answers 2, which is under 1024 and passes it.
    assert_true(pow(2.0, 10.0) == 1024.0, "2 to the 10, not 10 squared")
    assert_true((copysign(1.0, -1.0) + 1.0) < 1e-12, "the sign comes second")

    var after = nextafter(1.0, 4.0)
    assert_true(after > 1.0, "nextafter steps away from the first")
    assert_true(after < 4.0, "and toward the second")
    # Both bounds are answered by a step in either direction, and so is a step
    # from either end, so what is asked for is the size of the step: one ulp
    # past the argument that is stepped away from, which is 1 past the one and
    # under the four the other way round.
    assert_true(fabs(after - 1.0) < 1e-15, "one step, not a jump")
    assert_true(
        fabs(4.0 - nextafter(4.0, 1.0)) < 1e-15,
        "and the same from the other end",
    )

    assert_true(
        fabs(fma(2.0, 3.0, 4.0) - 10.0) < 1e-9, "2*3+4, the 4 added last"
    )
    assert_true(fdim(1.0, 4.0) == 0.0, "the positive difference, or zero")
    assert_true(
        fabs(fdim(4.0, 1.0) - 3.0) < 1e-12, "which is not the same both ways"
    )
    # A distance again: `fmod(3, 4)` answers 3, and 3 - 5 is under 1e-9.
    assert_true(fabs(hypot(3.0, 4.0) - 5.0) < 1e-9, "a 3-4-5 triangle")

    var d = ldiv(10, 3)
    assert_equal(d.quot, 3, "10 over 3 goes 3 times")
    assert_equal(d.rem, 1, "with 1 left over")
    var ld = lldiv(10, 3)
    assert_equal(ld.quot, 3, "and the long long one")
    assert_equal(ld.rem, 1, "with 1 left over too")


def test_nan() raises:
    """`nan` takes its tag as a string, not as a byte."""
    var tag = unsafe_alloc[UInt8](1)
    tag.unsafe_offset(0)[] = 0

    var value = nan(tag)
    assert_true(value != value, "a NaN is not equal to itself")


def test_trigonometry() raises:
    """Not one of the sines, cosines or tangents had been called, nor
    their inverses, nor the hyperbolic ones, and each has the same name
    as the one twice its size.

    They are each asked about a half, and that is the point of the
    function: at nothing, six of these answer nothing and two answer
    one, so every one of the twelve could be answered by `fabs` and the
    suite would not know -- which is where they all stood. At a half they
    answer twelve different numbers, none of them a half, and a call
    pointed at its neighbour answers the neighbour's number instead.
    """
    assert_true(
        fabs(sin(0.5) - 0.479425538604203) < 1e-12, "the sine of a half"
    )
    assert_true(fabs(Float64(sinf(0.5)) - 0.479425538604203) < 1e-6)
    assert_true(fabs(cos(0.5) - 0.8775825618903728) < 1e-12, "the cosine")
    assert_true(fabs(Float64(cosf(0.5)) - 0.8775825618903728) < 1e-6)
    assert_true(fabs(tan(0.5) - 0.5463024898437905) < 1e-12, "the tangent")
    assert_true(fabs(Float64(tanf(0.5)) - 0.5463024898437905) < 1e-6)

    assert_true(fabs(asin(0.5) - 0.5235987755982989) < 1e-12, "and back")
    assert_true(fabs(Float64(asinf(0.5)) - 0.5235987755982989) < 1e-6)
    assert_true(fabs(acos(0.5) - 1.0471975511965979) < 1e-12)
    assert_true(fabs(Float64(acosf(0.5)) - 1.0471975511965979) < 1e-6)
    assert_true(fabs(atan(0.5) - 0.4636476090008061) < 1e-12)
    assert_true(fabs(Float64(atanf(0.5)) - 0.4636476090008061) < 1e-6)

    assert_true(fabs(sinh(0.5) - 0.5210953054937474) < 1e-12, "the hyperbolic")
    assert_true(fabs(Float64(sinhf(0.5)) - 0.5210953054937474) < 1e-6)
    assert_true(fabs(cosh(0.5) - 1.1276259652063807) < 1e-12)
    assert_true(fabs(Float64(coshf(0.5)) - 1.1276259652063807) < 1e-6)
    assert_true(fabs(tanh(0.5) - 0.46211715726000974) < 1e-12)
    assert_true(fabs(Float64(tanhf(0.5)) - 0.46211715726000974) < 1e-6)

    assert_true(fabs(asinh(0.5) - 0.48121182505960347) < 1e-12, "and back")
    assert_true(fabs(Float64(asinhf(0.5)) - 0.48121182505960347) < 1e-6)
    # `acosh` starts at one, which is why this one is asked at two.
    assert_true(fabs(acosh(2.0) - 1.3169578969248166) < 1e-12)
    assert_true(fabs(Float64(acoshf(2.0)) - 1.3169578969248166) < 1e-6)
    assert_true(fabs(atanh(0.5) - 0.5493061443340548) < 1e-12)
    assert_true(fabs(Float64(atanhf(0.5)) - 0.5493061443340548) < 1e-6)


def test_exponentials_and_logarithms() raises:
    """What each of these is the inverse of is what says which one it
    is: `log2` answers in twos where `log10` answers in tens, and
    `expm1` and `log1p` are the two that stay honest next to nothing,
    which is where a plain `exp` minus one loses its answer.
    """
    assert_true(fabs(exp(0.0) - 1.0) < 1e-12)
    assert_true(fabs(Float64(expf(0.0)) - 1.0) < 1e-6)
    # At nothing, `expm1` answers nothing and so does `log1p` -- and so does
    # every other function that is zero at zero. At a half they answer two
    # different numbers, neither of them the argument.
    assert_true(fabs(expm1(0.5) - 0.6487212707001282) < 1e-12)
    assert_true(fabs(Float64(expm1f(0.5)) - 0.6487212707001282) < 1e-6)

    assert_true(fabs(log(1.0) - 0.0) < 1e-12)
    assert_true(fabs(Float64(logf(1.0)) - 0.0) < 1e-6)
    assert_true(fabs(log2(2.0) - 1.0) < 1e-12)
    assert_true(fabs(Float64(log2f(2.0)) - 1.0) < 1e-6)
    assert_true(fabs(log10(100.0) - 2.0) < 1e-12)
    assert_true(fabs(Float64(log10f(100.0)) - 2.0) < 1e-6)
    assert_true(fabs(log1p(0.5) - 0.4054651081081644) < 1e-12)
    assert_true(fabs(Float64(log1pf(0.5)) - 0.4054651081081644) < 1e-6)

    assert_true(fabs(Float64(sqrtf(4.0)) - 2.0) < 1e-6)
    assert_true(fabs(cbrt(8.0) - 2.0) < 1e-12)
    assert_true(fabs(Float64(cbrtf(27.0)) - 3.0) < 1e-6)


def test_rounding_and_remainders() raises:
    """These answer with a number near the one they were given, and what
    sets them apart is which way they go when the number is between two:
    up, down, towards nothing, or to the nearest. `copysignf` is here
    because it is the one that takes the size from the first of its two
    and the sign from the second, which is the whole of what it does.
    """
    assert_true(fabs(Float64(ceilf(2.3)) - 3.0) < 1e-6)
    assert_true(fabs(Float64(floorf(2.7)) - 2.0) < 1e-6)
    assert_true(fabs(Float64(roundf(2.5)) - 3.0) < 1e-6)
    assert_true(fabs(Float64(truncf(2.7)) - 2.0) < 1e-6)
    assert_true(fabs(nearbyint(2.4) - 2.0) < 1e-12)
    assert_true(fabs(Float64(nearbyintf(2.6)) - 3.0) < 1e-6)
    assert_true(fabs(Float64(rintf(2.6)) - 3.0) < 1e-6)

    assert_true(fabs(Float64(fabsf(-3.0)) - 3.0) < 1e-6)
    # Five and three rather than one and two: `fmod(x, y)` answers `x` when `x`
    # is under `y`, which is both of one and two, so the smaller of the pair and
    # the remainder of it were the same number.
    assert_true(fabs(fmax(5.0, 3.0) - 5.0) < 1e-12)
    assert_true(fabs(Float64(fmaxf(5.0, 3.0)) - 5.0) < 1e-6)
    assert_true(fabs(fmin(5.0, 3.0) - 3.0) < 1e-12)
    assert_true(fabs(Float64(fminf(5.0, 3.0)) - 3.0) < 1e-6)

    assert_true(fabs(Float64(copysignf(3.0, -1.0)) + 3.0) < 1e-6)
    assert_true(fabs(Float64(copysignf(-3.0, 1.0)) - 3.0) < 1e-6)


def test_the_three_whose_neighbour_was_asked() raises:
    """`roundf` was asked and `round` was not, `remainderf` and `remainder`,
    `erf` and `erff`. Each pair is one declaration in C and two in this
    package, and the second name is the whole of the difference — which is
    exactly what a check here can get wrong without anything noticing, since
    the wrong symbol still links and still answers a number.

    `remainder` is the one worth being careful about: it rounds the quotient
    to nearest rather than truncating it, so 3/2 gives -1 and not 1, and a
    binding that called `fmod` instead would be wrong in a way that looks
    like an arithmetic mistake.
    """
    assert_true(fabs(round(2.5) - 3.0) < 1e-12, "half rounds away from zero")
    assert_true(fabs(round(-2.5) + 3.0) < 1e-12, "and away on the other side")
    assert_true(fabs(round(2.4) - 2.0) < 1e-12, "below half goes down")

    assert_true(
        fabs(remainder(3.0, 2.0) + 1.0) < 1e-12, "the quotient goes to 2"
    )
    assert_true(fabs(remainder(5.0, 3.0) + 1.0) < 1e-12, "5 is 2 * 3 - 1")
    assert_true(
        fabs(Float64(remainderf(3.0, 2.0)) + 1.0) < 1e-6, "float agrees"
    )
    # `fmod` truncates instead, and answers 1 for the same two numbers.
    assert_true(fabs(fmod(3.0, 2.0) - 1.0) < 1e-12, "while fmod does not")
    assert_true(
        fabs(Float64(fmodf(3.0, 2.0)) - 1.0) < 1e-6, "and its float twin"
    )

    assert_true(fabs(Float64(erff(0.0))) < 1e-7, "erf of nothing is nothing")
    assert_true(Float64(erff(1.0)) > 0.84, "and erf of 1 is a little over 0.84")


def test_scaling_and_exponents() raises:
    """`ldexp` takes the number and then the power of two, `frexp` writes
    the power of two where it is told to rather than handing it back,
    and `logb` is the one that says which power of two a number is.
    """
    assert_true(fabs(ldexp(3.0, 2) - 12.0) < 1e-12)
    assert_true(fabs(Float64(ldexpf(3.0, 2)) - 12.0) < 1e-6)
    assert_true(fabs(scalbn(3.0, 2) - 12.0) < 1e-12)
    assert_true(fabs(Float64(scalbnf(3.0, 2)) - 12.0) < 1e-6)
    assert_true(fabs(scalbln(3.0, 2) - 12.0) < 1e-12)
    assert_true(fabs(Float64(scalblnf(3.0, 2)) - 12.0) < 1e-6)

    var power = unsafe_alloc[Int32](1)
    assert_true(fabs(frexp(8.0, power) - 0.5) < 1e-12)
    assert_equal(
        power.unsafe_offset(0)[], 4, "frexp writes the two where it was told"
    )
    assert_true(fabs(Float64(frexpf(8.0, power)) - 0.5) < 1e-6)
    assert_equal(power.unsafe_offset(0)[], 4, "and so does frexpf")
    power.unsafe_free()

    var whole = unsafe_alloc[Float64](1)
    assert_true(fabs(modf(2.75, whole) - 0.75) < 1e-12)
    assert_true(fabs(whole.unsafe_offset(0)[] - 2.0) < 1e-12)
    whole.unsafe_free()

    var whole_f = unsafe_alloc[Float32](1)
    assert_true(fabs(Float64(modff(2.75, whole_f)) - 0.75) < 1e-6)
    assert_true(fabs(Float64(whole_f.unsafe_offset(0)[]) - 2.0) < 1e-6)
    whole_f.unsafe_free()

    assert_equal(Int(ilogb(8.0)), 3, "ilogb says which power of two")
    assert_equal(Int(ilogbf(8.0)), 3, "and so does ilogbf")
    assert_true(fabs(logb(8.0) - 3.0) < 1e-12)
    assert_true(fabs(Float64(logbf(8.0)) - 3.0) < 1e-6)


def test_the_two_that_are_not_symmetric() raises:
    """`atan2f` is given the y and then the x, which is not the order
    anybody writes them in; `nextafterf` goes from the first towards the
    second; `remainderf` is what is left of the first after the second;
    and `fmaf` multiplies the first two and adds the third.
    """
    assert_true(fabs(Float64(atan2f(1.0, 0.0)) - 1.5707963267948966) < 1e-6)
    assert_true(fabs(Float64(atan2f(0.0, 1.0)) - 0.0) < 1e-6)

    # A bound on each side is answered by a step from either end, so what is
    # asked is the size of the step: the closest float to one, in each
    # direction, and it is nowhere near the other argument.
    assert_true(
        fabs(Float64(nextafterf(1.0, 4.0)) - 1.0) < 1e-6,
        "nextafterf steps one ulp up from the first",
    )
    assert_true(
        fabs(1.0 - Float64(nextafterf(1.0, 0.0))) < 1e-6,
        "and one ulp down towards nothing",
    )

    assert_true(fabs(Float64(remainderf(7.0, 3.0)) - 1.0) < 1e-6)
    assert_true(fabs(Float64(fmodf(7.0, 3.0)) - 1.0) < 1e-6)
    assert_true(fabs(Float64(hypotf(3.0, 4.0)) - 5.0) < 1e-6)
    assert_true(fabs(Float64(fmaf(2.0, 3.0, 4.0)) - 10.0) < 1e-6)


def test_the_gamma_functions() raises:
    """`tgamma` is the factorial moved along by one and `lgamma` is its
    logarithm, which is the one that does not overflow. `gamma` is
    another name for `lgamma`, and the two ending in `_r` write the sign
    where they are told to rather than leaving it somewhere of libc's
    own choosing.
    """
    assert_true(fabs(tgamma(5.0) - 24.0) < 1e-12)
    assert_true(fabs(Float64(tgammaf(5.0)) - 24.0) < 1e-6)
    assert_true(fabs(lgamma(5.0) - 3.1780538303479458) < 1e-12)
    assert_true(fabs(Float64(lgammaf(5.0)) - 3.1780538303479458) < 1e-6)
    assert_true(fabs(gamma(5.0) - 3.1780538303479458) < 1e-12)
    assert_true(fabs(Float64(gammaf(5.0)) - 3.1780538303479458) < 1e-6)

    var sign = unsafe_alloc[Int32](1)
    assert_true(fabs(lgamma_r(5.0, sign) - 3.1780538303479458) < 1e-12)
    assert_equal(
        sign.unsafe_offset(0)[], 1, "lgamma_r writes the sign where it was told"
    )
    assert_true(fabs(Float64(lgammaf_r(5.0, sign)) - 3.1780538303479458) < 1e-6)
    assert_equal(sign.unsafe_offset(0)[], 1, "and so does lgammaf_r")
    sign.unsafe_free()


def test_nanf_and_the_absolute_values() raises:
    var tag = string_to_char_ptr("")
    var nothing = nanf(tag)
    assert_true(
        Float64(nothing) != Float64(nothing),
        "nanf hands back a thing that is not equal to itself",
    )
    tag.unsafe_free()

    assert_equal(Int(labs(-5)), 5, "labs takes the sign away")
    assert_equal(Int(llabs(-5)), 5, "and so does llabs")


def test_trunc_takes_the_fraction_towards_zero() raises:
    """`trunc` takes the fraction away and leaves the whole, and takes
    it towards zero, which is what sets it apart from `floor`: what
    `floor` makes of -2.7 is -3 and what `trunc` makes of it is -2.
    """
    assert_equal(trunc(2.7), 2.0, "trunc takes the fraction off 2.7")
    assert_equal(
        trunc(-2.7), -2.0, "and off -2.7, towards zero rather than downwards"
    )
    assert_equal(trunc(0.0), 0.0, "and leaves nothing as it found it")


def test_remquof_keeps_the_quotient() raises:
    """`remquof` is `remainderf` with the quotient kept as well and
    put where it is pointed. The quotient is not the whole of it — a
    few bits and the sign are all that is promised — but the two of
    them still have to come back to the number that went in, and that
    is what is asked of them here.
    """
    var quotient = unsafe_alloc[Int32](1)
    quotient.unsafe_offset(0)[] = 0
    var left = remquof(5.0, 3.0, quotient)

    assert_true(
        fabs(Float64(left) + Float64(Int(quotient.unsafe_load())) * 3.0 - 5.0)
        < 0.001,
        "the remainder and the quotient come back to five",
    )
    assert_true(
        fabs(Float64(left)) <= 1.5,
        "and the remainder is no more than half of three",
    )
    quotient.unsafe_free()


def test_the_four_that_round_a_double_to_a_whole_number() raises:
    """`lround`, `llround`, `lrint` and `llrint` each take a double
    and hand back a whole number.

    What is asked of them is a number that is not halfway between
    two: two and a bit rounds down whatever the rule for halfway
    cases is, so the four of them agree, and agree with two. A
    number just short of three rounds up the same way, and a
    negative one comes back negative.

    Halfway cases are left alone on purpose. `lround` takes 2.5 to
    3 and `lrint` takes it to 2, neither being wrong, and which of
    them a test can expect of the other is not a thing worth
    writing down.

    What these four answer with is a whole number, so what is asked
    of them can be asked exactly, with no room for nearly.
    """
    # At a half the two disagree, which is the only place they do: rounding
    # by the mode in force goes to the even number and `lround` goes away from
    # zero, so `lround(2.5)` is 3 and `lrint(2.5)` is 2.
    assert_equal(lround(2.5), 3, "a half rounds away from zero")
    assert_equal(llround(2.5), 3, "and asked for a long long")
    assert_equal(lrint(2.5), 2, "while the mode in force goes to the even one")
    assert_equal(llrint(2.5), 2, "and so it does asked for a long long")

    assert_equal(lround(2.4), 2, "two and a bit rounds to two")
    assert_equal(llround(2.4), 2, "and so it does asked for a long long")
    assert_equal(lrint(2.4), 2, "and asked by the way rounding is set")
    assert_equal(llrint(2.4), 2, "and so it does asked for a long long")

    assert_equal(lround(2.6), 3, "two and most of a bit rounds to three")
    assert_equal(llround(2.6), 3, "and so it does asked for a long long")
    assert_equal(lrint(2.6), 3, "and asked by the way rounding is set")
    assert_equal(llrint(2.6), 3, "and so it does asked for a long long")

    assert_equal(
        lround(-2.6), -3, "and minus two and most of a bit to minus three"
    )
    assert_equal(llround(-2.6), -3, "and so it does asked for a long long")
    assert_equal(lrint(-2.6), -3, "and asked by the way rounding is set")
    assert_equal(llrint(-2.6), -3, "and so it does asked for a long long")


def test_the_four_that_round_a_float_to_a_whole_number() raises:
    """`lrintf`, `llrintf`, `lroundf` and `llroundf` do what `lrint`,
    `llrint`, `lround` and `llround` do, on a float instead of a
    double.

    The first thing asked of them is a number that is not halfway
    between two, for the same reason as before: two and a bit rounds
    down whatever the rule for halfway cases is, so the four agree
    without being asked which way they would have gone.

    The halfway cases are then asked of `lroundf` and `llroundf`
    alone, and this is the part that pins down which symbol is behind
    the name. Two and a half goes to three, and minus two and a half
    to minus three, because that is the rule these two keep whatever
    the rounding mode says. `lrintf` and `llrintf` answer two to the
    same question, so a binding that had reached either of them would
    be caught here, and by nothing else.
    """
    assert_equal(lrintf(2.4), 2, "two and a bit rounds to two")
    assert_equal(llrintf(2.4), 2, "and so it does asked for a long long")
    assert_equal(lroundf(2.4), 2, "and asked without the rounding mode")
    assert_equal(llroundf(2.4), 2, "and so it does asked for a long long")

    assert_equal(lrintf(2.6), 3, "two and most of a bit rounds to three")
    assert_equal(llrintf(2.6), 3, "and so it does asked for a long long")
    assert_equal(lroundf(2.6), 3, "and asked without the rounding mode")
    assert_equal(llroundf(2.6), 3, "and so it does asked for a long long")

    assert_equal(lrintf(-2.6), -3, "and minus two and most of a bit likewise")
    assert_equal(llrintf(-2.6), -3, "and so it does asked for a long long")
    assert_equal(lroundf(-2.6), -3, "and asked without the rounding mode")
    assert_equal(llroundf(-2.6), -3, "and so it does asked for a long long")

    assert_equal(lroundf(2.5), 3, "two and a half goes away from zero")
    assert_equal(llroundf(2.5), 3, "and so it does asked for a long long")
    assert_equal(lroundf(-2.5), -3, "and minus two and a half the other way")
    assert_equal(llroundf(-2.5), -3, "and so it does asked for a long long")


def test_the_bessel_functions_and_two_to_a_power() raises:
    """Eight calls the header had and the package did not, all of them in
    the one place.

    What makes the six Bessel ones worth asking is that they can be
    checked against each other rather than against a table: `jn(0, x)`
    and `jn(1, x)` are `j0(x)` and `j1(x)`, and `jn(2, x)` is what
    those two say it is by the recurrence J_2(x) = 2 J_1(x) / x -
    J_0(x). A binding that swapped the order and the argument would
    answer `jn(1, 2.0)` and fail, and so would one wired to a different
    Bessel call. The second kind is a separate family that obeys the
    same recurrence, so `y0`, `y1` and `yn` are pinned the same way and
    against the first kind from the other side.

    `exp2` is the one place a number can be written down: a whole
    power of two is exact, so 1024 and 0.125 are comparisons rather
    than approximations.
    """
    assert_equal(exp2(10.0), 1024.0, "two to the tenth is exact")
    assert_equal(exp2(-3.0), 0.125, "and so is a negative whole power")
    assert_equal(Float64(exp2f(10.0)), 1024.0, "and the float spelling too")

    assert_equal(j0(0.0), 1.0, "J_0(0) is one")
    assert_equal(j1(0.0), 0.0, "and J_1(0) is zero")

    var x = 1.0
    assert_true(
        fabs(jn(0, x) - j0(x)) < 1e-12,
        "order zero is the same function as j0",
    )
    assert_true(
        fabs(jn(1, x) - j1(x)) < 1e-12,
        "and order one the same as j1",
    )

    var from_the_recurrence = 2.0 * j1(x) / x - j0(x)
    assert_true(
        fabs(jn(2, x) - from_the_recurrence) < 1e-12,
        "order two is what its two neighbours say it is",
    )
    assert_true(
        fabs(jn(2, x) - jn(1, 2.0)) > 1e-3,
        "and is not the answer to the question with the arguments swapped",
    )

    assert_true(fabs(y0(x) - j0(x)) > 0.1, "Y_0 is not J_0")
    assert_true(fabs(y1(x) - j1(x)) > 0.1, "nor is Y_1 J_1")
    var y_from_the_recurrence = 2.0 * y1(x) / x - y0(x)
    assert_true(
        fabs(yn(2, x) - y_from_the_recurrence) < 1e-12,
        "and the second kind obeys the same recurrence",
    )


def test_the_other_half_of_the_error_function() raises:
    """The four calls in `<math.h>` that make up the error function,
    pinned against each other rather than against a table.

    `erf` and `erff` were here before this, and their complementary
    halves were not. Nothing here needs a value written down from the
    library: erf(x) + erfc(x) is 1, and because erf is odd,
    erfc(-x) + erfc(x) is 2. A binding wired to `erf` instead of the
    complement would answer 0 to the first of those, and to the
    second would answer 0 as well. The float pair agrees only to
    single precision, which is why that one has a float-sized
    tolerance rather than an exact comparison.
    """
    assert_equal(erfc(0.0), 1.0, "one minus erf(0) is one")
    assert_equal(Float64(erfcf(0.0)), 1.0, "and the float form too")

    assert_true(
        fabs(erf(1.0) + erfc(1.0) - 1.0) < 1e-12,
        "the two halves add up to one",
    )
    assert_true(
        fabs(Float64(erff(1.0)) + Float64(erfcf(1.0)) - 1.0) < 1e-6,
        "and the float halves do too, to single precision",
    )
    assert_true(
        fabs(erfc(-1.0) + erfc(1.0) - 2.0) < 1e-12,
        "erf is odd, so the two sides of zero add up to two",
    )
    assert_true(erfc(3.0) < 1e-4, "and it is nearly nothing at three")


def test_the_sine_and_cosine_together() raises:
    """`sincos` -- one asking writes both the sine and the cosine of
    an angle through the two pointers the caller gives.
    """
    comptime if not CompilationTarget.is_macos():
        var sine = unsafe_alloc[Float64](1)
        var cosine = unsafe_alloc[Float64](1)
        sine.unsafe_offset(0)[] = 0.0
        cosine.unsafe_offset(0)[] = 0.0
        sincos(1.5707963267948966, sine, cosine)
        assert_true(
            fabs(sine.unsafe_offset(0)[] - 1.0) < 1e-12,
            "the sine of a half turn is written out",
        )
        assert_true(
            fabs(cosine.unsafe_offset(0)[]) < 1e-12,
            "and the cosine of the same angle is written out",
        )


def test_the_c23_exponential_rounding_and_neighbours() raises:
    """`exp10`, `roundeven`, `nextup` and `nextdown` and their float halves."""
    comptime if not CompilationTarget.is_macos():
        assert_equal(exp10(2.0), 100.0, "ten to the exponent")
        assert_equal(Float64(exp10f(2.0)), 100.0, "and the float half")
        assert_equal(roundeven(2.5), 2.0, "halfway goes to the even whole")
        assert_equal(roundeven(3.5), 4.0, "the other side of halfway")
        assert_equal(
            Float64(roundevenf(Float32(-2.5))), -2.0, "and for a float"
        )
        assert_true(nextup(1.0) > 1.0, "the next number up is above")
        assert_true(nextdown(1.0) < 1.0, "and the next number down below")
        assert_equal(nextdown(nextup(1.0)), 1.0, "and stepping back returns")
        assert_equal(
            Float64(nextdownf(nextupf(Float32(1.0)))),
            1.0,
            "the same for the float halves",
        )


def test_the_c23_magnitude_choice() raises:
    """`fmaxmag` and `fminmag` choose by magnitude and keep the sign."""
    comptime if not CompilationTarget.is_macos():
        assert_equal(
            fmaxmag(3.0, -3.0),
            3.0,
            "when magnitudes tie the greater number wins, so the order is seen",
        )
        assert_equal(
            fminmag(3.0, -3.0),
            -3.0,
            "and the lesser number wins for the minimum",
        )
        assert_equal(
            fmaxmag(-3.0, 2.0), -3.0, "the greater magnitude keeps its sign"
        )
        assert_equal(
            Float64(fmaxmagf(Float32(-3.0), Float32(2.0))),
            -3.0,
            "and the float half does the same",
        )
        assert_equal(fminmag(-3.0, 2.0), 2.0, "the smaller magnitude wins")
        assert_equal(
            Float64(fminmagf(Float32(-3.0), Float32(2.0))),
            2.0,
            "and so does its float half",
        )


def test_the_c23_canonical_and_payloads() raises:
    """`canonicalize` writes the canonical form, and the `payload` words
    put a payload into a NaN and read it back.
    """
    comptime if not CompilationTarget.is_macos():
        var x = unsafe_alloc[Float64](1)
        var out = unsafe_alloc[Float64](1)
        x[] = 1.5
        out[] = 0.0
        _ = canonicalize(out, x)
        assert_equal(out[], 1.5, "the canonical form is written into the room")
        var xf = unsafe_alloc[Float32](1)
        var outf = unsafe_alloc[Float32](1)
        xf[] = 1.5
        outf[] = 0.0
        _ = canonicalizef(outf, xf)
        assert_equal(Float64(outf[]), 1.5, "and the float half too")
        var num = unsafe_alloc[Float64](1)
        num[] = 0.0
        _ = setpayload(num, 3.0)
        assert_true(num[] != num[], "a quiet NaN is written")
        assert_equal(getpayload(num), 3.0, "and its payload is read back")
        _ = setpayloadsig(num, 5.0)
        assert_equal(
            getpayload(num), 5.0, "a signalling NaN carries its payload"
        )
        var numf = unsafe_alloc[Float32](1)
        numf[] = 0.0
        _ = setpayloadf(numf, 3.0)
        assert_true(numf[] != numf[], "the float half writes a quiet NaN")
        assert_equal(Float64(getpayloadf(numf)), 3.0, "and reads its payload")
        _ = setpayloadsigf(numf, 5.0)
        assert_equal(
            Float64(getpayloadf(numf)),
            5.0,
            "and the signalling NaN's payload",
        )
        num.unsafe_free()
        numf.unsafe_free()
        x.unsafe_free()
        out.unsafe_free()
        xf.unsafe_free()
        outf.unsafe_free()


def test_the_c23_total_order() raises:
    """`totalorder` and `totalordermag` put every float in an order."""
    comptime if not CompilationTarget.is_macos():
        var a = unsafe_alloc[Float64](1)
        var b = unsafe_alloc[Float64](1)
        a[] = 1.0
        b[] = 2.0
        assert_true(totalorder(a, b) != 0, "one comes before two")
        assert_equal(totalorder(b, a), 0, "and two does not come before one")
        a[] = -1.0
        assert_true(
            totalordermag(a, b) != 0, "by magnitude minus one is below two"
        )
        a[] = 1.0
        b[] = -2.0
        assert_true(
            totalordermag(a, b) != 0, "and one is below minus two by magnitude"
        )
        assert_equal(totalordermag(b, a), 0, "but not the other way round")
        var af = unsafe_alloc[Float32](1)
        var bf = unsafe_alloc[Float32](1)
        af[] = 1.0
        bf[] = 2.0
        assert_true(totalorderf(af, bf) != 0, "the float half orders them")
        af[] = -1.0
        assert_true(totalordermagf(af, bf) != 0, "and orders by magnitude")
        a.unsafe_free()
        b.unsafe_free()
        af.unsafe_free()
        bf.unsafe_free()


def test_the_bessel_float_and_extremum_words() raises:
    """The float Bessel words, `sincosf`, and the extremum choices."""
    comptime if not CompilationTarget.is_macos():
        assert_true(fabs(Float64(j0f(Float32(1.0))) - 0.7651977) < 1e-5, "j0f")
        assert_true(fabs(Float64(j1f(Float32(1.0))) - 0.4400506) < 1e-5, "j1f")
        assert_true(
            fabs(Float64(jnf(1, Float32(1.0))) - 0.4400506) < 1e-5, "jnf"
        )
        assert_true(fabs(Float64(y0f(Float32(1.0))) - 0.0882570) < 1e-5, "y0f")
        assert_true(fabs(Float64(y1f(Float32(1.0))) + 0.7812128) < 1e-5, "y1f")
        assert_true(
            fabs(Float64(ynf(1, Float32(1.0))) + 0.7812128) < 1e-5, "ynf"
        )
        var s = unsafe_alloc[Float32](1)
        var c = unsafe_alloc[Float32](1)
        sincosf(Float32(0.5), s, c)
        assert_true(fabs(Float64(s[]) - 0.4794255) < 1e-5, "sine written")
        assert_true(fabs(Float64(c[]) - 0.8775826) < 1e-5, "cosine written")
        s.unsafe_free()
        c.unsafe_free()
        var nan: Float64 = Float64(0.0) / Float64(0.0)
        var nanf: Float32 = Float32(0.0) / Float32(0.0)
        assert_equal(fmaximum(2.0, 3.0), 3.0, "the larger of two")
        assert_true(
            fmaximum(nan, 3.0) != fmaximum(nan, 3.0), "fmaximum keeps a NaN"
        )
        assert_equal(
            Float64(fmaximumf(Float32(2.0), Float32(3.0))), 3.0, "float half"
        )
        assert_equal(fmaximum_num(2.0, 3.0), 3.0, "number rule, no NaN")
        assert_equal(fmaximum_num(nan, 3.0), 3.0, "number rule ignores a NaN")
        assert_equal(
            Float64(fmaximum_numf(Float32(2.0), Float32(3.0))),
            3.0,
            "float half",
        )
        assert_equal(fmaximum_mag(-3.0, 2.0), -3.0, "greater magnitude")
        assert_equal(
            Float64(fmaximum_magf(Float32(-3.0), Float32(2.0))),
            -3.0,
            "float half",
        )
        assert_equal(
            fmaximum_mag_num(nan, -3.0), -3.0, "mag number ignores a NaN"
        )
        assert_equal(
            Float64(fmaximum_mag_numf(Float32(-3.0), Float32(2.0))),
            -3.0,
            "float half",
        )
        assert_equal(fminimum(2.0, 3.0), 2.0, "the smaller of two")
        assert_true(
            fminimum(nan, 3.0) != fminimum(nan, 3.0), "fminimum keeps a NaN"
        )
        assert_equal(
            Float64(fminimumf(Float32(2.0), Float32(3.0))), 2.0, "float half"
        )
        assert_equal(fminimum_num(2.0, 3.0), 2.0, "number rule, no NaN")
        assert_equal(fminimum_num(nan, 3.0), 3.0, "number rule ignores a NaN")
        assert_equal(
            Float64(fminimum_numf(Float32(2.0), Float32(3.0))),
            2.0,
            "float half",
        )
        assert_equal(fminimum_mag(-3.0, 2.0), 2.0, "smaller magnitude")
        assert_equal(
            Float64(fminimum_magf(Float32(-3.0), Float32(2.0))),
            2.0,
            "float half",
        )
        assert_equal(
            fminimum_mag_num(nan, -3.0), -3.0, "mag number ignores a NaN"
        )
        assert_equal(
            Float64(fminimum_mag_numf(Float32(-3.0), Float32(2.0))),
            2.0,
            "float half",
        )


def main() raises:
    test_the_sine_and_cosine_together()
    test_abs()
    test_sqrt_and_rounding()
    test_pow()
    test_the_right_symbol_is_called()
    test_arguments_in_order()
    test_remquo()
    test_trigonometry()
    test_exponentials_and_logarithms()
    test_rounding_and_remainders()
    test_scaling_and_exponents()
    test_the_two_that_are_not_symmetric()
    test_the_gamma_functions()
    test_nanf_and_the_absolute_values()
    test_nan()
    test_trunc_takes_the_fraction_towards_zero()
    test_remquof_keeps_the_quotient()
    test_the_four_that_round_a_double_to_a_whole_number()
    test_the_four_that_round_a_float_to_a_whole_number()
    test_the_three_whose_neighbour_was_asked()
    test_the_bessel_functions_and_two_to_a_power()
    test_the_other_half_of_the_error_function()
    test_the_c23_exponential_rounding_and_neighbours()
    test_the_c23_magnitude_choice()
    test_the_c23_canonical_and_payloads()
    test_the_c23_total_order()
    print("test_math: ok")
    test_the_bessel_float_and_extremum_words()
