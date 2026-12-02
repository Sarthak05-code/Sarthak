#include <stdio.h>


int buffer[100]; // 100 * int(4) -> 400

int main(void) {

  auto size = sizeof(buffer);

  auto x = 10;
  int *p = &x;

  if (p == nullptr) {
      printf("Error. \n");
  } else {
      printf("Not an error. \n ");
  }

  printf("The size is %llu", size);

  return 0;
}
