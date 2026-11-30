#include "logic.h"

uint32_t led_next(uint32_t state) {
    return state == 0U ? 1U : 0U;
}
