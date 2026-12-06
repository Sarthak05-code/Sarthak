
#include <stdio.h>


#define MAX 5
#define EXIT_FAILURE 0
int top = -1;
int stack[MAX];

void push(int n) {
  if (top == MAX - 1) {
    printf("Stack is full.\n");
    return;
  }

  top++;
  stack[top] = n;

  printf("Value %d added successfully.\n", n);
}

void pop() {
  if (top == -1) {
    printf("Stack is empty.\n");
    return;
  }

  printf("Value %d popped successfully.\n", stack[top]);
  top--;
}

void traverse() {
  if (top == -1) {
    printf("Stack is empty. Nothing to print.\n");
    return;
  }

  printf("Stack elements: ");

  for (int i = 0; i <= top; i++) {
    printf("%d ", stack[i]);
  }

  printf("\n");
}

void peek() {
  if (top == -1) {
    printf("Stack is empty. Nothing to peek.\n");
    return;
  }

  printf("Top of the stack contains: %d\n", stack[top]);
}

int main(void) {
  int choice;
  int value;

  while (1) {
    printf("\n----- STACK MENU -----\n");
    printf("1. Push\n");
    printf("2. Pop\n");
    printf("3. Traverse (Print)\n");
    printf("4. Peek\n");
    printf("5. Exit\n");

    printf("Enter your choice: ");
    scanf("%d", &choice);

    switch (choice) {
    case 1:
      printf("Enter a number to add: ");
      scanf("%d", &value);
      push(value);
      break;

    case 2:
      pop();
      break;

    case 3:
      traverse();
      break;

    case 4:
      peek();
      break;

    case 5:
      printf("Exiting program.\n");
      return EXIT_FAILURE;

    default:
      printf("Enter a correct choice (1-5).\n");
      break;
    }
  }

  return 0;
}
