#include "main.c"
#include "types.h"
#include <stdio.h>

int main(void) {
  my_srand(0);

  printf("Number generator.\n");
  for (int i = 0; i < 10; ++i) {
    printf("Number: %d -> %u\n", i + 1, my_rand_limit(6));
  }

  printf("Independent ThreadSafe Engine. \n");
  prng_t enemy_ai;
  prng_seed(&enemy_ai, 12345);
  for (int i = 0; i < 10; ++i) {
    printf("Enemy choice: %u.\n", prng_next_limit(&enemy_ai, 100));
  }

  return 0;
}
