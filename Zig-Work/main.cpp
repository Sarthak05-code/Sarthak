
#include <cmath>
#include <cstdio>


int main() {
  double x = 12.245;

  double different_val[] = {13.9, 12.2, 7.8, 11.2, 9.8};

  // Assume the first element is closest
  double smallest = std::abs(x - different_val[0]);
  double closest = different_val[0];

  for (auto val : different_val) {

    double difference = std::abs(x - val);

    if (difference < smallest) {
      smallest = difference;
      closest = val;
    }
  }

  printf("Closest value: %.3lf\n", closest);
  printf("Smallest difference: %.3lf\n", smallest);

  return 0;
}
