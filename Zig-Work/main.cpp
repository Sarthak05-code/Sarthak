#include <iostream>
#include <utility>
#include <vector>


class EfficientItem {
public:
  int *data;

  // Constructor
  EfficientItem() : data(new int(42)) {}

  // Destructor
  ~EfficientItem() { delete data; }

  // Copy Constructor (Expensive)
  EfficientItem(const EfficientItem &other) {
    std::cout << "[Copying Item]\n";
    data = new int(*other.data);
  }

  // Move Constructor (Marked noexcept - Fast)
  // Try removing 'noexcept' here to see std::vector fall back to Copying!
  EfficientItem(EfficientItem &&other) noexcept {
    std::cout << "[Moving Item]\n";
    data = other.data;
    other.data = nullptr; // Leave in a safe, empty state
  }
};

int main() {
  // 1. Using the noexcept OPERATOR to check compile-time behavior
  std::cout << std::boolalpha; // Print true/false instead of 1/0
  std::cout << "Is EfficientItem move noexcept? "
            << noexcept(EfficientItem(std::declval<EfficientItem &&>()))
            << "\n\n";

  // 2. Creating a vector and forcing a reallocation
  std::vector<EfficientItem> vec;

  std::cout << "--- Adding 1st element ---\n";
  vec.emplace_back();

  std::cout << "\n--- Adding 2nd element (Forces Vector to Resize & "
               "Reallocate) ---\n";
  // Because EfficientItem's move constructor is 'noexcept',
  // the vector will safely MOVE the 1st element to the new memory block.
  vec.emplace_back();

  return 0;
}
