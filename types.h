#pragma once
#include <stdint.h>
typedef unsigned long long UUID;
typedef uint32_t u32;
typedef uint64_t u64;

typedef struct {
  UUID number;

} METRO_MIX;

typedef enum Level { Low, Medium, Large } Level;

static inline METRO_MIX Testcaller(UUID value) {
  METRO_MIX mix = {.number = value};
  return mix;
}
static inline UUID enumToMultiplier(Level level) {
  switch (level) {
  case Low:
    return 2;
  case Medium:
    return 5;
  case Large:
    return 10;
  default:
    return 1; // default can be treated as return 1.
  }
}

static inline METRO_MIX levelRaiser(UUID value, Level level) {
  METRO_MIX mix = {.number = value};
  UUID answer = mix.number * enumToMultiplier(level);
  mix.number = answer;
  return mix;
}

/// random number generator custom version.

typedef struct {
  u64 state;
  u64 inc;
} prng_t;

void prng_seed(prng_t *rng, u64 initial_seed);
u32 prng_next(prng_t *rng);
u32 prng_next_limit(prng_t *rng, u32 limit);

void my_srand(u64 seed);
u32 my_rand_limit(u32 limit);
