#pragma once

#include <cfloat>
#include <cmath>
#if defined(__SSE2__)
#include <emmintrin.h>
#endif

// sqrt() of a double, correctly rounded as in R's own optimised build. Some
// libm implementations (mingw's x87 routine, called without optimisation)
// round twice, so SSE2 builds use the hardware instruction directly.
inline double r_sqrt(double x)
{
#if defined(__SSE2__)
    return _mm_cvtsd_f64(_mm_sqrt_sd(_mm_set_sd(x), _mm_set_sd(x)));
#else
    return std::sqrt(x);
#endif
}

// Stata-compatible reductions sum terms that have already rounded to
// double. On platforms where long double has no extra precision, keep
// the addition residual separately using Neumaier summation.
class stata_accumulator {
public:
    void add(double value)
    {
#if LDBL_MANT_DIG > DBL_MANT_DIG
        total += value;
#else
        const double next = total + value;
        if (std::isfinite(next)) {
            residual += std::fabs(total) >= std::fabs(value)
                ? (total - next) + value : (value - next) + total;
        } else {
            residual = 0;
        }
        total = next;
#endif
    }

    long double value() const
    {
#if LDBL_MANT_DIG > DBL_MANT_DIG
        return total;
#else
        return total + residual;
#endif
    }

private:
#if LDBL_MANT_DIG > DBL_MANT_DIG
    long double total = 0;
#else
    double total = 0;
    double residual = 0;
#endif
};
