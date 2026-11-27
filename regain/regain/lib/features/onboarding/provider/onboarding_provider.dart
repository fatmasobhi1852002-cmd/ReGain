import 'package:flutter/foundation.dart';

class OnboardingProvider extends ChangeNotifier {
  int _currentPage = 0;
  int get currentPage => _currentPage;

  void setPage(int page) {
    if (page == _currentPage) return;
    _currentPage = page;
    notifyListeners();
  }
}
