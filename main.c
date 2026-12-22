#include <stdio.h>
#include <string.h>

int main(void) {

  char name[10] = "Sarthak";
  char reverse_name[10];
  int name_len = strlen(name);

  for (int i = 0; name[i] != '\0'; ++i) {
    for (int j = name_len; j >= 0; --j) {
        // index 0 -> k
        // index 1 -> a
        // and so on..
      reverse_name[i] = name[j];
    }
  }

  printf("The name is  : %s", reverse_name);

  return 0;
}
