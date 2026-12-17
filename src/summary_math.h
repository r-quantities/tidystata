#pragma once

#include "r_math.h"
#include <cstdint>
#include <cstring>
#include <vector>

namespace {
double summary_mean(const std::vector<double>& x, bool& reusable)
{
    long double total = 0;
    for (double value : x) total += value;
    reusable = std::isfinite(static_cast<double>(total));
    if (reusable) {
        total /= x.size();
    } else {
        total = 0;
        for (double value : x) total += value / x.size();
    }
    if (std::isfinite(static_cast<double>(total))) {
        long double residual = 0;
        for (double value : x) residual += value - total;
        total += residual / x.size();
    }
    return static_cast<double>(total);
}

double summary_sd_from_center(const std::vector<double>& x, double center)
{
    if (x.size() <= 1) return NA_REAL;
    long double total = 0;
    for (double value : x) {
        const long double deviation = value - static_cast<long double>(center);
        total += deviation * deviation;
    }
    return r_sqrt(static_cast<double>(total / (x.size() - 1)));
}

double summary_sd(const std::vector<double>& x)
{
    if (x.size() <= 1) return NA_REAL;
    long double total = 0;
    for (double value : x) {
        if (std::isnan(value)) return NA_REAL;
        total += value;
    }
    long double center = total / x.size();
    if (std::isfinite(static_cast<double>(center))) {
        total = 0;
        for (double value : x) total += value - center;
        center += total / x.size();
    }
    return summary_sd_from_center(x, static_cast<double>(center));
}

uint64_t summary_sort_key(double value)
{
    if (std::isnan(value)) return UINT64_MAX;
    uint64_t bits;
    // R's stable numeric ordering treats signed zeros and missing payloads as
    // ties. Preserve the original doubles while sorting by normalized keys.
    if (value == 0) value = 0;
    std::memcpy(&bits, &value, sizeof(bits));
    const uint64_t sign = UINT64_C(1) << 63;
    return bits & sign ? ~bits : bits ^ sign;
}

// Missing values have already been removed. Use a reusable open-addressed
// table with NaN as the empty sentinel. Equal zeros share a hash key.
static int summary_distinct(const std::vector<double>& x, std::vector<double>& slots)
{
    size_t capacity = 8;
    while (capacity < 2 * x.size()) capacity *= 2;
    slots.assign(capacity, NA_REAL);
    int count = 0;
    for (double value : x) {
        uint64_t bits = summary_sort_key(value);
        bits ^= bits >> 33;
        bits *= UINT64_C(0xff51afd7ed558ccd);
        bits ^= bits >> 33;
        size_t slot = bits & (capacity - 1);
        while (!std::isnan(slots[slot]) && slots[slot] != value) {
            slot = (slot + 1) & (capacity - 1);
        }
        if (std::isnan(slots[slot])) {
            slots[slot] = value;
            ++count;
        }
    }
    return count;
}
} // namespace
