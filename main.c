#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct {
  void *data;
  size_t length;
  size_t capacity;
  size_t element_size;
} Vector;

void vector_init(Vector *v, size_t element_size) {
  v->data = NULL;
  v->length = 0;
  v->capacity = 0;
  v->element_size = element_size;
}

int vec_push(Vector *v, const void *value) {
  if (v->length == v->capacity) {
    size_t new_capacity = (v->capacity == 0) ? 4 : v->capacity * 2;

    void *temp = realloc(v->data, new_capacity * v->element_size);

    if (temp == NULL)
      return 0;

    v->data = temp;
    v->capacity = new_capacity;
  }

  void *destination = (char *)v->data + v->length * v->element_size;

  memcpy(destination, value, v->element_size);

  v->length++;

  return 1;
}

void vec_free(Vector *v) {
  free(v->data);
  v->data = NULL;
  v->length = 0;
  v->capacity = 0;
}

int main(void) {
  Vector integers;
  Vector decimals;

  vector_init(&integers, sizeof(int));
  vector_init(&decimals, sizeof(double));

  int a = 10, b = 20, c = 30;

  double x = 10.5, y = 20.5, z = 30.5;

  vec_push(&integers, &a);
  vec_push(&integers, &b);
  vec_push(&integers, &c);

  vec_push(&decimals, &x);
  vec_push(&decimals, &y);
  vec_push(&decimals, &z);

  int *int_data = integers.data;

  double *double_data = decimals.data;

  printf("Integers: ");

  for (size_t i = 0; i < integers.length; i++) {
    printf("%d ", int_data[i]);
  }

  printf("\nDoubles: ");

  for (size_t i = 0; i < decimals.length; i++) {
    printf("%.1f ", double_data[i]);
  }

  vec_free(&integers);
  vec_free(&decimals);

  return 0;
}
