#include <iostream>
#include <memory>
using namespace std;

struct Widget {
  int id;
  Widget(int i) : id(i) { cout << "Widget: " << id << " created.\n" << endl; }
  ~Widget() { cout << "Widget" << id << " destroyed.\n" << endl; }
};

int main() {
  unique_ptr<Widget> ptr1 = make_unique<Widget>(42);

  ptr1->id = 100;

  unique_ptr<Widget> ptr2 = std::move(ptr1);

  if (!ptr1) {
    cout << "ptr1 is now null." << endl;
  }
  return 0;
}
