import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomeNavigationNotifier extends Notifier<int> {
  @override
  int build() {
    return 0; // Default to Home
  }

  void setIndex(int index) {
    state = index;
  }
}

final homeNavigationProvider = NotifierProvider<HomeNavigationNotifier, int>(() {
  return HomeNavigationNotifier();
});
