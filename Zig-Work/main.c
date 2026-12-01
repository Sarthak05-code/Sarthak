#include <stdio.h>
#include <time.h>
#include <unistd.h>


#define NUKE_CODE 700019

#define UNIX_YEAR 1900

int get_year(const struct tm *date) { return UNIX_YEAR + date->tm_year; }

int get_month(const struct tm *date) { return 1 + date->tm_mon; }

int get_day(const struct tm *date) { return date->tm_mday; }

int get_year_tm(int year) { return year - UNIX_YEAR; }

int get_month_tm(int month) { return month - 1; }

int main(void) {
  struct tm date = {0};

  date.tm_year = get_year_tm(2026); // 2026
  date.tm_mon = get_month_tm(12);   // december
  date.tm_mday = 1;                 // first december for now.

  mktime(&date);

  printf("First week day: %d\n", date.tm_wday);

  return 0;
}
