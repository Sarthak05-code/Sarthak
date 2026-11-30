#include <stdio.h>

typedef struct {
  int total_marks;
  float percentage;
  char grade;
  int passed;
  const char *remark;
} StudentResult;

StudentResult calculate_result(int marks1, int marks2, int marks3) {

  int total = marks1 + marks2 + marks3;

  float percentage = (total / 300.0) * 100;

  char grade;

  const char *remark;

  // Determine pass/fail here

  int passed = marks1 >= 40 && marks2 >= 40 && marks3 >= 40;

  // Determine grade here
  if (percentage >= 80) {
    grade = 'A';
    remark = "Excellent";
  } else if (percentage >= 60) {
    grade = 'B';
    remark = "Good";
  } else if (percentage >= 40) {
    grade = 'C';
    remark = "Average";
  } else {
    grade = 'F';
    remark = "Needs Improvement";
  }

  return (StudentResult){.total_marks = total,
                         .percentage = percentage,
                         .grade = grade,
                         .passed = passed,
                         .remark = remark};
}

int main(void) {
  StudentResult sr = calculate_result(89, 45, 30);

  printf("Student Result : \n");
  printf("Total Marks: %d\n", sr.total_marks);
  printf("Percentage: %.2f\n", sr.percentage);
  printf("Grade : %c\n", sr.grade);

  if (sr.passed == 1) {
    printf("You passed: \n");
  } else {
    printf("You failed.\n");
  }
  printf("Remark : %s\n", sr.remark);

  return 0;
}
