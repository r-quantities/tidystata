#include "cpp11.hpp"

// Recognize the ordinary ASCII subset of destring's grammar. Conversion
// stays in R, including rounding, signed zero and overflow behavior.
[[cpp11::register]] bool plain_decimal_text(cpp11::strings x)
{
    for (R_xlen_t i = 0; i < x.size(); ++i) {
        if (i % 65536 == 0) cpp11::check_user_interrupt();
        SEXP value = STRING_ELT(x, i);
        if (value == NA_STRING) continue;
        const char* p = CHAR(value);
        if (*p == '+' || *p == '-') ++p;
        const char* start = p;
        while (*p >= '0' && *p <= '9') ++p;
        if (p == start) return false;
        if (*p == '.') {
            ++p;
            while (*p >= '0' && *p <= '9') ++p;
        }
        if (*p) return false;
    }
    return true;
}
