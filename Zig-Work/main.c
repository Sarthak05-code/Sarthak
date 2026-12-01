
#include <stdio.h>
#include <time.h>

// C's struct tm uses 1900 as its reference year.
#define UNIX_YEAR 1900

// Converts the year stored in struct tm to a normal calendar year.
int get_year(const struct tm *date) { return UNIX_YEAR + date->tm_year; }

// Converts the zero-based month (0-11) to a normal month (1-12).
int get_month(const struct tm *date) { return 1 + date->tm_mon; }

// Returns the day of the month (1-31).
int get_day(const struct tm *date) { return date->tm_mday; }

// Converts a normal calendar year into struct tm's year format.
int get_year_tm(int year) { return year - UNIX_YEAR; }

// Converts a normal month (1-12) into struct tm's zero-based format.
int get_month_tm(int month) { return month - 1; }

// Returns the weekday of the first day of a given month.
// tm_wday uses: Sunday = 0, Monday = 1, ..., Saturday = 6.
int first_weekday(int year, int month) {
  struct tm date = {0};

  date.tm_year = get_year_tm(year);
  date.tm_mon = get_month_tm(month);
  date.tm_mday = 1;

  // mktime() normalizes the date and calculates its weekday.
  mktime(&date);

  return date.tm_wday;
}

// Returns the total number of days in a given month.
int days_in_month(int year, int month) {
  struct tm date = {0};

  // Move to the next month and set the day to 0.
  // mktime() normalizes this to the last day of the previous month.
  // For example: December 0 becomes November 30.
  date.tm_year = get_year_tm(year);
  date.tm_mon = get_month_tm(month) + 1;
  date.tm_mday = 0;

  mktime(&date);

  // The normalized day represents the last day of the requested month.
  return date.tm_mday;
}

// Converts a numeric month (1-12) into its corresponding month name.
// Example: 12 returns "December".
const char *get_month_name(int month_number) {

  int month = get_month_tm(month_number) + 1;

  switch (month) {
  case 1:
    return "January";
  case 2:
    return "February";
  case 3:
    return "March";
  case 4:
    return "April";
  case 5:
    return "May";
  case 6:
    return "June";
  case 7:
    return "July";
  case 8:
    return "August";
  case 9:
    return "September";
  case 10:
    return "October";
  case 11:
    return "November";
  case 12:
    return "December";

  default:
    return "Unknown";
  }
}

int main(void) {

  printf("First weekday: %d\n", first_weekday(2026, 11));

  printf("Days in December: %d\n", days_in_month(2026, 12));

  printf("Month: %s\n", get_month_name(12));

  return 0;
}
