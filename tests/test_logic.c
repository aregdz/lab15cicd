#include <assert.h>
#include <stdio.h>
#include "../firmware/logic.h"

int main(void) {
    assert(led_next(0U) == 1U);
    assert(led_next(1U) == 0U);
    assert(led_next(123U) == 0U);
    puts("HOST UNIT TESTS PASS: 3 checks");
    return 0;
}
