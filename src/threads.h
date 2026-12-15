#pragma once

#include "cpp11.hpp"
#include <vector>

int stata_threads(R_xlen_t size);
using stata_task = void (*)(void*, R_xlen_t, int);
// Keep the OpenMP runtime and pragmas in parallel.cpp. The callback remains
// valid for the duration of the synchronous parallel region.
void stata_parallel(R_xlen_t size, int threads, void* context, stata_task task);
bool parallel_summary(int threads, const cpp11::list& columns, const std::vector<int>& positions,
                      const std::vector<int>& ends, int largest, bool need_n, bool need_sd, bool full,
                      cpp11::writable::integers& counts, cpp11::writable::doubles& means,
                      cpp11::writable::doubles& spreads, cpp11::writable::integers& distinct,
                      cpp11::writable::doubles& minima, cpp11::writable::doubles& maxima);

// Each task owns its output. No R calls, allocation or shared reductions
// in workers. The serial path avoids starting the OpenMP runtime team.
template<class F>
inline void stata_for(R_xlen_t size, int threads, F task)
{
    if (threads > 1 && size > 1) {
        cpp11::check_user_interrupt();
        stata_parallel(size, threads, &task, [](void* context, R_xlen_t i, int worker) {
            (*static_cast<F*>(context))(i, worker);
        });
        return;
    }
    for (R_xlen_t i = 0; i < size; ++i) {
        cpp11::check_user_interrupt();
        task(i, 0);
    }
}
