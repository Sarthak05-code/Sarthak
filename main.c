#include "types.h"

#include <errno.h>
#include <time.h>

#ifdef _WIN32
#include <process.h>
#define getpid _getpid
#else
#include <unistd.h>
#endif

static prng_t global_rng = {0x853c49e6748fea9bULL, 0xda3e39cb94b95bdbULL};
static const u64 PCG_MULTIPLIER = 6364136223846793005ULL;

static u64 gather_system_entropy(u64 user_seed) {
  u64 mix = user_seed;
  mix ^= (u64)time(NULL) << 32;
  mix ^= (u64)clock();
  mix ^= (u64)getpid() << 16;
  return mix;
}

void prng_seed(prng_t *rng, u64 initial_seed) {
  if (!rng)
    return;

  u64 mixed_seed = gather_system_entropy(initial_seed);
  rng->state = 0U;
  rng->inc = (mixed_seed << 1u) | 1u;
  prng_next(rng);
  rng->state += mixed_seed;
  prng_next(rng);
}

u32 prng_next_limit(prng_t *rng, u32 limit) {
  if (!rng || limit == 0) {
    errno = EINVAL;
    return 0;
  }

  u32 threshold = -limit % limit;

  for (;;) {
    u32 r = prng_next(rng);
    if (r >= threshold) {
      return r % limit;
    }
  }
}

void my_srand(u64 seed) { prng_seed(&global_rng, seed); }

u32 my_rand_limit(u32 limit) { return prng_next_limit(&global_rng, limit); }
