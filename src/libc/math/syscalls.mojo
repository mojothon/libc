from libc.constant import c_int
from libc.utils import null_ptr

# -----------------------------------
# author: llango
# email: rontomai@gmail.com
# github: github.com/llango
# ----------------------------------
from std.sys import CompilationTarget
from std.ffi import external_call
from std.memory import Pointer

from libc.constant import c_ptr

# The integer arithmetic is not this header's: `abs`, `labs`, `ldiv` and
# `lldiv` are declared in `<stdlib.h>` and `imaxabs`/`imaxdiv` in
# `<inttypes.h>`, and they are bound in those modules now. They are
# imported back here because a number being whole is not a reason to send
# a caller to another module for its absolute value -- and because the
# copies that used to be here were a second signature to keep in step,
# with `ldiv` reading `long` in one module and `Int64` in the other.
from libc.inttypes import imaxabs, imaxdiv, imaxdiv_t
from libc.stdlib import abs, labs, ldiv, ldiv_t, lldiv, lldiv_t
from libc.constant import c_uint, c_long


# -------------------------------------------------------
#  计算整数值的绝对值
# -------------------------------------------------------
def llabs(j: Int64) -> Int64:
    """C library <stdlib.h> function `llabs`.

    Link:
        https://man7.org/linux/man-pages/man3/abs.3.html

    Prototype:
        long long llabs(long long j)

    Description:
        Computes the absolute value of j.

    Arguments:
        j: The number for which the absolute value is to be computed.

    Return value:
        The absolute value of j.
    """
    return external_call["llabs", Int64, Int64](j)


# -------------------------------------------------------
#  计算浮点值的绝对值
# -------------------------------------------------------
def fabs(x: Float64) -> Float64:
    """C library <math.h> function `fabs`.

    Link:
        https://man7.org/linux/man-pages/man3/fabs.3.html

    Prototype:
        double fabs(double x)

    Description:
        Computes the absolute value of floating-point number.

    Arguments:
        x: The number for which the absolute value is to be computed.

    Return value:
        Return the absolute value of x. if x is a NaN, A NasN is returned.  If x is -0, +0 is returned.If x is negative infinity or positive infinity, positive infinity is returned.

    """
    return external_call["fabs", Float64, Float64](x)


def finite(x: Float64) -> Int32:
    """Libc BSD `finite` function.

    Reference:
        https://man7.org/linux/man-pages/man3/finite.3.html

    Description:
        Whether the number says a number:
        the asking answers whether what is
        held is one that can be counted --
        not the one without end, and not
        the one that is no number at all.
        The word comes before the wider
        one that the standard says, and
        answers only for the two ends of
        the question.

    Args:
        x: The number asked after.

    Returns:
        A non-zero answer when the number
        can be counted, and 0 when it is
        the one without end or no number
        at all.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["finite", Int32, Float64](x)
    else:
        return (
            Int32(1) if (x == x)
            and (x != -1.0 / 0.0)
            and (x != 1.0 / 0.0) else Int32(0)
        )


def finitef(x: Float32) -> Int32:
    """Libc BSD `finitef` function.

    Reference:
        https://man7.org/linux/man-pages/man3/finite.3.html

    Description:
        The word `finite` says, said of the
        narrower kind of number: the asking
        answers whether what is held can be
        counted -- not the one without end,
        and not the one that is no number
        at all.

    Args:
        x: The number asked after, said in
            the narrower kind.

    Returns:
        A non-zero answer when the number
        can be counted, and 0 when it is
        the one without end or no number
        at all.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["finitef", Int32, Float32](x)
    else:
        return (
            Int32(1) if (x == x)
            and (x != -1.0 / 0.0)
            and (x != 1.0 / 0.0) else Int32(0)
        )


def fabsf(x: Float32) -> Float32:
    """C library <math.h> function `fabsf`.

    Link:
        https://man7.org/linux/man-pages/man3/fabs.3.html

    Prototype:
        float fabs(float x)

    Description:
        Computes the absolute value of floating-point number.

    Arguments:
        x: The number for which the absolute value is to be computed.

    Return value:
        Return the absolute value of x. if x is a NaN, A NasN is returned.  If x is -0, +0 is returned.If x is negative infinity or positive infinity, positive infinity is returned.

    """
    return external_call["fabsf", Float32, Float32](x)


struct div_t(TrivialRegisterPassable):
    var quot: Int32
    var rem: Int32


# ------------------------------------------
# 浮点除法运算的余数
# ------------------------------------------
def fmodf(x: Float32, y: Float32) -> Float32:
    """C library <math.h> function `fmodf`.

    Link:
        https://man7.org/linux/man-pages/man3/fmod.3.html

    Prototype:
        float fmodf(float x, float y)

    Description:
        The functionality described on this reference page is aligned with the ISO C standard. Any conflict between the requirements described here and the ISO C standard is unintentional. This volume of POSIX.1‐2017 defers to the ISO C standard.

    Arguments:
        x: The dividend, whose remainder is taken.
        y: The divisor to take the remainder against.

    Return value:
        These functions shall return the value x-i*y, for some integer i
        such that, if y is non-zero, the result has the same sign as x
        and magnitude less than the magnitude of y.
    """
    return external_call["fmodf", Float32, Float32, Float32](x, y)


def fmod(x: Float64, y: Float64) -> Float64:
    """C library <math.h> function `fmod`.

    Link:
        https://man7.org/linux/man-pages/man3/fmod.3.html

    Prototype:
        float fmod(double x, double y)

    Description:
        The functionality described on this reference page is aligned with the ISO C standard. Any conflict between the requirements described here and the ISO C standard is unintentional. This volume of POSIX.1‐2017 defers to the ISO C standard.

    Arguments:
        x: The dividend, whose remainder is taken.
        y: The divisor to take the remainder against.

    Return value:
        These functions shall return the value x-i*y, for some integer i
        such that, if y is non-zero, the result has the same sign as x
        and magnitude less than the magnitude of y.
    """
    return external_call["fmod", Float64, Float64, Float64](x, y)


def remainderf(x: Float32, y: Float32) -> Float32:
    """C library <math.h> function `remainderf`.

    Link:
        https://man7.org/linux/man-pages/man3/remainder.3.html

    Prototype:
        float remainderf(float x, float y)

    Description:
        The remainder of dividing x by y, which is x - n * y for the integer n
            nearest to x / y, the even one of the two when x / y sits exactly
            halfway between them. Rounding to the nearest is what sets it apart
            from `fmod`, which truncates: this one can answer with a negative
            number, and `fmod` cannot when x is positive.

    Arguments:
        x: The number being divided.
        y: What it is divided by.

    Return value:
        The remainder, which is 0 or has the sign of x - n * y, or NaN when y is
            0 or either one is not a number.
    """
    return external_call["remainderf", Float32, Float32, Float32](x, y)


def remainder(x: Float64, y: Float64) -> Float64:
    """C library <math.h> function `remainder`.

    Link:
        https://man7.org/linux/man-pages/man3/remainder.3.html

    Prototype:
        double remainder(double x, double y)

    Description:
        The remainder of dividing x by y, which is x - n * y for the integer n
            nearest to x / y, the even one of the two when x / y sits exactly
            halfway between them. Rounding to the nearest is what sets it apart
            from `fmod`, which truncates: this one can answer with a negative
            number, and `fmod` cannot when x is positive.

    Arguments:
        x: The number being divided.
        y: What it is divided by.

    Return value:
        The remainder, which is 0 or has the sign of x - n * y, or NaN when y is
            0 or either one is not a number.
    """
    return external_call["remainder", Float64, Float64, Float64](x, y)


def remquof(x: Float32, y: Float32, quo: c_ptr[Int32]) -> Float32:
    """C library <math.h> function `remquof`.

    Link:
        https://man7.org/linux/man-pages/man3/remquo.3.html

    Prototype:
        float remquof(float x, float y, int *quo)

    Description:
        The same remainder as `remainderf`, and the sign of x / y with at least
            its low three bits written where quo points, which is what the
            `remquo` family is for: it hands back the part of the quotient the
            remainder throws away.

    Arguments:
        x: The number being divided.
        y: What it is divided by.
        quo: Where to write the sign of x / y and those low bits. A null pointer
            asks for nothing to be written, which is
            `libc.utils.null_ptr[Int32]()` spelled the way Mojo needs.

    Return value:
        The remainder, or NaN when y is 0 or either one is not a number. What
            quo got is not part of the answer handed back.
    """
    return external_call["remquof", Float32, Float32, Float32, c_ptr[Int32]](
        x, y, quo
    )


def remquo(x: Float64, y: Float64, quo: c_ptr[Int32]) -> Float64:
    """C library <math.h> function `remquo`.

    Link:
        https://man7.org/linux/man-pages/man3/remquo.3.html

    Prototype:
        double remquo(double x, double y, int *quo)

    Description:
        The same remainder as `remainder`, and the sign of x / y with at least
            its low three bits written where quo points, which is what the
            `remquo` family is for: it hands back the part of the quotient the
            remainder throws away.

    Arguments:
        x: The number being divided.
        y: What it is divided by.
        quo: Where to write the sign of x / y and those low bits. A null pointer
            asks for nothing to be written, which is
            `libc.utils.null_ptr[Int32]()` spelled the way Mojo needs.

    Return value:
        The remainder, or NaN when y is 0 or either one is not a number. What
            quo got is not part of the answer handed back.
    """
    return external_call["remquo", Float64, Float64, Float64, c_ptr[Int32]](
        x, y, quo
    )


def fmaf(x: Float32, y: Float32, z: Float32) -> Float32:
    """C library <math.h> function `fmaf`.

    Link:
        https://man7.org/linux/man-pages/man3/fma.3.html

    Prototype:
        float fmaf(float x, float y, float z)

    Description:
        (x * y) + z rounded once, where doing it in two steps would round twice:
            the product is not rounded before z is added to it. That single
            rounding is the whole reason these exist, and on hardware that has
            the instruction it is one instruction.

    Arguments:
        x: The first of the two being multiplied.
        y: The second of them.
        z: What is added to the product before it is rounded.

    Return value:
        (x * y) + z with one rounding, which can differ in the last place from
            `x * y + z` written out.
    """
    return external_call["fmaf", Float32, Float32, Float32, Float32](x, y, z)


def fma(x: Float64, y: Float64, z: Float64) -> Float64:
    """C library <math.h> function `fma`.

    Link:
        https://man7.org/linux/man-pages/man3/fma.3.html

    Prototype:
        double fma(double x, double y, double z)

    Description:
        (x * y) + z rounded once, where doing it in two steps would round twice:
            the product is not rounded before z is added to it. That single
            rounding is the whole reason these exist, and on hardware that has
            the instruction it is one instruction.

    Arguments:
        x: The first of the two being multiplied.
        y: The second of them.
        z: What is added to the product before it is rounded.

    Return value:
        (x * y) + z with one rounding, which can differ in the last place from
            `x * y + z` written out.
    """
    return external_call["fma", Float64, Float64, Float64, Float64](x, y, z)


def fmaxf(x: Float32, y: Float32) -> Float32:
    """C library <math.h> function `fmaxf`.

    Link:
        https://man7.org/linux/man-pages/man3/fmax.3.html

    Prototype:
        float fmaxf(float x, float y)

    Description:
        The larger of the two. When one of them is not a number the other comes
            back: these do not pass NaN along the way `+` and the comparisons
            do.

    Arguments:
        x: One of the two.
        y: The other.

    Return value:
        The larger one, or the other number when one of them is NaN, or NaN when
            both are.
    """
    return external_call["fmaxf", Float32, Float32, Float32](x, y)


def fmax(x: Float64, y: Float64) -> Float64:
    """C library <math.h> function `fmax`.

    Link:
        https://man7.org/linux/man-pages/man3/fmax.3.html

    Prototype:
        double fmax(double x, double y)

    Description:
        The larger of the two. When one of them is not a number the other comes
            back: these do not pass NaN along the way `+` and the comparisons
            do.

    Arguments:
        x: One of the two.
        y: The other.

    Return value:
        The larger one, or the other number when one of them is NaN, or NaN when
            both are.
    """
    return external_call["fmax", Float64, Float64, Float64](x, y)


def fminf(x: Float32, y: Float32) -> Float32:
    """C library <math.h> function `fminf`.

    Link:
        https://man7.org/linux/man-pages/man3/fmin.3.html

    Prototype:
        float fminf(float x, float y)

    Description:
        The smaller of the two. When one of them is not a number the other comes
            back: these do not pass NaN along the way `+` and the comparisons
            do.

    Arguments:
        x: One of the two.
        y: The other.

    Return value:
        The smaller one, or the other number when one of them is NaN, or NaN
            when both are.
    """
    return external_call["fminf", Float32, Float32, Float32](x, y)


def fmin(x: Float64, y: Float64) -> Float64:
    """C library <math.h> function `fmin`.

    Link:
        https://man7.org/linux/man-pages/man3/fmin.3.html

    Prototype:
        double fmin(double x, double y)

    Description:
        The smaller of the two. When one of them is not a number the other comes
            back: these do not pass NaN along the way `+` and the comparisons
            do.

    Arguments:
        x: One of the two.
        y: The other.

    Return value:
        The smaller one, or the other number when one of them is NaN, or NaN
            when both are.
    """
    return external_call["fmin", Float64, Float64, Float64](x, y)


def fdimf(x: Float32, y: Float32) -> Float32:
    """C library <math.h> function `fdimf`.

    Link:
        https://man7.org/linux/man-pages/man3/fdim.3.html

    Prototype:
        float fdimf(float x, float y)

    Description:
        The positive difference of x and y: x - y when that is positive, and 0
            when it is not.

    Arguments:
        x: The minuend.
        y: The subtrahend.

    Return value:
        The positive difference, which is +0 rather than -0 when x is not
            greater than y. NaN comes back when either one is not a number.
    """
    return external_call["fdimf", Float32, Float32, Float32](x, y)


def fdim(x: Float64, y: Float64) -> Float64:
    """C library <math.h> function `fdim`.

    Link:
        https://man7.org/linux/man-pages/man3/fdim.3.html

    Prototype:
        double fdim(double x, double y)

    Description:
        Returns the positive difference of x and y: x - y when that is
        positive, and 0 when it is not.

    Arguments:
        x: The minuend.
        y: The subtrahend.

    Return Value:
        The positive difference.
    """
    return external_call["fdim", Float64, Float64, Float64](x, y)


def nanf(tag: c_ptr[UInt8]) -> Float32:
    """C library <math.h> function `nanf`.

    Link:
        https://man7.org/linux/man-pages/man3/nan.3.html

    Prototype:
        float nanf(const char *tag)

    Description:
        A quiet NaN carrying the payload that tag names. What a tag may say is
            up to the implementation, and one it cannot read, an empty one
            included, gets a plain quiet NaN.

    Arguments:
        tag: The payload, as a tag string: a hexadecimal number such as 0x123,
            or empty for none at all.

    Return value:
        A quiet NaN, which is a number that is not one: every comparison it
            takes part in is false, including the one against itself.
    """
    return external_call["nanf", Float32, c_ptr[UInt8]](tag)


def nan(tag: c_ptr[UInt8]) -> Float64:
    """C library <math.h> function `nan`.

    Link:
        https://man7.org/linux/man-pages/man3/nan.3.html

    Prototype:
        double nan(const char *tag)

    Description:
        A quiet NaN carrying the payload that tag names. What a tag may say is
            up to the implementation, and one it cannot read, an empty one
            included, gets a plain quiet NaN.

    Arguments:
        tag: The payload, as a tag string: a hexadecimal number such as 0x123,
            or empty for none at all.

    Return value:
        A quiet NaN, which is a number that is not one: every comparison it
            takes part in is false, including the one against itself.
    """
    return external_call["nan", Float64, c_ptr[UInt8]](tag)


def exp(x: Float64) -> Float64:
    """C library <math.h> function `exp`.

    Link:
        https://man7.org/linux/man-pages/man3/exp.3.html

    Prototype:
        double exp(double x)

    Description:
        Computes the exponential function of x: (eˣ). Range errors may occur with large values of x.

    Arguments:
        x: The number for which to calculate the exponential function.

    Return value:
        The exponential value of x.
    """
    return external_call["exp", Float64, Float64](x)


def expf(x: Float32) -> Float32:
    """C library <math.h> function `expf`.

    Link:
        https://man7.org/linux/man-pages/man3/exp.3.html

    Prototype:
        float expf(float x)

    Description:
        Computes the exponential function of x: (eˣ). Range errors may occur with large values of x.

    Arguments:
        x: The number for which to calculate the exponential function.

    Return value:
        The exponential value of x.
    """
    return external_call["expf", Float32, Float32](x)


def expm1(x: Float64) -> Float64:
    """C library <math.h> function `expm1`.

    Link:
        https://man7.org/linux/man-pages/man3/expm1.3.html

    Prototype:
        double expm1(double x)

    Description:
        Computes the exponential function of x and subtracts 1: (eˣ - 1). Range errors may occur with large values of x. The value expm1(x) may be more accurate than exp(x) - 1.0 for small values of x.

    Arguments:
        x: The number for which to calculate the exponential function and subtract 1.

    Return value:
        The exponential value of x with 1 subtracted.
    """
    return external_call["expm1", Float64, Float64](x)


def expm1f(x: Float32) -> Float32:
    """C library <math.h> function `expm1f`.

    Link:
        https://man7.org/linux/man-pages/man3/expm1.3.html

    Prototype:
        float expm1f(float x)

    Description:
        Computes the exponential function of x and subtracts 1: (eˣ - 1). Range errors may occur with large values of x. The value expm1(x) may be more accurate than exp(x) - 1.0 for small values of x.

    Arguments:
        x: The number for which to calculate the exponential function and subtract 1.

    Return value:
        The exponential value of x with 1 subtracted.
    """
    return external_call["expm1f", Float32, Float32](x)


def log2(x: Float64) -> Float64:
    """C library <math.h> function `log2`.

    Link:
        https://man7.org/linux/man-pages/man3/log2.3.html

    Prototype:
        double log2(double x)

    Description:
        Computes the binary logarithm of x: log₂ x. Domain errors occur for negative x. Range errors occur for x equal to zero.

    Arguments:
        x: The number for which to compute the binary logarithm.

    Return value:
        The binary logarithm of x. For finite values of x less than zero, this function returns nan. Range errors occur for x equal to zero.
    """
    return external_call["log2", Float64, Float64](x)


def log2f(x: Float32) -> Float32:
    """C library <math.h> function `log2f`.

    Link:
        https://man7.org/linux/man-pages/man3/log2.3.html

    Prototype:
        float log2f(float x)

    Description:
        Computes the binary logarithm of x: log₂ x. Domain errors occur for negative x. Range errors occur for x equal to zero.

    Arguments:
        x: The number for which to compute the binary logarithm.

    Return value:
        The binary logarithm of x. For finite values of x less than zero, this function returns nan. Range errors occur for x equal to zero.
    """
    return external_call["log2f", Float32, Float32](x)


def log(x: Float64) -> Float64:
    """C library <math.h> function `log`.

    Link:
        https://man7.org/linux/man-pages/man3/log.3.html

    Prototype:
        double log(double x)

    Description:
        Computes the natural logarithm of x: logₑ x. Domain errors occur for negative x. Range errors occur for x equal to zero.

    Arguments:
        x: The number for which to compute the natural logarithm.

    Return value:
        The natural logarithm of x. For finite values of x less than zero, this function returns nan. Range errors occur for x equal to zero.
    """
    return external_call["log", Float64, Float64](x)


def logf(x: Float32) -> Float32:
    """C library <math.h> function `logf`.

    Link:
        https://man7.org/linux/man-pages/man3/log.3.html

    Prototype:
        float logf(float x)

    Description:
        Computes the natural logarithm of x: logₑ x. Domain errors occur for negative x. Range errors occur for x equal to zero.

    Arguments:
        x: The number for which to compute the natural logarithm.

    Return value:
        The natural logarithm of x. For finite values of x less than zero, this function returns nan. Range errors occur for x equal to zero.
    """
    return external_call["logf", Float32, Float32](x)


def log10(x: Float64) -> Float64:
    """C library <math.h> function `log10`.

    Link:
        https://man7.org/linux/man-pages/man3/log10.3.html

    Prototype:
        double log10(double x)

    Description:
        Computes the logarithm of x to the base 10: log₁₀ x. Domain errors occur for negative x. Range errors occur for x equal to zero.

    Arguments:
        x: The number for which to compute the logarithm.

    Return value:
        The logarithm of x to the base 10. For finite values of x less than zero, this function returns nan.
    """
    return external_call["log10", Float64, Float64](x)


def log10f(x: Float32) -> Float32:
    """C library <math.h> function `log10f`.

    Link:
        https://man7.org/linux/man-pages/man3/log10.3.html

    Prototype:
        float log10f(float x)

    Description:
        Computes the logarithm of x to the base 10: log₁₀ x. Domain errors occur for negative x. Range errors occur for x equal to zero.

    Arguments:
        x: The number for which to compute the logarithm.

    Return value:
        The logarithm of x to the base 10. For finite values of x less than zero, this function returns nan.
    """
    return external_call["log10f", Float32, Float32](x)


def log1p(x: Float64) -> Float64:
    """C library <math.h> function `log1p`.

    Link:
        https://man7.org/linux/man-pages/man3/log1p.3.html

    Prototype:
        double log1p(double x)

    Description:
        Computes the natural logarithm of 1 + x.

    Arguments:
        x: The number for which to compute the logarithm.

    Return value:
        The natural logarithm of 1 + x. For finite values less than -1, this function returns nan.
    """
    return external_call["log1p", Float64, Float64](x)


def log1pf(x: Float32) -> Float32:
    """C library <math.h> function `log1pf`.

    Link:
        https://man7.org/linux/man-pages/man3/log1p.3.html

    Prototype:
        float log1pf(float x)

    Description:
        Computes the value of log(1 + x), where x > -1.0.

    Arguments:
        x: The number to which one is added before computing the natural logarithm.

    Return value:
        log(1 + x). For finite values of x less than -1, this function returns nan.

    """
    return external_call["log1pf", Float32, Float32](x)


def ilogb(x: Float64) -> Int32:
    """C library <math.h> function `ilogb`.

    Link:
        https://man7.org/linux/man-pages/man3/ilogb.3.html

    Prototype:
        int ilogb(double x)

    Description:
        Computes the integer part: logᵣ |x| as a signed integer for non-zero finite x, where r is the base of the floating-point arithmetic system.

    Arguments:
        x: The number for which to compute the integer part of the logarithm.

    Return value:
        The exponent part of x, in integer format.
    """
    return external_call["ilogb", Int32, Float64](x)


def ilogbf(x: Float32) -> Int32:
    """C library <math.h> function `ilogbf`.

    Link:
        https://man7.org/linux/man-pages/man3/ilogb.3.html

    Prototype:
        int ilogbf(float x)

    Description:
        Computes the integer part: logᵣ |x| as a signed integer for non-zero finite x, where r is the base of the floating-point arithmetic system.

    Arguments:
        x: The number for which to compute the integer part of the logarithm.

    Return value:
        The exponent part of x, in integer format.
    """
    return external_call["ilogbf", Int32, Float32](x)


def logb(x: Float64) -> Float64:
    """C library <math.h> function `logb`.

    Link:
        https://man7.org/linux/man-pages/man3/logb.3.html

    Prototype:
        double logb(double x)

    Description:
        Computes: logᵣ |x| and represents the result as a floating-point number for non-zero finite x, where r is the base of the floating-point arithmetic system of the device.

    Arguments:
        x: The number for which to compute the exponent, independent of the number system.

    Return value:
        The exponent value of x without bias, represented as a floating-point value.
    """
    return external_call["logb", Float64, Float64](x)


def logbf(x: Float32) -> Float32:
    """C library <math.h> function `logbf`.

    Link:
        https://man7.org/linux/man-pages/man3/logb.3.html

    Prototype:
        float logbf(float x)

    Description:
        Computes: logᵣ |x| and represents the result as a floating-point number for non-zero finite x, where r is the base of the floating-point arithmetic system of the device.

    Arguments:
        x: The number for which to compute the exponent, independent of the number system.

    Return value:
        The exponent value of x without bias, represented as a floating-point value.
    """
    return external_call["logbf", Float32, Float32](x)


# -----------------------------------------------------
# Power functions
# -----------------------------------------------------
def sqrt(x: Float64) -> Float64:
    """C library <math.h> function `sqrt`.

    Link:
        https://man7.org/linux/man-pages/man3/sqrt.3.html

    Prototype:
        double sqrt(double x)

    Description:
        Computes the square root of x. Domain errors occur for negative x.

    Arguments:
        x: The number for which to compute the square root.

    Return value:
        The square root of x. For finite values of x less than zero, this function returns nan.
    """
    return external_call["sqrt", Float64, Float64](x)


def sqrtf(x: Float32) -> Float32:
    """C library <math.h> function `sqrtf`.

    Link:
        https://man7.org/linux/man-pages/man3/sqrt.3.html

    Prototype:
        float sqrtf(float x)

    Description:
        Computes the square root of x. Domain errors occur for negative x.

    Arguments:
        x: The number for which to compute the square root.

    Return value:
        The square root of x. For finite values of x less than zero, this function returns nan.
    """
    return external_call["sqrtf", Float32, Float32](x)


def cbrt(x: Float64) -> Float64:
    """C library <math.h> function `cbrt`.

    Link:
        https://man7.org/linux/man-pages/man3/cbrt.3.html

    Prototype:
        double cbrt(double x)

    Description:
        Extracts the cubic root of the number x.

    Arguments:
        x: The number for which to extract the cubic root.

    Return value:
        The cubic root of x.
    """
    return external_call["cbrt", Float64, Float64](x)


def cbrtf(x: Float32) -> Float32:
    """C library <math.h> function `cbrtf`.

    Link:
        https://man7.org/linux/man-pages/man3/cbrt.3.html

    Prototype:
        float cbrtf(float x)

    Description:
        Extracts the cubic root of the number x.

    Arguments:
        x: The number for which to extract the cubic root.

    Return value:
        The cubic root of x.
    """
    return external_call["cbrtf", Float32, Float32](x)


def hypot(x: Float64, y: Float64) -> Float64:
    """C library <math.h> function `hypot`.

    Link:
        https://man7.org/linux/man-pages/man3/hypot.3.html

    Prototype:
        double hypot(double x, double y)

    Description:
        Returns the length of the hypotenuse for a right triangle with sides equal to x and y, which are opposite the right angle. The calculations are equivalent to: sqrt(x * x + y * y).

    Arguments:
        x: The length of the side opposite the right angle of the triangle.
        y: The length of the side opposite the right angle of the triangle.

    Return value:
        On successful execution, hypot returns the length of the hypotenuse. In case of overflow, hypot returns inf.
    """
    return external_call["hypot", Float64, Float64, Float64](x, y)


def hypotf(x: Float32, y: Float32) -> Float32:
    """C library <math.h> function `hypotf`.

    Link:
        https://man7.org/linux/man-pages/man3/hypot.3.html

    Prototype:
        float hypotf(float x, float y)

    Description:
        Returns the length of the hypotenuse for a right triangle with sides equal to x and y, which are opposite the right angle. The calculations are equivalent to: sqrt(x * x + y * y).

    Arguments:
        x: The length of the side opposite the right angle of the triangle.
        y: The length of the side opposite the right angle of the triangle.

    Return value:
        On successful execution, hypotf returns the length of the hypotenuse. In case of overflow, hypotf returns inf.
    """
    return external_call["hypotf", Float32, Float32, Float32](x, y)


def pow(x: Float64, y: Float64) -> Float64:
    """C library <math.h> function `pow`.

    Link:
        https://man7.org/linux/man-pages/man3/pow.3.html

    Prototype:
        double pow(double x, double y)

    Description:
        Raises x to the power of y.

    Arguments:
        x: The number to be raised to a power.
        y: The exponent.

    Return value:
        The value of x^y. For finite values of x less than 0 and finite non-integer values of y, this function returns nan.
    """
    return external_call["pow", Float64, Float64, Float64](x, y)


def powf(x: Float32, y: Float32) -> Float32:
    """C library <math.h> function `powf`.

    Link:
        https://man7.org/linux/man-pages/man3/pow.3.html

    Prototype:
        float powf(float x, float y)

    Description:
        Raises x to the power of y.

    Arguments:
        x: The number to be raised to a power.
        y: The exponent.

    Return value:
        The value of x^y. For finite values of x less than 0 and finite non-integer values of y, this function returns nan.
    """
    return external_call["powf", Float32, Float32, Float32](x, y)


# ------------------------------------------------------------------
# Trigonometric functions
# ------------------------------------------------------------------
def asin(x: Float64) -> Float64:
    """C library <math.h> function `asin`.

    Link:
        https://man7.org/linux/man-pages/man3/asin.3.html

    Prototype:
        double asin(double x)

    Description:
        Computes the arcsine of x (given in radians).

    Arguments:
        x: The sine value for which to find the angle.

    Return value:
        The arcsine in the range (-π/2, π/2). For finite values outside the range [-1, 1], the function returns nan.
    """
    return external_call["asin", Float64, Float64](x)


def asinf(x: Float32) -> Float32:
    """C library <math.h> function `asinf`.

    Link:
        https://man7.org/linux/man-pages/man3/asin.3.html

    Prototype:
        float asinf(float x)

    Description:
        Computes the arcsine of x (given in radians).

    Arguments:
        x: The sine value for which to find the angle.

    Return value:
        The arcsine in the range (-π/2, π/2). For finite values outside the range [-1, 1], the function returns nan.
    """
    return external_call["asinf", Float32, Float32](x)


def acos(x: Float64) -> Float64:
    """C library <math.h> function `acos`.

    Link:
        https://man7.org/linux/man-pages/man3/acos.3.html

    Prototype:
        double acos(double x)

    Description:
        Computes the arccosine of x (given in radians).

    Arguments:
        x: The cosine value for which to find the angle.

    Return value:
        The arccosine in the range (0, π). For finite values outside the range [-1, 1], the function returns nan.
    """
    return external_call["acos", Float64, Float64](x)


def acosf(x: Float32) -> Float32:
    """C library <math.h> function `acosf`.

    Link:
        https://man7.org/linux/man-pages/man3/acos.3.html

    Prototype:
        float acosf(float x)

    Description:
        Computes the arccosine of x (given in radians).

    Arguments:
        x: The cosine value for which to find the angle.

    Return value:
        The arccosine in the range (0, π). For finite values outside the range [-1, 1], the function returns nan.
    """
    return external_call["acosf", Float32, Float32](x)


def atan(x: Float64) -> Float64:
    """C library <math.h> function `atan`.

    Link:
        https://man7.org/linux/man-pages/man3/atan.3.html

    Prototype:
        double atan(double x)

    Description:
        Computes the arc tangent of x. The one that takes two and picks the
        quadrant from their signs is `atan2`.

    Arguments:
        x: The value whose arc tangent is taken.

    Return value:
        The arc tangent of x, in the range (-π/2, π/2).
    """
    return external_call["atan", Float64, Float64](x)


def atanf(x: Float32) -> Float32:
    """C library <math.h> function `atanf`.

    Link:
        https://man7.org/linux/man-pages/man3/atan.3.html

    Prototype:
        float atanf(float x)

    Description:
        Computes the arc tangent of x. The one that takes two and picks the
        quadrant from their signs is `atan2f`.

    Arguments:
        x: The value whose arc tangent is taken.

    Return value:
        The arc tangent of x, in the range (-π/2, π/2).
    """
    return external_call["atanf", Float32, Float32](x)


def atan2(y: Float64, x: Float64) -> Float64:
    """C library <math.h> function `atan2`.

    Link:
        https://man7.org/linux/man-pages/man3/atan2.3.html

    Prototype:
        double atan2(double y, double x)

    Description:
        Computes the arc tangent of y/x, using the signs of both to pick the
        quadrant.

    Arguments:
        y: The numerator.
        x: The denominator.

    Return value:
        The arctangent in the range (-π/2, π/2).
    """
    return external_call["atan2", Float64, Float64, Float64](y, x)


def atan2f(y: Float32, x: Float32) -> Float32:
    """C library <math.h> function `atan2f`.

    Link:
        https://man7.org/linux/man-pages/man3/atan.3.html

    Prototype:
        float atan2f(float y, float x)

    Description:
        Computes the arc tangent of y/x, using the signs of both to pick the
        quadrant.

    Arguments:
        y: The numerator.
        x: The denominator.

    Return value:
        The arctangent in the range (-π/2, π/2).
    """
    return external_call["atan2f", Float32, Float32, Float32](y, x)


def sin(x: Float64) -> Float64:
    """C library <math.h> function `sin`.

    Link:
        https://man7.org/linux/man-pages/man3/sin.3.html

    Prototype:
        double sin(double x)

    Description:
        Computes the sine of x (given in radians). There may be slight inaccuracies when called with large argument values.

    Arguments:
        x: The angle in radians for which to compute the sine.

    Return value:
        The sine value.
    """
    return external_call["sin", Float64, Float64](x)


def sinf(x: Float32) -> Float32:
    """C library <math.h> function `sinf`.

    Link:
        https://man7.org/linux/man-pages/man3/sin.3.html

    Prototype:
        float sinf(float x)

    Description:
        Computes the sine of x (given in radians). There may be slight inaccuracies when called with large argument values.

    Arguments:
        x: The angle in radians for which to compute the sine.

    Return value:
        The sine value.
    """
    return external_call["sinf", Float32, Float32](x)


def sincos(x: Float64, s: c_ptr[Float64], c: c_ptr[Float64]) -> None:
    """Libc GNU `sincos` function.

    Reference:
        https://man7.org/linux/man-pages/man3/sincos.3.html

    Description:
        Computes the sine and the cosine of an angle in radians,
        writing both answers through the pointers the caller gives.
        One asking answers what two askings would, and the pair is
        certain to belong to the same angle.

    Args:
        x: The angle in radians.
        s: Where the sine is written.
        c: Where the cosine is written.

    Notes:
        [Reference](https://man7.org/linux/man-pages/man3/sincos.3.html).
        Fn signature: `void sincos(double x, double *sin, double *cos)`.

        This is a GNU word: Darwin's library has no symbol behind it,
        so an asking there writes nothing at all.
    """
    comptime if not CompilationTarget.is_macos():
        external_call[
            "sincos", NoneType, Float64, c_ptr[Float64], c_ptr[Float64]
        ](x, s, c)


def cos(x: Float64) -> Float64:
    """C library <math.h> function `cos`.

    Link:
        https://man7.org/linux/man-pages/man3/cos.3.html

    Prototype:
        double cos(double x)

    Description:
        Computes the cosine of x (given in radians).

    Arguments:
        x: The angle in radians for which to compute the cosine.

    Return value:
        The cosine value.
    """
    return external_call["cos", Float64, Float64](x)


def cosf(x: Float32) -> Float32:
    """C library <math.h> function `cosf`.

    Link:
        https://man7.org/linux/man-pages/man3/cos.3.html

    Prototype:
        float cosf(float x)

    Description:
        Computes the cosine of x (given in radians).

    Arguments:
        x: The angle in radians for which to compute the cosine.

    Return value:
        The cosine value.
    """
    return external_call["cosf", Float32, Float32](x)


def tan(x: Float64) -> Float64:
    """C library <math.h> function `tan`.

    Link:
        https://man7.org/linux/man-pages/man3/tan.3.html

    Prototype:
        double tan(double x)

    Description:
        Computes the tangent of x (given in radians). There may be slight inaccuracies when called with large argument values.

    Arguments:
        x: The angle in radians for which to compute the tangent.

    Return value:
        The tangent value.
    """
    return external_call["tan", Float64, Float64](x)


def tanf(x: Float32) -> Float32:
    """C library <math.h> function `tanf`.

    Link:
        https://man7.org/linux/man-pages/man3/tan.3.html

    Prototype:
        float tanf(float x)

    Description:
        Computes the tangent of x (given in radians). There may be slight inaccuracies when called with large argument values.

    Arguments:
        x: The angle in radians for which to compute the tangent.

    Return value:
        The tangent value.
    """
    return external_call["tanf", Float32, Float32](x)


# --------------------------------------------------
# Hyperbolic functions
# ---------------------------------------------


def sinh(x: Float64) -> Float64:
    """C library <math.h> function `sinh`.

    Link:
        https://man7.org/linux/man-pages/man3/sinh.3.html

    Prototype:
        double sinh(double x)

    Description:
        Computes the hyperbolic sine of x (given in radians). Range errors may occur with very large x values.

    Arguments:
        x: The angle in radians for which to compute the hyperbolic sine.

    Return value:
        The hyperbolic sine value.
    """
    return external_call["sinh", Float64, Float64](x)


def sinhf(x: Float32) -> Float32:
    """C library <math.h> function `sinhf`.

    Link:
        https://man7.org/linux/man-pages/man3/sinh.3.html

    Prototype:
        float sinhf(float x)

    Description:
        Computes the hyperbolic sine of x (given in radians). Range errors may occur with very large x values.

    Arguments:
        x: The angle in radians for which to compute the hyperbolic sine.

    Return value:
        The hyperbolic sine value.
    """
    return external_call["sinhf", Float32, Float32](x)


def cosh(x: Float64) -> Float64:
    """C library <math.h> function `cosh`.

    Link:
        https://man7.org/linux/man-pages/man3/cosh.3.html

    Prototype:
        double cosh(double x)

    Description:
        Computes the hyperbolic cosine of x (given in radians). Range errors may occur with very large x values.

    Arguments:
        x: The angle in radians for which to compute the hyperbolic cosine.

    Return value:
        The hyperbolic cosine value.
    """
    return external_call["cosh", Float64, Float64](x)


def coshf(x: Float32) -> Float32:
    """C library <math.h> function `coshf`.

    Link:
        https://man7.org/linux/man-pages/man3/cosh.3.html

    Prototype:
        float coshf(float x)

    Description:
        Computes the hyperbolic cosine of x (given in radians). Range errors may occur with very large x values.

    Arguments:
        x: The angle in radians for which to compute the hyperbolic cosine.

    Return value:
        The hyperbolic cosine value.
    """
    return external_call["coshf", Float32, Float32](x)


def tanh(x: Float64) -> Float64:
    """C library <math.h> function `tanh`.

    Link:
        https://man7.org/linux/man-pages/man3/tanh.3.html

    Prototype:
        double tanh(double x)

    Description:
        Computes the hyperbolic tangent of x (given in radians). Full or partial loss of precision may occur with large x values.

    Arguments:
        x: The angle in radians for which to compute the hyperbolic tangent.

    Return value:
        The hyperbolic tangent value.
    """
    return external_call["tanh", Float64, Float64](x)


def tanhf(x: Float32) -> Float32:
    """C library <math.h> function `tanhf`.

    Link:
        https://man7.org/linux/man-pages/man3/tanh.3.html

    Prototype:
        float tanhf(float x)

    Description:
        Computes the hyperbolic tangent of x (given in radians). Full or partial loss of precision may occur with large x values.

    Arguments:
        x: The angle in radians for which to compute the hyperbolic tangent.

    Return value:
        The hyperbolic tangent value.
    """
    return external_call["tanhf", Float32, Float32](x)


def asinh(x: Float64) -> Float64:
    """C library <math.h> function `asinh`.

    Link:
        https://man7.org/linux/man-pages/man3/asinh.3.html

    Prototype:
        double asinh(double x)

    Description:
        Computes the inverse hyperbolic sine of x (given in radians).

    Arguments:
        x: The value for which to compute the inverse hyperbolic sine.

    Return value:
        The inverse hyperbolic sine of x (given in radians).
    """
    return external_call["asinh", Float64, Float64](x)


def asinhf(x: Float32) -> Float32:
    """C library <math.h> function `asinhf`.

    Link:
        https://man7.org/linux/man-pages/man3/asinh.3.html

    Prototype:
        float asinhf(float x)

    Description:
        Computes the inverse hyperbolic sine of x (given in radians).

    Arguments:
        x: The value for which to compute the inverse hyperbolic sine.

    Return value:
        The inverse hyperbolic sine of x (given in radians).
    """
    return external_call["asinhf", Float32, Float32](x)


def acosh(x: Float64) -> Float64:
    """C library <math.h> function `acosh`.

    Link:
        https://man7.org/linux/man-pages/man3/acosh.3.html

    Prototype:
        double acosh(double x)

    Description:
        Computes the inverse hyperbolic cosine of x (given in radians).

    Arguments:
        x: The value for which to compute the inverse hyperbolic cosine.

    Return value:
        The inverse hyperbolic cosine of x (given in radians). For finite values of x < 1, these functions return nan.
    """
    return external_call["acosh", Float64, Float64](x)


def acoshf(x: Float32) -> Float32:
    """C library <math.h> function `acoshf`.

    Link:
        https://man7.org/linux/man-pages/man3/acosh.3.html

    Prototype:
        float acoshf(float x)

    Description:
        Computes the inverse hyperbolic cosine of x (given in radians).

    Arguments:
        x: The value for which to compute the inverse hyperbolic cosine.

    Return value:
        The inverse hyperbolic cosine of x (given in radians). For finite values of x < 1, these functions return nan.
    """
    return external_call["acoshf", Float32, Float32](x)


def atanh(x: Float64) -> Float64:
    """C library <math.h> function `atanh`.

    Link:
        https://man7.org/linux/man-pages/man3/atanh.3.html

    Prototype:
        double atanh(double x)

    Description:
        Computes the inverse hyperbolic tangent of x (given in radians).

    Arguments:
        x: The value for which to compute the inverse hyperbolic tangent.

    Return value:
        The inverse hyperbolic tangent of x (given in radians).
    """
    return external_call["atanh", Float64, Float64](x)


def atanhf(x: Float32) -> Float32:
    """C library <math.h> function `atanhf`.

    Link:
        https://man7.org/linux/man-pages/man3/atanh.3.html

    Prototype:
        float atanhf(float x)

    Description:
        Computes the inverse hyperbolic tangent of x (given in radians).

    Arguments:
        x: The value for which to compute the inverse hyperbolic tangent.

    Return value:
        The inverse hyperbolic tangent of x (given in radians).
    """
    return external_call["atanhf", Float32, Float32](x)


# ------------------------------------------------------------
# Error and gamma functions
# ------------------------------------------------------------
def erff(arg: Float32) -> Float32:
    """C library <math.h> function `erff`.

    Link:
        https://man7.org/linux/man-pages/man3/erff.3.html

    Prototype:
        float erff(float arg)

    Description:
        Computes the error of arg.

    Arguments:
        arg: The point to evaluate the error function at.

    Return value:
        The error of x .

    """
    return external_call["erff", Float32, Float32](arg)


def erf(arg: Float64) -> Float64:
    """C library <math.h> function `erf`.

    Link:
        https://man7.org/linux/man-pages/man3/erf.3.html

    Prototype:
        double erf(double arg)

    Description:
        Computes the error of arg.

    Arguments:
        arg: The point to evaluate the error function at.

    Return value:
        The error of x .

    """
    return external_call["erf", Float64, Float64](arg)


def lgamma(x: Float64) -> Float64:
    """C library <math.h> function `lgamma`.

    Link:
        https://man7.org/linux/man-pages/man3/lgamma.3.html

    Prototype:
        double lgamma(double x)

    Description:
        Returns the natural logarithm of the absolute value of the gamma function for the specified value.

    Arguments:
        x: An arbitrary number.

    Return value:
        On success, returns the natural logarithm of the absolute value of the gamma function of x.
    """
    return external_call["lgamma", Float64, Float64](x)


def lgammaf(x: Float32) -> Float32:
    """C library <math.h> function `lgammaf`.

    Link:
        https://man7.org/linux/man-pages/man3/lgamma.3.html

    Prototype:
        float lgammaf(float x)

    Description:
        Returns the natural logarithm of the absolute value of the gamma function for the specified value.

    Arguments:
        x: An arbitrary number.

    Return value:
        On success, returns the natural logarithm of the absolute value of the gamma function of x.
    """
    return external_call["lgammaf", Float32, Float32](x)


def lgamma_r(x: Float64, signptr: c_ptr[Int32]) -> Float64:
    """C library <math.h> function `lgamma_r`.

    Link:
        https://man7.org/linux/man-pages/man3/lgamma.3.html

    Prototype:
        double lgamma_r(double x, int *signptr)

    Description:
        Returns the natural logarithm of the absolute value of the gamma function for the specified value.

    Arguments:
        x: An arbitrary number.
        signptr: A pointer to memory where the function can store the sign of the gamma function for the specified value.

    Return value:
        On success, returns the natural logarithm of the absolute value of the gamma function of x.
    """
    return external_call["lgamma_r", Float64, Float64, c_ptr[Int32]](x, signptr)


def lgammaf_r(x: Float32, signptr: c_ptr[Int32]) -> Float32:
    """C library <math.h> function `lgammaf_r`.

    Link:
        https://man7.org/linux/man-pages/man3/lgamma.3.html

    Prototype:
        float lgammaf_r(float x, int *signptr)

    Description:
        Returns the natural logarithm of the absolute value of the gamma function for the specified value.

    Arguments:
        x: An arbitrary number.
        signptr: A pointer to memory where the function can store the sign of the gamma function for the specified value.

    Return value:
        On success, returns the natural logarithm of the absolute value of the gamma function of x.
    """
    return external_call["lgammaf_r", Float32, Float32, c_ptr[Int32]](
        x, signptr
    )


def tgamma(x: Float64) -> Float64:
    """C library <math.h> function `tgamma`.

    Link:
        https://man7.org/linux/man-pages/man3/tgamma.3.html

    Prototype:
        double tgamma(double x)

    Description:
        Returns the gamma function of the specified value.

    Arguments:
        x: The value for which to find the gamma.

    Return value:
        On success, returns the gamma of x.
    """
    return external_call["tgamma", Float64, Float64](x)


def tgammaf(x: Float32) -> Float32:
    """C library <math.h> function `tgammaf`.

    Link:
        https://man7.org/linux/man-pages/man3/tgamma.3.html

    Prototype:
        float tgammaf(float x)

    Description:
        Returns the gamma function of the specified value.

    Arguments:
        x: The value for which to find the gamma.

    Return value:
        On success, returns the gamma of x.
    """
    return external_call["tgammaf", Float32, Float32](x)


def gamma(x: Float64) -> Float64:
    """C library <math.h> function `gamma`.

    Link:
        https://man7.org/linux/man-pages/man3/gamma.3.html

    Prototype:
        double gamma(double x)

    Description:
        Computes the natural logarithm of the absolute value of the
        gamma function of x. This is another name for `lgamma`, and it
        is the older of the two: it called `tgamma` here for a while,
        which is the gamma function itself and not its logarithm, and
        which is a number nothing else about this call gives away.

    Arguments:
        x: The value for which to compute the logarithm.

    Return value:
        The logarithm of the gamma value.
    """
    return external_call["lgamma", Float64, Float64](x)


def gammaf(x: Float32) -> Float32:
    """C library <math.h> function `gammaf`.

    Link:
        https://man7.org/linux/man-pages/man3/gamma.3.html

    Prototype:
        float gammaf(float x)

    Description:
        Computes the natural logarithm of the absolute value of the
        gamma function of x, as `gamma` does: another name for
        `lgammaf`, and not `tgammaf`, which is the gamma function
        itself.

    Arguments:
        x: The value for which to compute the logarithm.

    Return value:
        The logarithm of the gamma value.
    """
    return external_call["lgammaf", Float32, Float32](x)


# ----------------------------------------------------
# Nearest Integer floating-point operations
# ----------------------------------------------------
def ceil(x: Float64) -> Float64:
    """C library <math.h> function `ceil`.

    Link:
        https://man7.org/linux/man-pages/man3/ceil.3.html

    Prototype:
        double ceil(double x)

    Description:
        Rounds the value x up to the nearest integer (towards positive infinity).

    Arguments:
        x: The number to be rounded.

    Return value:
        The smallest integer ≥ x.
    """
    return external_call["ceil", Float64, Float64](x)


def ceilf(x: Float32) -> Float32:
    """C library <math.h> function `ceilf`.

    Link:
        https://man7.org/linux/man-pages/man3/ceil.3.html

    Prototype:
        float ceilf(float x)

    Description:
        Rounds the value x up to the nearest integer (towards positive infinity).

    Arguments:
        x: The number to be rounded.

    Return value:
        The smallest integer ≥ x.
    """
    return external_call["ceilf", Float32, Float32](x)


def floor(x: Float64) -> Float64:
    """C library <math.h> function `floor`.

    Link:
        https://man7.org/linux/man-pages/man3/floor.3.html

    Prototype:
        double floor(double x)

    Description:
        Computes the largest integer ≤ x (rounding down).

    Arguments:
        x: The number to be rounded.

    Return value:
        The largest integer ≤ x.
    """
    return external_call["floor", Float64, Float64](x)


def floorf(x: Float32) -> Float32:
    """C library <math.h> function `floorf`.

    Link:
        https://man7.org/linux/man-pages/man3/floor.3.html

    Prototype:
        float floorf(float x)

    Description:
        Computes the largest integer ≤ x (rounding down).

    Arguments:
        x: The number to be rounded.

    Return value:
        The largest integer ≤ x.
    """
    return external_call["floorf", Float32, Float32](x)


def round(x: Float64) -> Float64:
    """C library <math.h> function `round`.

    Link:
        https://man7.org/linux/man-pages/man3/round.3.html

    Prototype:
        double round(double x)

    Description:
        Rounds the floating-point value to the nearest integer value.

    Arguments:
        x: The floating-point value to be rounded.

    Return value:
        The floating-point value representing the integer closest to x. Intermediate values are rounded away from zero, regardless of the floating-point rounding mode settings.
    """
    return external_call["round", Float64, Float64](x)


def roundf(x: Float32) -> Float32:
    """C library <math.h> function `roundf`.

    Link:
        https://man7.org/linux/man-pages/man3/round.3.html

    Prototype:
        float roundf(float x)

    Description:
        Rounds the floating-point value to the nearest integer value.

    Arguments:
        x: The floating-point value to be rounded.

    Return value:
        The floating-point value representing the integer closest to x. Intermediate values are rounded away from zero, regardless of the floating-point rounding mode settings.
    """
    return external_call["roundf", Float32, Float32](x)


def trunc(x: Float64) -> Float64:
    """C library <math.h> function `trunc`.

    Link:
        https://man7.org/linux/man-pages/man3/trunc.3.html

    Prototype:
        double trunc(double x)

    Description:
        Rounds the nearest integer value not greater in magnitude that x.

    Arguments:
        x: The floating-point value to be trunced.

    Return value:
        If no errors occur, the nearest integer value not greater in magnitude than arg (in other words, arg rounded towards zero), is returned.
    """
    return external_call["trunc", Float64, Float64](x)


def truncf(x: Float32) -> Float32:
    """C library <math.h> function `truncf`.

    Link:
        https://man7.org/linux/man-pages/man3/truncf.3.html

    Prototype:
        float truncf(float x)

    Description:
        Rounds the nearest integer value not greater in magnitude that x.

    Arguments:
        x: The floating-point value to be trunced.

    Return value:
        If no errors occur, the nearest integer value not greater in magnitude than arg (in other words, arg rounded towards zero), is returned.
    """
    return external_call["truncf", Float32, Float32](x)


def rint(x: Float64) -> Float64:
    """C library <math.h> function `rint`.

    Link:
        https://man7.org/linux/man-pages/man3/rint.3.html

    Prototype:
        double rint(double x)

    Description:
        Returns the integer closest to x in the direction of the current rounding mode. If the current rounding type is set towards negative infinity, then rint() is identical to floor(). If the current rounding type is set towards positive infinity, then rint() is identical to ceil().

    Arguments:
        x: The number to be rounded.

    Return value:
        An integer (represented as a double-precision Float64) closest to x in the direction of the current rounding mode (IEEE754).
    """
    return external_call["rint", Float64, Float64](x)


def rintf(x: Float32) -> Float32:
    """C library <math.h> function `rintf`.

    Link:
        https://man7.org/linux/man-pages/man3/rint.3.html

    Prototype:
        float rintf(float x)

    Description:
        Returns the integer closest to x in the direction of the current rounding mode. If the current rounding type is set towards negative infinity, then rintf() is identical to floor(). If the current rounding type is set towards positive infinity, then rintf() is identical to ceil().

    Arguments:
        x: The number to be rounded.

    Return value:
        An integer (represented as a single-precision Float32) closest to x in the direction of the current rounding mode (IEEE754).
    """
    return external_call["rintf", Float32, Float32](x)


def nearbyint(x: Float64) -> Float64:
    """C library <math.h> function `nearbyint`.

    Link:
        https://man7.org/linux/man-pages/man3/rint.3.html

    Prototype:
        double nearbyint(double x)

    Description:
        Returns the integer closest to x in the direction of the current rounding mode. If the current rounding type is set towards negative infinity, then nearbyint() is identical to floor(). If the current rounding type is set towards positive infinity, then nearbyint() is identical to ceil().

    Arguments:
        x: The number to be rounded.

    Return value:
        An integer (represented as a double-precision Float64) closest to x in the direction of the current rounding mode (IEEE754).
    """
    return external_call["nearbyint", Float64, Float64](x)


def nearbyintf(x: Float32) -> Float32:
    """C library <math.h> function `nearbyintf`.

    Link:
        https://man7.org/linux/man-pages/man3/rint.3.html

    Prototype:
        float nearbyintf(float x)

    Description:
        Returns the integer closest to x in the direction of the current rounding mode. If the current rounding type is set towards negative infinity, then nearbyintf() is identical to floor(). If the current rounding type is set towards positive infinity, then nearbyintf() is identical to ceil().

    Arguments:
        x: The number to be rounded.

    Return value:
        An integer (represented as a single-precision Float32) closest to x in the direction of the current rounding mode (IEEE754).
    """
    return external_call["nearbyintf", Float32, Float32](x)


# -----------------------------------------------------------------
# Floating-point manipulation functions
# -----------------------------------------------------------------


def frexp(x: Float64, expptr: c_ptr[Int32]) -> Float64:
    """C library <math.h> function `frexp`.

    Link:
        https://man7.org/linux/man-pages/man3/frexp.3.html

    Prototype:
        double frexp(double x, int *expptr)

    Description:
        Decomposes a floating-point number into its mantissa and an integer power of 2. Stores the power of 2 in the int pointed to by expptr.

    Arguments:
        x: The value you want to decompose into a normalized fraction.
        expptr: A pointer to memory where the function can store the power of 2.

    Return value:
        Returns the mantissa with a value in the range [0.5, 1] or 0, such that x equals the mantissa multiplied by 2 raised to the power of expptr. If x is 0, the function returns 0 for both mantissa and exponent.
    """
    return external_call["frexp", Float64, Float64, c_ptr[Int32]](x, expptr)


def frexpf(x: Float32, expptr: c_ptr[Int32]) -> Float32:
    """C library <math.h> function `frexpf`.

    Link:
        https://man7.org/linux/man-pages/man3/frexp.3.html

    Prototype:
        float frexpf(float x, int *expptr)

    Description:
        Decomposes a floating-point number into its mantissa and an integer power of 2. Stores the power of 2 in the int pointed to by expptr.

    Arguments:
        x: The value you want to decompose into a normalized fraction.
        expptr: A pointer to memory where the function can store the power of 2.

    Return value:
        Returns the mantissa with a value in the range [0.5, 1] or 0, such that x equals the mantissa multiplied by 2 raised to the power of expptr. If x is 0, the function returns 0 for both mantissa and exponent.
    """
    return external_call["frexpf", Float32, Float32, c_ptr[Int32]](x, expptr)


def ldexp(x: Float64, exp: Int32) -> Float64:
    """C library <math.h> function `ldexp`.

    Link:
        https://man7.org/linux/man-pages/man3/ldexp.3.html

    Prototype:
        double ldexp(double x, int exp)

    Description:
        Multiplies a floating-point number by an integer power of two. An overflow error may occur.

    Arguments:
        x: A floating-point number.
        exp: The power of 2 to multiply x by.

    Return value:
        On success, the function returns the value x * 2^exp.
    """
    return external_call["ldexp", Float64, Float64, Int32](x, exp)


def ldexpf(x: Float32, exp: Int32) -> Float32:
    """C library <math.h> function `ldexpf`.

    Link:
        https://man7.org/linux/man-pages/man3/ldexp.3.html

    Prototype:
        float ldexpf(float x, int exp)

    Description:
        Multiplies a floating-point number by an integer power of two. An overflow error may occur.

    Arguments:
        x: A floating-point number.
        exp: The power of 2 to multiply x by.

    Return value:
        On success, the function returns the value x * 2^exp.
    """
    return external_call["ldexpf", Float32, Float32, Int32](x, exp)


def modf(x: Float64, intptr: c_ptr[Float64]) -> Float64:
    """C library <math.h> function `modf`.

    Link:
        https://man7.org/linux/man-pages/man3/modf.3.html

    Prototype:
        double modf(double x, double *intptr)

    Description:
        Decomposes the given value into its integer and fractional parts, both of which have the same sign as the argument. This function stores the integer part as a Float64 in the memory pointed to by intptr.

    Arguments:
        x: The number to be decomposed.
        intptr: A pointer to memory where the function can store the integer part of the number.

    Return value:
        The fractional part of x with the same sign.
    """
    return external_call["modf", Float64, Float64, c_ptr[Float64]](x, intptr)


def modff(x: Float32, intptr: c_ptr[Float32]) -> Float32:
    """C library <math.h> function `modff`.

    Link:
        https://man7.org/linux/man-pages/man3/modf.3.html

    Prototype:
        float modff(float x, float *intptr)

    Description:
        Decomposes the given value into its integer and fractional parts, both of which have the same sign as the argument. This function stores the integer part as a Float32 in the memory pointed to by intptr.

    Arguments:
        x: The number to be decomposed.
        intptr: A pointer to memory where the function can store the integer part of the number.

    Return value:
        The fractional part of x with the same sign.
    """
    return external_call["modff", Float32, Float32, c_ptr[Float32]](x, intptr)


def scalbln(x: Float64, exp: Int64) -> Float64:
    """C library <math.h> function `scalbln`.

    Link:
        https://man7.org/linux/man-pages/man3/scalbln.3.html

    Prototype:
        double scalbln(double x, long exp)

    Description:
        Computes x × r^exp, where r is the base of the floating-point arithmetic system of the device.

    Arguments:
        x: A floating-point number to be multiplied by the exponent.
        exp: The exponent to be applied to the base of the floating-point arithmetic system of the device.

    Return value:
        The value of x × r^exp upon successful execution.
    """
    return external_call["scalbln", Float64, Float64, Int64](x, exp)


def scalblnf(x: Float32, exp: Int64) -> Float32:
    """C library <math.h> function `scalblnf`.

    Link:
        https://man7.org/linux/man-pages/man3/scalbln.3.html

    Prototype:
        float scalblnf(float x, long exp)

    Description:
        Computes x × r^exp, where r is the base of the floating-point arithmetic system of the device. The base value is defined by the constant FLT_RADIX specified in the float.h library.

    Arguments:
        x: A floating-point number to be multiplied by the exponent.
        exp: The exponent to be applied to the base of the floating-point arithmetic system of the device.

    Return value:
        The value of x × r^exp upon successful execution.
    """
    return external_call["scalblnf", Float32, Float32, Int64](x, exp)


def scalbn(x: Float64, exp: Int32) -> Float64:
    """C library <math.h> function `scalbn`.

    Link:
        https://man7.org/linux/man-pages/man3/scalbln.3.html

    Prototype:
        double scalbn(double x, int exp)

    Description:
        Computes x × r^exp, where r is the base of the floating-point arithmetic system of the device.

    Arguments:
        x: A floating-point number to be multiplied by the exponent.
        exp: The exponent to be applied to the base of the floating-point arithmetic system of the device.

    Return value:
        The value of x × r^exp upon successful execution.
    """
    return external_call["scalbn", Float64, Float64, Int32](x, exp)


def scalbnf(x: Float32, exp: Int32) -> Float32:
    """C library <math.h> function `scalbnf`.

    Link:
        https://man7.org/linux/man-pages/man3/scalbln.3.html

    Prototype:
        float scalbnf(float x, int exp)

    Description:
        Computes x × r^exp, where r is the base of the floating-point arithmetic system of the device.

    Arguments:
        x: A floating-point number to be multiplied by the exponent.
        exp: The exponent to be applied to the base of the floating-point arithmetic system of the device.

    Return value:
        The value of x × r^exp upon successful execution.
    """
    return external_call["scalbnf", Float32, Float32, Int32](x, exp)


def nextafter(x: Float64, y: Float64) -> Float64:
    """C library <math.h> function `nextafter`.

    Link:
        https://man7.org/linux/man-pages/man3/nextafter.3.html

    Prototype:
        double nextafter(double x, double y)

    Description:
        Computes the next representable floating-point value after x in the direction of y.

    Arguments:
        x: The number after which the next representable number is to be found.
        y: The number indicating the direction of the search.

    Return value:
        The next representable floating-point value after x in the direction of y.
    """
    return external_call["nextafter", Float64, Float64, Float64](x, y)


def nextafterf(x: Float32, y: Float32) -> Float32:
    """C library <math.h> function `nextafterf`.

    Link:
        https://man7.org/linux/man-pages/man3/nextafter.3.html

    Prototype:
        float nextafterf(float x, float y)

    Description:
        Computes the next representable floating-point value after x in the direction of y with single precision.

    Arguments:
        x: The number after which the next representable number is to be found.
        y: The number indicating the direction of the search.

    Return value:
        The next representable floating-point value after x in the direction of y.
    """
    return external_call["nextafterf", Float32, Float32, Float32](x, y)


def copysign(x: Float64, y: Float64) -> Float64:
    """C library <math.h> function `copysign`.

    Link:
        https://man7.org/linux/man-pages/man3/copysign.3.html

    Prototype:
        double copysign(double x, double y)

    Description:
        Returns the value of x with the sign bit of y.

    Arguments:
        x: The number from which to borrow the value.
        y: The number from which to borrow the sign.

    Return value:
        The value of x with the sign bit of y.
    """
    return external_call["copysign", Float64, Float64, Float64](x, y)


def copysignf(x: Float32, y: Float32) -> Float32:
    """C library <math.h> function `copysignf`.

    Link:
        https://man7.org/linux/man-pages/man3/copysign.3.html

    Prototype:
        float copysignf(float x, float y)

    Description:
        Returns the value of x with the sign bit of y.

    Arguments:
        x: The number from which to borrow the value.
        y: The number from which to borrow the sign.

    Return value:
        The value of x with the sign bit of y.
    """
    return external_call["copysignf", Float32, Float32, Float32](x, y)


# -------------------------------------------------
# classification
# 后续补充
# ---------------------------------------------------


def lround(x: Float64) -> Int64:
    """C library <math.h> function `lround`.

    Link:
        https://man7.org/linux/man-pages/man3/lround.3.html

    Prototype:
        long lround(double x)

    Description:
        Rounds x to the nearest integer, rounding halfway cases away
        from zero, and hands it back as a long.

    Arguments:
        x: The number to be rounded.

    Return value:
        x rounded to the nearest integer as a long, or an unspecified
        value where it does not fit in one.

    Notes:
        Unlike `lrint` this does not ask which way the rounding
        currently goes: halfway cases always go away from zero, so
        the same number is rounded the same way whatever the state of
        the floating point environment. `lrint` is the one that asks.
    """
    return external_call["lround", Int64, Float64](x)


def llround(x: Float64) -> Int64:
    """C library <math.h> function `llround`.

    Link:
        https://man7.org/linux/man-pages/man3/lround.3.html

    Prototype:
        long long llround(double x)

    Description:
        Rounds x to the nearest integer, rounding halfway cases away
        from zero, and hands it back as a long long.

    Arguments:
        x: The number to be rounded.

    Return value:
        x rounded to the nearest integer as a long long, or an
        unspecified value where it does not fit in one.

    Notes:
        Unlike `llrint` this does not ask which way the rounding
        currently goes: halfway cases always go away from zero, so
        the same number is rounded the same way whatever the state of
        the floating point environment. `llrint` is the one that asks.
    """
    return external_call["llround", Int64, Float64](x)


def lrint(x: Float64) -> Int64:
    """C library <math.h> function `lrint`.

    Link:
        https://man7.org/linux/man-pages/man3/lrint.3.html

    Prototype:
        long lrint(double x)

    Description:
        Rounds x to the nearest integer by the way rounding is
        currently set to go, and hands it back as a long.

    Arguments:
        x: The number to be rounded.

    Return value:
        x rounded to an integer as a long, or an unspecified value
        where it does not fit in one.

    Notes:
        Which way halfway cases go is not this call's to say: it asks
        the floating point environment, which by default takes them
        to whichever of the two neighbours is even. `lround` is the
        one that does not ask, and always takes them away from zero.
    """
    return external_call["lrint", Int64, Float64](x)


def llrint(x: Float64) -> Int64:
    """C library <math.h> function `llrint`.

    Link:
        https://man7.org/linux/man-pages/man3/lrint.3.html

    Prototype:
        long long llrint(double x)

    Description:
        Rounds x to the nearest integer by the way rounding is
        currently set to go, and hands it back as a long long.

    Arguments:
        x: The number to be rounded.

    Return value:
        x rounded to an integer as a long long, or an unspecified
        value where it does not fit in one.

    Notes:
        Which way halfway cases go is not this call's to say: it asks
        the floating point environment, which by default takes them
        to whichever of the two neighbours is even. `llround` is the
        one that does not ask, and always takes them away from zero.
    """
    return external_call["llrint", Int64, Float64](x)


def lrintf(x: Float32) -> Int64:
    """C library <math.h> function `lrintf`.

    Link:
        https://man7.org/linux/man-pages/man3/lrint.3.html

    Prototype:
        long lrintf(float x)

    Description:
        Rounds x to the nearest integer, in whichever direction the
        rounding mode currently says, and hands it back as a long.

    Arguments:
        x: The number to be rounded.

    Return value:
        x rounded to the nearest integer as a long, or an unspecified
        value where it does not fit in one.

    Notes:
        The float form of `lrint`. Which way halfway cases go is not
        fixed here: it follows the rounding mode, which is to-nearest
        until something changes it. `lroundf` is the one that does
        not ask, and always takes them away from zero.
    """
    return external_call["lrintf", Int64, Float32](x)


def llrintf(x: Float32) -> Int64:
    """C library <math.h> function `llrintf`.

    Link:
        https://man7.org/linux/man-pages/man3/llrint.3.html

    Prototype:
        long long llrintf(float x)

    Description:
        Rounds x to the nearest integer, in whichever direction the
        rounding mode currently says, and hands it back as a long
        long.

    Arguments:
        x: The number to be rounded.

    Return value:
        x rounded to the nearest integer as a long long, or an
        unspecified value where it does not fit in one.

    Notes:
        The float form of `llrint`. Which way halfway cases go is not
        fixed here: it follows the rounding mode, which is to-nearest
        until something changes it. `llroundf` is the one that does
        not ask, and always takes them away from zero.
    """
    return external_call["llrintf", Int64, Float32](x)


def lroundf(x: Float32) -> Int64:
    """C library <math.h> function `lroundf`.

    Link:
        https://man7.org/linux/man-pages/man3/lround.3.html

    Prototype:
        long lroundf(float x)

    Description:
        Rounds x to the nearest integer, rounding halfway cases away
        from zero, and hands it back as a long.

    Arguments:
        x: The number to be rounded.

    Return value:
        x rounded to the nearest integer as a long, or an unspecified
        value where it does not fit in one.

    Notes:
        The float form of `lround`. Unlike `lrintf` this does not ask
        which way the rounding currently goes: halfway cases always go
        away from zero, so the same number is rounded the same way
        whatever the state of the floating point environment. `lrintf`
        is the one that asks.
    """
    return external_call["lroundf", Int64, Float32](x)


def llroundf(x: Float32) -> Int64:
    """C library <math.h> function `llroundf`.

    Link:
        https://man7.org/linux/man-pages/man3/lround.3.html

    Prototype:
        long long llroundf(float x)

    Description:
        Rounds x to the nearest integer, rounding halfway cases away
        from zero, and hands it back as a long long.

    Arguments:
        x: The number to be rounded.

    Return value:
        x rounded to the nearest integer as a long long, or an
        unspecified value where it does not fit in one.

    Notes:
        The float form of `llround`. Unlike `llrintf` this does not
        ask which way the rounding currently goes: halfway cases
        always go away from zero, so the same number is rounded the
        same way whatever the state of the floating point
        environment. `llrintf` is the one that asks.
    """
    return external_call["llroundf", Int64, Float32](x)


def exp2(x: Float64) -> Float64:
    """C library <math.h> function `exp2`.

    Link:
        https://man7.org/linux/man-pages/man3/exp2.3.html

    Prototype:
        double exp2(double x)

    Description:
        Raises two to the power of x.

    Arguments:
        x: The power to raise two to.

    Return value:
        Two raised to x.

    Notes:
        `ldexp` asks the same question but can only be given a whole
        power, and `pow` can be given any base. A whole power of two is
        exact in all three, which is what lets a test compare rather
        than approximate.
    """
    return external_call["exp2", Float64, Float64](x)


def exp2f(x: Float32) -> Float32:
    """C library <math.h> function `exp2f`.

    Link:
        https://man7.org/linux/man-pages/man3/exp2.3.html

    Prototype:
        float exp2f(float x)

    Description:
        Raises two to the power of x, in single precision.

    Arguments:
        x: The power to raise two to.

    Return value:
        Two raised to x, as a float.

    Notes:
        The float form of `exp2`.
    """
    return external_call["exp2f", Float32, Float32](x)


def j0(x: Float64) -> Float64:
    """C library <math.h> function `j0`.

    Link:
        https://man7.org/linux/man-pages/man3/j0.3.html

    Prototype:
        double j0(double x)

    Description:
        The Bessel function of the first kind of order zero at x.

    Arguments:
        x: Where the function is asked for.

    Return value:
        J_0(x).

    Notes:
        SVID and the BSDs put six Bessel calls in `<math.h>` that ISO C
        does not have, and both libcs this package links export all six.
        `j1` is order one and `jn` is any order. The three are pinned
        against each other by their recurrence rather than by a number
        written down here, so a binding that called the wrong one of
        them answers a different question, not merely a different value.
    """
    return external_call["j0", Float64, Float64](x)


def j1(x: Float64) -> Float64:
    """C library <math.h> function `j1`.

    Link:
        https://man7.org/linux/man-pages/man3/j0.3.html

    Prototype:
        double j1(double x)

    Description:
        The Bessel function of the first kind of order one at x.

    Arguments:
        x: Where the function is asked for.

    Return value:
        J_1(x).

    Notes:
        `j0` is order zero and `jn` is any order. At zero this one is
        exactly 0, which is one of the two values a test can write down
        without asking another call.
    """
    return external_call["j1", Float64, Float64](x)


def jn(n: Int32, x: Float64) -> Float64:
    """C library <math.h> function `jn`.

    Link:
        https://man7.org/linux/man-pages/man3/j0.3.html

    Prototype:
        double jn(int n, double x)

    Description:
        The Bessel function of the first kind of order n at x.

    Arguments:
        n: The order. It is the first argument.
        x: Where the function is asked for.

    Return value:
        J_n(x).

    Notes:
        The order comes first, unlike the exponent in `pow` and unlike
        the way the recurrence is written down. `jn(0, x)` is `j0(x)`
        and `jn(1, x)` is `j1(x)`, which is what makes the order of the
        two arguments something a test can ask about: with them swapped,
        `jn(1, 2.0)` is a different number from `jn(2, 1.0)`.
    """
    return external_call["jn", Float64, Int32, Float64](n, x)


def y0(x: Float64) -> Float64:
    """C library <math.h> function `y0`.

    Link:
        https://man7.org/linux/man-pages/man3/j0.3.html

    Prototype:
        double y0(double x)

    Description:
        The Bessel function of the second kind of order zero at x.

    Arguments:
        x: Where the function is asked for.

    Return value:
        Y_0(x).

    Notes:
        The second kind is a different family from the first: `y0(1.0)`
        is not `j0(1.0)`, which is what lets a test say that these six
        calls were not all wired to the same symbol. `y1` is order one
        and `yn` is any order, and the three obey the same recurrence
        as `j0`, `j1` and `jn`.
    """
    return external_call["y0", Float64, Float64](x)


def y1(x: Float64) -> Float64:
    """C library <math.h> function `y1`.

    Link:
        https://man7.org/linux/man-pages/man3/j0.3.html

    Prototype:
        double y1(double x)

    Description:
        The Bessel function of the second kind of order one at x.

    Arguments:
        x: Where the function is asked for.

    Return value:
        Y_1(x).

    Notes:
        `y0` is order zero and `yn` is any order. At x = 1 this one is
        negative while `j1` is positive, so the two families cannot be
        confused with each other there.
    """
    return external_call["y1", Float64, Float64](x)


def yn(n: Int32, x: Float64) -> Float64:
    """C library <math.h> function `yn`.

    Link:
        https://man7.org/linux/man-pages/man3/j0.3.html

    Prototype:
        double yn(int n, double x)

    Description:
        The Bessel function of the second kind of order n at x.

    Arguments:
        n: The order. It is the first argument.
        x: Where the function is asked for.

    Return value:
        Y_n(x).

    Notes:
        The order comes first, as it does in `jn`. `yn(2, 1.0)` is what
        `y0(1.0)` and `y1(1.0)` say it is by the recurrence, so this
        one is checked against its own two neighbours rather than
        against a value written down in the test.
    """
    return external_call["yn", Float64, Int32, Float64](n, x)


def erfc(arg: Float64) -> Float64:
    """C library <math.h> function `erfc`.

    Link:
        https://man7.org/linux/man-pages/man3/erf.3.html

    Prototype:
        double erfc(double arg)

    Description:
        Computes the complementary error function, one minus the error
        function at the same point.

    Arguments:
        arg: The point to evaluate it at.

    Return value:
        One minus the error function at `arg`.

    Notes:
        `erf` is the other half of the pair, and the two are pinned
        against each other: `erf(x)` and `erfc(x)` add up to one. This
        is the one to ask about a large positive `arg`, where `erf`
        has rounded to one and subtracting it from one would leave
        nothing at all.
    """
    return external_call["erfc", Float64, Float64](arg)


def erfcf(arg: Float32) -> Float32:
    """C library <math.h> function `erfcf`.

    Link:
        https://man7.org/linux/man-pages/man3/erf.3.html

    Prototype:
        float erfcf(float arg)

    Description:
        Computes the complementary error function in single precision.

    Arguments:
        arg: The point to evaluate it at.

    Return value:
        One minus `erff(arg)`, as a float.

    Notes:
        The float form of `erfc`, and the other half of `erff`. Adding
        those two gives one only to single precision, so a test asks
        for a float-sized agreement rather than an exact one.
    """
    return external_call["erfcf", Float32, Float32](arg)


def exp10(x: Float64) -> Float64:
    """Libc C23 `<math.h>` function `exp10`.

    Prototype:
        double exp10<built-in function >(double x)

    Description:
        Ten raised to `x`, the base-ten counterpart of `exp`.

    Args:
        x: The exponent.

    Returns:
        Ten to the power `x`, as a `Float64`.

    Notes:
        A glibc C23 word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["exp10", Float64, Float64](x)
    else:
        return 0.0


def roundeven(x: Float64) -> Float64:
    """Libc C23 `<math.h>` function `roundeven`.

    Prototype:
        double roundeven(double x)

    Description:
        The nearest integer to `x`, with halfway cases going to the even integer.

    Args:
        x: The number to round.

    Returns:
        The nearest whole number, as a `Float64`.

    Notes:
        A glibc C23 word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["roundeven", Float64, Float64](x)
    else:
        return 0.0


def nextup(x: Float64) -> Float64:
    """Libc C23 `<math.h>` function `nextup`.

    Prototype:
        double nextup(double x)

    Description:
        The next representable number above `x` in the direction of positive infinity.

    Args:
        x: The starting number.

    Returns:
        The representable number immediately above `x`.

    Notes:
        A glibc C23 word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["nextup", Float64, Float64](x)
    else:
        return 0.0


def nextdown(x: Float64) -> Float64:
    """Libc C23 `<math.h>` function `nextdown`.

    Prototype:
        double nextdown(double x)

    Description:
        The next representable number below `x` in the direction of negative infinity.

    Args:
        x: The starting number.

    Returns:
        The representable number immediately below `x`.

    Notes:
        A glibc C23 word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["nextdown", Float64, Float64](x)
    else:
        return 0.0


def fmaxmag(x: Float64, y: Float64) -> Float64:
    """Libc C23 `<math.h>` function `fmaxmag`.

    Prototype:
        double fmaxmag(double x, double y)

    Description:
        Whichever of `x` and `y` has the greater magnitude; when the magnitudes tie, the greater of the two.

    Args:
        x: The first number.
        y: The second number.

    Returns:
        The number of greater magnitude, with sign kept.

    Notes:
        A glibc C23 word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fmaxmag", Float64, Float64, Float64](x, y)
    else:
        return 0.0


def fminmag(x: Float64, y: Float64) -> Float64:
    """Libc C23 `<math.h>` function `fminmag`.

    Prototype:
        double fminmag(double x, double y)

    Description:
        Whichever of `x` and `y` has the smaller magnitude; when the magnitudes tie, the lesser of the two.

    Args:
        x: The first number.
        y: The second number.

    Returns:
        The number of smaller magnitude, with sign kept.

    Notes:
        A glibc C23 word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fminmag", Float64, Float64, Float64](x, y)
    else:
        return 0.0


def canonicalize(cx: c_ptr[Float64], x: c_ptr[Float64]) -> Int32:
    """Libc C23 `<math.h>` function `canonicalize`.

    Prototype:
        int canonicalize(double *cx, const double *x)

    Description:
        Writes the canonical form of `x` into the room at `cx`.

    Args:
        cx: Where the canonical number is written, from `unsafe_alloc[Float64](1)`.
        x: The number to canonicalize.

    Returns:
        0 when the writing succeeded, non-zero otherwise.

    Notes:
        A glibc C23 word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "canonicalize", Int32, c_ptr[Float64], c_ptr[Float64]
        ](cx, x)
    else:
        return Int32(-1)


def getpayload(x: c_ptr[Float64]) -> Float64:
    """Libc C23 `<math.h>` function `getpayload`.

    Prototype:
        double getpayload(const double *x)

    Description:
        The quiet NaN payload carried by the number at `x`.

    Args:
        x: The number to read, from `unsafe_alloc[Float64](1)`.

    Returns:
        The payload as a number when `x` is a NaN, and a negative value otherwise.

    Notes:
        A glibc C23 word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["getpayload", Float64, c_ptr[Float64]](x)
    else:
        return 0.0


def setpayload(x: c_ptr[Float64], payload: Float64) -> Int32:
    """Libc C23 `<math.h>` function `setpayload`.

    Prototype:
        int setpayload(double *x, double payload)

    Description:
        Writes a quiet NaN carrying `payload` into the room at `x`.

    Args:
        x: Where the NaN is written, from `unsafe_alloc[Float64](1)`.
        payload: The payload to carry.

    Returns:
        0 on glibc when the writing succeeded, non-zero otherwise.

    Notes:
        A glibc C23 word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["setpayload", Int32, c_ptr[Float64], Float64](
            x, payload
        )
    else:
        return Int32(-1)


def setpayloadsig(x: c_ptr[Float64], payload: Float64) -> Int32:
    """Libc C23 `<math.h>` function `setpayloadsig`.

    Prototype:
        int setpayloadsig(double *x, double payload)

    Description:
        Writes a signalling NaN carrying `payload` into the room at `x`.

    Args:
        x: Where the NaN is written, from `unsafe_alloc[Float64](1)`.
        payload: The payload to carry.

    Returns:
        0 on glibc when the writing succeeded, non-zero otherwise.

    Notes:
        A glibc C23 word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["setpayloadsig", Int32, c_ptr[Float64], Float64](
            x, payload
        )
    else:
        return Int32(-1)


def totalorder(x: c_ptr[Float64], y: c_ptr[Float64]) -> Int32:
    """Libc C23 `<math.h>` function `totalorder`.

    Prototype:
        int totalorder(const double *x, const double *y)

    Description:
        Total ordering of two numbers, including NaNs and signed zeroes, as the
        floating-point standard defines it.

    Args:
        x: The first number, from `unsafe_alloc[Float64](1)`.
        y: The second number.

    Returns:
        Non-zero when `x` comes before `y` in the total order, zero otherwise.

    Notes:
        A glibc C23 word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "totalorder", Int32, c_ptr[Float64], c_ptr[Float64]
        ](x, y)
    else:
        return Int32(-1)


def totalordermag(x: c_ptr[Float64], y: c_ptr[Float64]) -> Int32:
    """Libc C23 `<math.h>` function `totalordermag`.

    Prototype:
        int totalordermag(const double *x, const double *y)

    Description:
        Total ordering of the magnitudes of two numbers, ignoring their signs.

    Args:
        x: The first number, from `unsafe_alloc[Float64](1)`.
        y: The second number.

    Returns:
        Non-zero when the magnitude of `x` comes before that of `y`, zero otherwise.

    Notes:
        A glibc C23 word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "totalordermag", Int32, c_ptr[Float64], c_ptr[Float64]
        ](x, y)
    else:
        return Int32(-1)


def exp10f(x: Float32) -> Float32:
    """Libc C23 `<math.h>` function `exp10f`.

    Prototype:
        float exp10<built-in function >(float x)

    Description:
        Ten raised to `x`, the base-ten counterpart of `exp`.

    Args:
        x: The exponent.

    Returns:
        Ten to the power `x`, as a `Float32`.

    Notes:
        A glibc C23 word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["exp10f", Float32, Float32](x)
    else:
        return 0.0


def roundevenf(x: Float32) -> Float32:
    """Libc C23 `<math.h>` function `roundevenf`.

    Prototype:
        float roundevenf(float x)

    Description:
        The nearest integer to `x`, with halfway cases going to the even integer.

    Args:
        x: The number to round.

    Returns:
        The nearest whole number, as a `Float32`.

    Notes:
        A glibc C23 word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["roundevenf", Float32, Float32](x)
    else:
        return 0.0


def nextupf(x: Float32) -> Float32:
    """Libc C23 `<math.h>` function `nextupf`.

    Prototype:
        float nextupf(float x)

    Description:
        The next representable number above `x` in the direction of positive infinity.

    Args:
        x: The starting number.

    Returns:
        The representable number immediately above `x`.

    Notes:
        A glibc C23 word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["nextupf", Float32, Float32](x)
    else:
        return 0.0


def nextdownf(x: Float32) -> Float32:
    """Libc C23 `<math.h>` function `nextdownf`.

    Prototype:
        float nextdownf(float x)

    Description:
        The next representable number below `x` in the direction of negative infinity.

    Args:
        x: The starting number.

    Returns:
        The representable number immediately below `x`.

    Notes:
        A glibc C23 word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["nextdownf", Float32, Float32](x)
    else:
        return 0.0


def fmaxmagf(x: Float32, y: Float32) -> Float32:
    """Libc C23 `<math.h>` function `fmaxmagf`.

    Prototype:
        float fmaxmagf(float x, float y)

    Description:
        Whichever of `x` and `y` has the greater magnitude; when the magnitudes tie, the greater of the two.

    Args:
        x: The first number.
        y: The second number.

    Returns:
        The number of greater magnitude, with sign kept.

    Notes:
        A glibc C23 word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fmaxmagf", Float32, Float32, Float32](x, y)
    else:
        return 0.0


def fminmagf(x: Float32, y: Float32) -> Float32:
    """Libc C23 `<math.h>` function `fminmagf`.

    Prototype:
        float fminmagf(float x, float y)

    Description:
        Whichever of `x` and `y` has the smaller magnitude; when the magnitudes tie, the lesser of the two.

    Args:
        x: The first number.
        y: The second number.

    Returns:
        The number of smaller magnitude, with sign kept.

    Notes:
        A glibc C23 word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fminmagf", Float32, Float32, Float32](x, y)
    else:
        return 0.0


def canonicalizef(cx: c_ptr[Float32], x: c_ptr[Float32]) -> Int32:
    """Libc C23 `<math.h>` function `canonicalizef`.

    Prototype:
        int canonicalizef(float *cx, const float *x)

    Description:
        Writes the canonical form of `x` into the room at `cx`.

    Args:
        cx: Where the canonical number is written, from `unsafe_alloc[Float32](1)`.
        x: The number to canonicalize.

    Returns:
        0 when the writing succeeded, non-zero otherwise.

    Notes:
        A glibc C23 word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "canonicalizef", Int32, c_ptr[Float32], c_ptr[Float32]
        ](cx, x)
    else:
        return Int32(-1)


def getpayloadf(x: c_ptr[Float32]) -> Float32:
    """Libc C23 `<math.h>` function `getpayloadf`.

    Prototype:
        float getpayloadf(const float *x)

    Description:
        The quiet NaN payload carried by the number at `x`.

    Args:
        x: The number to read, from `unsafe_alloc[Float32](1)`.

    Returns:
        The payload as a number when `x` is a NaN, and a negative value otherwise.

    Notes:
        A glibc C23 word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["getpayloadf", Float32, c_ptr[Float32]](x)
    else:
        return 0.0


def setpayloadf(x: c_ptr[Float32], payload: Float32) -> Int32:
    """Libc C23 `<math.h>` function `setpayloadf`.

    Prototype:
        int setpayloadf(float *x, float payload)

    Description:
        Writes a quiet NaN carrying `payload` into the room at `x`.

    Args:
        x: Where the NaN is written, from `unsafe_alloc[Float32](1)`.
        payload: The payload to carry.

    Returns:
        0 on glibc when the writing succeeded, non-zero otherwise.

    Notes:
        A glibc C23 word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["setpayloadf", Int32, c_ptr[Float32], Float32](
            x, payload
        )
    else:
        return Int32(-1)


def setpayloadsigf(x: c_ptr[Float32], payload: Float32) -> Int32:
    """Libc C23 `<math.h>` function `setpayloadsigf`.

    Prototype:
        int setpayloadsigf(float *x, float payload)

    Description:
        Writes a signalling NaN carrying `payload` into the room at `x`.

    Args:
        x: Where the NaN is written, from `unsafe_alloc[Float32](1)`.
        payload: The payload to carry.

    Returns:
        0 on glibc when the writing succeeded, non-zero otherwise.

    Notes:
        A glibc C23 word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["setpayloadsigf", Int32, c_ptr[Float32], Float32](
            x, payload
        )
    else:
        return Int32(-1)


def totalorderf(x: c_ptr[Float32], y: c_ptr[Float32]) -> Int32:
    """Libc C23 `<math.h>` function `totalorderf`.

    Prototype:
        int totalorderf(const float *x, const float *y)

    Description:
        Total ordering of two numbers, including NaNs and signed zeroes, as the
        floating-point standard defines it.

    Args:
        x: The first number, from `unsafe_alloc[Float32](1)`.
        y: The second number.

    Returns:
        Non-zero when `x` comes before `y` in the total order, zero otherwise.

    Notes:
        A glibc C23 word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "totalorderf", Int32, c_ptr[Float32], c_ptr[Float32]
        ](x, y)
    else:
        return Int32(-1)


def totalordermagf(x: c_ptr[Float32], y: c_ptr[Float32]) -> Int32:
    """Libc C23 `<math.h>` function `totalordermagf`.

    Prototype:
        int totalordermagf(const float *x, const float *y)

    Description:
        Total ordering of the magnitudes of two numbers, ignoring their signs.

    Args:
        x: The first number, from `unsafe_alloc[Float32](1)`.
        y: The second number.

    Returns:
        Non-zero when the magnitude of `x` comes before that of `y`, zero otherwise.

    Notes:
        A glibc C23 word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "totalordermagf", Int32, c_ptr[Float32], c_ptr[Float32]
        ](x, y)
    else:
        return Int32(-1)


def j0f(p0: Float32) -> Float32:
    """Libc C function `j0f`.

    Prototype:
        float j0f(float)

    Description:
        Bessel function of the first kind of order zero, for a float.

    Args:
        p0: The float C takes.

    Returns:
        The number chosen, or a quiet NaN where the rule asks for one.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["j0f", Float32, Float32](p0)
    else:
        return 0.0


def j1f(p0: Float32) -> Float32:
    """Libc C function `j1f`.

    Prototype:
        float j1f(float)

    Description:
        Bessel function of the first kind of order one, for a float.

    Args:
        p0: The float C takes.

    Returns:
        The number chosen, or a quiet NaN where the rule asks for one.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["j1f", Float32, Float32](p0)
    else:
        return 0.0


def jnf(p0: c_int, p1: Float32) -> Float32:
    """Libc C function `jnf`.

    Prototype:
        float jnf(int, float)

    Description:
        Bessel function of the first kind of an integer order, for a float.

    Args:
        p0: The int C takes.
        p1: The float C takes.

    Returns:
        The number chosen, or a quiet NaN where the rule asks for one.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["jnf", Float32, c_int, Float32](p0, p1)
    else:
        return 0.0


def y0f(p0: Float32) -> Float32:
    """Libc C function `y0f`.

    Prototype:
        float y0f(float)

    Description:
        Bessel function of the second kind of order zero, for a float.

    Args:
        p0: The float C takes.

    Returns:
        The number chosen, or a quiet NaN where the rule asks for one.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["y0f", Float32, Float32](p0)
    else:
        return 0.0


def y1f(p0: Float32) -> Float32:
    """Libc C function `y1f`.

    Prototype:
        float y1f(float)

    Description:
        Bessel function of the second kind of order one, for a float.

    Args:
        p0: The float C takes.

    Returns:
        The number chosen, or a quiet NaN where the rule asks for one.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["y1f", Float32, Float32](p0)
    else:
        return 0.0


def ynf(p0: c_int, p1: Float32) -> Float32:
    """Libc C function `ynf`.

    Prototype:
        float ynf(int, float)

    Description:
        Bessel function of the second kind of an integer order, for a float.

    Args:
        p0: The int C takes.
        p1: The float C takes.

    Returns:
        The number chosen, or a quiet NaN where the rule asks for one.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["ynf", Float32, c_int, Float32](p0, p1)
    else:
        return 0.0


def sincosf(p0: Float32, p1: c_ptr[Float32], p2: c_ptr[Float32]) -> NoneType:
    """Libc C function `sincosf`.

    Prototype:
        void sincosf(float, float *, float *)

    Description:
        Writes the sine into the second argument and the cosine into the third, for a float.

    Args:
        p0: The float C takes.
        p1: The float * C takes.
        p2: The float * C takes.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking does nothing.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call[
            "sincosf", NoneType, Float32, c_ptr[Float32], c_ptr[Float32]
        ](p0, p1, p2)
    else:
        return


def fmaximum(p0: Float64, p1: Float64) -> Float64:
    """Libc C function `fmaximum`.

    Prototype:
        double fmaximum(double, double)

    Description:
        The larger of two numbers under the chosen rule.

    Args:
        p0: The double C takes.
        p1: The double C takes.

    Returns:
        The number chosen, or a quiet NaN where the rule asks for one.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fmaximum", Float64, Float64, Float64](p0, p1)
    else:
        return 0.0


def fmaximumf(p0: Float32, p1: Float32) -> Float32:
    """Libc C function `fmaximumf`.

    Prototype:
        float fmaximumf(float, float)

    Description:
        The float half of the same choice between two numbers.

    Args:
        p0: The float C takes.
        p1: The float C takes.

    Returns:
        The number chosen, or a quiet NaN where the rule asks for one.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fmaximumf", Float32, Float32, Float32](p0, p1)
    else:
        return 0.0


def fmaximum_mag(p0: Float64, p1: Float64) -> Float64:
    """Libc C function `fmaximum_mag`.

    Prototype:
        double fmaximum_mag(double, double)

    Description:
        The larger of two numbers under the chosen rule.

    Args:
        p0: The double C takes.
        p1: The double C takes.

    Returns:
        The number chosen, or a quiet NaN where the rule asks for one.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fmaximum_mag", Float64, Float64, Float64](p0, p1)
    else:
        return 0.0


def fmaximum_magf(p0: Float32, p1: Float32) -> Float32:
    """Libc C function `fmaximum_magf`.

    Prototype:
        float fmaximum_magf(float, float)

    Description:
        The float half of the same choice between two numbers.

    Args:
        p0: The float C takes.
        p1: The float C takes.

    Returns:
        The number chosen, or a quiet NaN where the rule asks for one.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fmaximum_magf", Float32, Float32, Float32](p0, p1)
    else:
        return 0.0


def fmaximum_num(p0: Float64, p1: Float64) -> Float64:
    """Libc C function `fmaximum_num`.

    Prototype:
        double fmaximum_num(double, double)

    Description:
        The larger of two numbers under the chosen rule.

    Args:
        p0: The double C takes.
        p1: The double C takes.

    Returns:
        The number chosen, or a quiet NaN where the rule asks for one.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fmaximum_num", Float64, Float64, Float64](p0, p1)
    else:
        return 0.0


def fmaximum_numf(p0: Float32, p1: Float32) -> Float32:
    """Libc C function `fmaximum_numf`.

    Prototype:
        float fmaximum_numf(float, float)

    Description:
        The float half of the same choice between two numbers.

    Args:
        p0: The float C takes.
        p1: The float C takes.

    Returns:
        The number chosen, or a quiet NaN where the rule asks for one.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fmaximum_numf", Float32, Float32, Float32](p0, p1)
    else:
        return 0.0


def fmaximum_mag_num(p0: Float64, p1: Float64) -> Float64:
    """Libc C function `fmaximum_mag_num`.

    Prototype:
        double fmaximum_mag_num(double, double)

    Description:
        The larger of two numbers under the chosen rule.

    Args:
        p0: The double C takes.
        p1: The double C takes.

    Returns:
        The number chosen, or a quiet NaN where the rule asks for one.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fmaximum_mag_num", Float64, Float64, Float64](
            p0, p1
        )
    else:
        return 0.0


def fmaximum_mag_numf(p0: Float32, p1: Float32) -> Float32:
    """Libc C function `fmaximum_mag_numf`.

    Prototype:
        float fmaximum_mag_numf(float, float)

    Description:
        The float half of the same choice between two numbers.

    Args:
        p0: The float C takes.
        p1: The float C takes.

    Returns:
        The number chosen, or a quiet NaN where the rule asks for one.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fmaximum_mag_numf", Float32, Float32, Float32](
            p0, p1
        )
    else:
        return 0.0


def fminimum(p0: Float64, p1: Float64) -> Float64:
    """Libc C function `fminimum`.

    Prototype:
        double fminimum(double, double)

    Description:
        The smaller of two numbers under the chosen rule.

    Args:
        p0: The double C takes.
        p1: The double C takes.

    Returns:
        The number chosen, or a quiet NaN where the rule asks for one.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fminimum", Float64, Float64, Float64](p0, p1)
    else:
        return 0.0


def fminimumf(p0: Float32, p1: Float32) -> Float32:
    """Libc C function `fminimumf`.

    Prototype:
        float fminimumf(float, float)

    Description:
        The float half of the same choice between two numbers.

    Args:
        p0: The float C takes.
        p1: The float C takes.

    Returns:
        The number chosen, or a quiet NaN where the rule asks for one.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fminimumf", Float32, Float32, Float32](p0, p1)
    else:
        return 0.0


def fminimum_mag(p0: Float64, p1: Float64) -> Float64:
    """Libc C function `fminimum_mag`.

    Prototype:
        double fminimum_mag(double, double)

    Description:
        The smaller of two numbers under the chosen rule.

    Args:
        p0: The double C takes.
        p1: The double C takes.

    Returns:
        The number chosen, or a quiet NaN where the rule asks for one.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fminimum_mag", Float64, Float64, Float64](p0, p1)
    else:
        return 0.0


def fminimum_magf(p0: Float32, p1: Float32) -> Float32:
    """Libc C function `fminimum_magf`.

    Prototype:
        float fminimum_magf(float, float)

    Description:
        The float half of the same choice between two numbers.

    Args:
        p0: The float C takes.
        p1: The float C takes.

    Returns:
        The number chosen, or a quiet NaN where the rule asks for one.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fminimum_magf", Float32, Float32, Float32](p0, p1)
    else:
        return 0.0


def fminimum_num(p0: Float64, p1: Float64) -> Float64:
    """Libc C function `fminimum_num`.

    Prototype:
        double fminimum_num(double, double)

    Description:
        The smaller of two numbers under the chosen rule.

    Args:
        p0: The double C takes.
        p1: The double C takes.

    Returns:
        The number chosen, or a quiet NaN where the rule asks for one.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fminimum_num", Float64, Float64, Float64](p0, p1)
    else:
        return 0.0


def fminimum_numf(p0: Float32, p1: Float32) -> Float32:
    """Libc C function `fminimum_numf`.

    Prototype:
        float fminimum_numf(float, float)

    Description:
        The float half of the same choice between two numbers.

    Args:
        p0: The float C takes.
        p1: The float C takes.

    Returns:
        The number chosen, or a quiet NaN where the rule asks for one.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fminimum_numf", Float32, Float32, Float32](p0, p1)
    else:
        return 0.0


def fminimum_mag_num(p0: Float64, p1: Float64) -> Float64:
    """Libc C function `fminimum_mag_num`.

    Prototype:
        double fminimum_mag_num(double, double)

    Description:
        The smaller of two numbers under the chosen rule.

    Args:
        p0: The double C takes.
        p1: The double C takes.

    Returns:
        The number chosen, or a quiet NaN where the rule asks for one.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fminimum_mag_num", Float64, Float64, Float64](
            p0, p1
        )
    else:
        return 0.0


def fminimum_mag_numf(p0: Float32, p1: Float32) -> Float32:
    """Libc C function `fminimum_mag_numf`.

    Prototype:
        float fminimum_mag_numf(float, float)

    Description:
        The float half of the same choice between two numbers.

    Args:
        p0: The float C takes.
        p1: The float C takes.

    Returns:
        The number chosen, or a quiet NaN where the rule asks for one.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fminimum_mag_numf", Float32, Float32, Float32](
            p0, p1
        )
    else:
        return 0.0


def drem(p0: Float64, p1: Float64) -> Float64:
    """Libc C function `drem`.

    Prototype:
        double drem(double, double)

    Description:
        The C math function drem.

    Args:
        p0: The double C takes.
        p1: The double C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["drem", Float64, Float64, Float64](p0, p1)
    else:
        return 0.0


def dremf(p0: Float32, p1: Float32) -> Float32:
    """Libc C function `dremf`.

    Prototype:
        float dremf(float, float)

    Description:
        The C math function dremf.

    Args:
        p0: The float C takes.
        p1: The float C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["dremf", Float32, Float32, Float32](p0, p1)
    else:
        return 0.0


def scalb(p0: Float64, p1: Float64) -> Float64:
    """Libc C function `scalb`.

    Prototype:
        double scalb(double, double)

    Description:
        The C math function scalb.

    Args:
        p0: The double C takes.
        p1: The double C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["scalb", Float64, Float64, Float64](p0, p1)
    else:
        return 0.0


def scalbf(p0: Float32, p1: Float32) -> Float32:
    """Libc C function `scalbf`.

    Prototype:
        float scalbf(float, float)

    Description:
        The C math function scalbf.

    Args:
        p0: The float C takes.
        p1: The float C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["scalbf", Float32, Float32, Float32](p0, p1)
    else:
        return 0.0


def significand(p0: Float64) -> Float64:
    """Libc C function `significand`.

    Prototype:
        double significand(double)

    Description:
        The C math function significand.

    Args:
        p0: The double C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["significand", Float64, Float64](p0)
    else:
        return 0.0


def significandf(p0: Float32) -> Float32:
    """Libc C function `significandf`.

    Prototype:
        float significandf(float)

    Description:
        The C math function significandf.

    Args:
        p0: The float C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["significandf", Float32, Float32](p0)
    else:
        return 0.0


def llogb(p0: Float64) -> c_long:
    """Libc C function `llogb`.

    Prototype:
        long int llogb(double)

    Description:
        The C math function llogb.

    Args:
        p0: The double C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with c_long(0) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["llogb", c_long, Float64](p0)
    else:
        return c_long(0)


def llogbf(p0: Float32) -> c_long:
    """Libc C function `llogbf`.

    Prototype:
        long int llogbf(float)

    Description:
        The C math function llogbf.

    Args:
        p0: The float C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with c_long(0) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["llogbf", c_long, Float32](p0)
    else:
        return c_long(0)


def isinf(p0: Float64) -> c_int:
    """Libc C function `isinf`.

    Prototype:
        int isinf(double)

    Description:
        The C math function isinf.

    Args:
        p0: The double C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["isinf", c_int, Float64](p0)
    else:
        return Int32(-1)


def isinff(p0: Float32) -> c_int:
    """Libc C function `isinff`.

    Prototype:
        int isinff(float)

    Description:
        The C math function isinff.

    Args:
        p0: The float C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["isinff", c_int, Float32](p0)
    else:
        return Int32(-1)


def isnan(p0: Float64) -> c_int:
    """Libc C function `isnan`.

    Prototype:
        int isnan(double)

    Description:
        The C math function isnan.

    Args:
        p0: The double C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["isnan", c_int, Float64](p0)
    else:
        return Int32(-1)


def isnanf(p0: Float32) -> c_int:
    """Libc C function `isnanf`.

    Prototype:
        int isnanf(float)

    Description:
        The C math function isnanf.

    Args:
        p0: The float C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int32(-1) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["isnanf", c_int, Float32](p0)
    else:
        return Int32(-1)


def fadd(p0: Float64, p1: Float64) -> Float32:
    """Libc C function `fadd`.

    Prototype:
        float fadd(double, double)

    Description:
        The C math function fadd.

    Args:
        p0: The double C takes.
        p1: The double C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fadd", Float32, Float64, Float64](p0, p1)
    else:
        return 0.0


def fdiv(p0: Float64, p1: Float64) -> Float32:
    """Libc C function `fdiv`.

    Prototype:
        float fdiv(double, double)

    Description:
        The C math function fdiv.

    Args:
        p0: The double C takes.
        p1: The double C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fdiv", Float32, Float64, Float64](p0, p1)
    else:
        return 0.0


def ffma(p0: Float64, p1: Float64, p2: Float64) -> Float32:
    """Libc C function `ffma`.

    Prototype:
        float ffma(double, double, double)

    Description:
        The C math function ffma.

    Args:
        p0: The double C takes.
        p1: The double C takes.
        p2: The double C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["ffma", Float32, Float64, Float64, Float64](
            p0, p1, p2
        )
    else:
        return 0.0


def fmul(p0: Float64, p1: Float64) -> Float32:
    """Libc C function `fmul`.

    Prototype:
        float fmul(double, double)

    Description:
        The C math function fmul.

    Args:
        p0: The double C takes.
        p1: The double C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fmul", Float32, Float64, Float64](p0, p1)
    else:
        return 0.0


def fsqrt(p0: Float64) -> Float32:
    """Libc C function `fsqrt`.

    Prototype:
        float fsqrt(double)

    Description:
        The C math function fsqrt.

    Args:
        p0: The double C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fsqrt", Float32, Float64](p0)
    else:
        return 0.0


def fsub(p0: Float64, p1: Float64) -> Float32:
    """Libc C function `fsub`.

    Prototype:
        float fsub(double, double)

    Description:
        The C math function fsub.

    Args:
        p0: The double C takes.
        p1: The double C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with 0.0 and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fsub", Float32, Float64, Float64](p0, p1)
    else:
        return 0.0


def fromfp(p0: Float64, p1: c_int, p2: c_uint) -> Int64:
    """Libc C function `fromfp`.

    Prototype:
        __intmax_t fromfp(double, int, unsigned int)

    Description:
        The C math function fromfp.

    Args:
        p0: The double C takes.
        p1: The int C takes.
        p2: The unsigned int C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int64(0) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fromfp", Int64, Float64, c_int, c_uint](
            p0, p1, p2
        )
    else:
        return Int64(0)


def fromfpf(p0: Float32, p1: c_int, p2: c_uint) -> Int64:
    """Libc C function `fromfpf`.

    Prototype:
        __intmax_t fromfpf(float, int, unsigned int)

    Description:
        The C math function fromfpf.

    Args:
        p0: The float C takes.
        p1: The int C takes.
        p2: The unsigned int C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int64(0) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fromfpf", Int64, Float32, c_int, c_uint](
            p0, p1, p2
        )
    else:
        return Int64(0)


def fromfpx(p0: Float64, p1: c_int, p2: c_uint) -> Int64:
    """Libc C function `fromfpx`.

    Prototype:
        __intmax_t fromfpx(double, int, unsigned int)

    Description:
        The C math function fromfpx.

    Args:
        p0: The double C takes.
        p1: The int C takes.
        p2: The unsigned int C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int64(0) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fromfpx", Int64, Float64, c_int, c_uint](
            p0, p1, p2
        )
    else:
        return Int64(0)


def fromfpxf(p0: Float32, p1: c_int, p2: c_uint) -> Int64:
    """Libc C function `fromfpxf`.

    Prototype:
        __intmax_t fromfpxf(float, int, unsigned int)

    Description:
        The C math function fromfpxf.

    Args:
        p0: The float C takes.
        p1: The int C takes.
        p2: The unsigned int C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with Int64(0) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["fromfpxf", Int64, Float32, c_int, c_uint](
            p0, p1, p2
        )
    else:
        return Int64(0)


def ufromfp(p0: Float64, p1: c_int, p2: c_uint) -> UInt64:
    """Libc C function `ufromfp`.

    Prototype:
        __uintmax_t ufromfp(double, int, unsigned int)

    Description:
        The C math function ufromfp.

    Args:
        p0: The double C takes.
        p1: The int C takes.
        p2: The unsigned int C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with UInt64(0) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["ufromfp", UInt64, Float64, c_int, c_uint](
            p0, p1, p2
        )
    else:
        return UInt64(0)


def ufromfpf(p0: Float32, p1: c_int, p2: c_uint) -> UInt64:
    """Libc C function `ufromfpf`.

    Prototype:
        __uintmax_t ufromfpf(float, int, unsigned int)

    Description:
        The C math function ufromfpf.

    Args:
        p0: The float C takes.
        p1: The int C takes.
        p2: The unsigned int C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with UInt64(0) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["ufromfpf", UInt64, Float32, c_int, c_uint](
            p0, p1, p2
        )
    else:
        return UInt64(0)


def ufromfpx(p0: Float64, p1: c_int, p2: c_uint) -> UInt64:
    """Libc C function `ufromfpx`.

    Prototype:
        __uintmax_t ufromfpx(double, int, unsigned int)

    Description:
        The C math function ufromfpx.

    Args:
        p0: The double C takes.
        p1: The int C takes.
        p2: The unsigned int C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with UInt64(0) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["ufromfpx", UInt64, Float64, c_int, c_uint](
            p0, p1, p2
        )
    else:
        return UInt64(0)


def ufromfpxf(p0: Float32, p1: c_int, p2: c_uint) -> UInt64:
    """Libc C function `ufromfpxf`.

    Prototype:
        __uintmax_t ufromfpxf(float, int, unsigned int)

    Description:
        The C math function ufromfpxf.

    Args:
        p0: The float C takes.
        p1: The int C takes.
        p2: The unsigned int C takes.

    Returns:
        What C answers.

    Notes:
        A glibc word; Darwin's library has no symbol behind it, so
        there the asking is answered with UInt64(0) and nothing is written.
    """
    comptime if not CompilationTarget.is_macos():
        return external_call["ufromfpxf", UInt64, Float32, c_int, c_uint](
            p0, p1, p2
        )
    else:
        return UInt64(0)
