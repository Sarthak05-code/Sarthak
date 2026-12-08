#include <iostream>
#include <map>
#include <random>
#include <string>
#include <vector>

using namespace std;

int main() {
  auto LimitedBannerCharacter = "Mitya";
  string StandardBannerCharacter[] = {"Mizuki", "Diluc", "Jean", "Dehya"};

  bool fifty_fifty_loss_triggered = false;
  int chronicle_loss_triggered = 0;

  random_device rand;
  mt19937 gen(rand());

  uniform_int_distribution<int> standard_dist(0, 3);
  uniform_int_distribution<int> gacha_5050(1, 2);

  // pull history for at the end showcase
  vector<string> history;

  string input;

  while (true) {
    cout << "\nDo you wanna pull once? (yes/no): ";
    cin >> input;

    if (input != "yes") {
      cout << "Exiting gacha simulator." << endl;
      break;
    }

    // --- GACHA LOGIC START ---

    // Priority 1: Check the Special Failsafe (Lost 3 times previously)
    if (chronicle_loss_triggered == 3) {
      cout << " CHRONICLE GUARANTEE! You lost 3 times over time, so you get: "
           << LimitedBannerCharacter << endl;
      chronicle_loss_triggered = 0;       // Reset the special counter
      fifty_fifty_loss_triggered = false; // Reset standard guarantee since they
      // got the limited character
      history.push_back(LimitedBannerCharacter);
    }
    // Priority 2: Check standard 50/50 guarantee from the immediate previous
    // pull
    else if (fifty_fifty_loss_triggered) {
      cout << " GUARANTEED! You pulled: " << LimitedBannerCharacter << endl;
      fifty_fifty_loss_triggered = false; // Reset standard guarantee
      history.push_back(LimitedBannerCharacter);
    }
    // Priority 3: Flip the coin
    else {
      int roll = gacha_5050(gen);

      if (roll == 1) {
        cout << " WIN! You pulled: " << LimitedBannerCharacter << endl;
        history.push_back(LimitedBannerCharacter);
      } else {
        int random_index = standard_dist(gen);
        cout << "❌ LOST 50/50! You pulled: "
             << StandardBannerCharacter[random_index] << endl;

        fifty_fifty_loss_triggered = true; // Next pull uses standard guarantee
        chronicle_loss_triggered +=
            1; // Increment the overarching bad-luck counter
        cout << "   (Chronicle loss counter: " << chronicle_loss_triggered
             << "/3)" << endl;

        history.push_back(StandardBannerCharacter[random_index]);
      }
    }

    // --- GACHA LOGIC END ---
  }
  map<string, int> characterCount;

  for (const string &value : history) {
    characterCount[value]++;
  }

  for (const auto &character : characterCount) {
    cout << character.first << " x " << character.second << endl;
  }

  return 0;
}
