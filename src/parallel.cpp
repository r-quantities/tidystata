#include "threads.h"
#include "numeric_view.h"
#include "summary_math.h"
#ifdef _OPENMP
#include <omp.h>
#endif

// Resolve options and materialize R storage only on the calling thread.
int stata_threads(R_xlen_t size)
{
    if (size < 100000) return 1;
#ifdef _OPENMP
    if (omp_in_parallel()) return 1;
#endif
    SEXP option = Rf_GetOption1(cpp11::safe[Rf_install]("tidystata.threads"));
    if (option == R_NilValue) return 1;
    if ((TYPEOF(option) == INTSXP || TYPEOF(option) == REALSXP) &&
        !Rf_isObject(option) && Rf_xlength(option) == 1) {
        const double n = TYPEOF(option) == INTSXP ? INTEGER_ELT(option, 0) :
            REAL_ELT(option, 0);
        if (n >= 1 && n <= 6 && n == static_cast<int>(n)) {
#ifdef _OPENMP
            return static_cast<int>(n);
#else
            return 1;
#endif
        }
    }
    static bool warned = false;
    if (!warned) {
        warned = true;
        cpp11::warning("Option tidystata.threads must be a whole number from 1 to 6; using one thread.");
    }
    return 1;
}

void stata_parallel(R_xlen_t size, int threads, void* context, stata_task task)
{
#ifdef _OPENMP
#pragma omp parallel for schedule(static) num_threads(threads)
    for (R_xlen_t i = 0; i < size; ++i) task(context, i, omp_get_thread_num());
#else
    for (R_xlen_t i = 0; i < size; ++i) task(context, i, 0);
#endif
}

bool parallel_summary(int threads, const cpp11::list& columns, const std::vector<int>& positions,
                      const std::vector<int>& ends, int largest, bool need_n, bool need_sd, bool full,
                      cpp11::writable::integers& counts, cpp11::writable::doubles& means,
                      cpp11::writable::doubles& spreads, cpp11::writable::integers& distinct,
                      cpp11::writable::doubles& minima, cpp11::writable::doubles& maxima)
{
    const R_xlen_t width = columns.size(), groups = ends.size(), rows = width * groups;
    if (full) {
        for (R_xlen_t j = 0; j < width; ++j)
            if (TYPEOF(VECTOR_ELT(columns, j)) != REALSXP) return false;
    }
    std::vector<std::vector<double>> buffers(threads), tables(threads);
    for (auto& buffer : buffers) buffer.reserve(largest);
    if (full) {
        size_t capacity = 8;
        while (capacity < 2 * static_cast<size_t>(largest)) capacity *= 2;
        for (auto& table : tables) table.reserve(capacity);
    }
    int* number = INTEGER(counts);
    int* unique = INTEGER(distinct);
    double* avg = REAL(means);
    double* sd = REAL(spreads);
    double* minimum = REAL(minima);
    double* maximum = REAL(maxima);
    std::vector<numeric_view> views;
    for (R_xlen_t j = 0; j < width; ++j) {
        SEXP column = VECTOR_ELT(columns, j);
        if (Rf_xlength(column) != static_cast<R_xlen_t>(positions.size()))
            cpp11::stop("Column length must match group keys.");
        views.emplace_back(column);
    }
    stata_for(rows, threads, [&](R_xlen_t task, int worker) {
        const auto j = task / groups, g = task % groups;
        const auto& values = views[j];
        auto& x = buffers[worker];
        auto& slots = tables[worker];
        const int start = g ? ends[g - 1] : 0;
        // Space was reserved on the main thread. Write each value once,
        // advancing only for observed values, and retain the input order.
        x.resize(ends[g] - start);
        size_t observed = 0;
        for (int i = start; i < ends[g]; ++i) {
            const double value = values[positions[i]];
            x[observed] = value;
            observed += !std::isnan(value);
        }
        x.resize(observed);
        const R_xlen_t row = g * width + j;
        if (full) {
            double lo = R_PosInf, hi = R_NegInf;
            for (double value : x) {
                if (value < lo) lo = value;
                if (value > hi) hi = value;
            }
            unique[row] = summary_distinct(x, slots);
            minimum[row] = x.empty() ? NA_REAL : lo;
            maximum[row] = x.empty() ? NA_REAL : hi;
        }
        if (need_n) number[row] = static_cast<int>(x.size());
        bool reusable = false;
        const double center = x.empty() ? NA_REAL : summary_mean(x, reusable);
        avg[row] = center;
        if (need_sd) {
            sd[row] = reusable ? summary_sd_from_center(x, center) : summary_sd(x);
        }
    });
    return true;
}
