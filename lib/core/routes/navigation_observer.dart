// ignore_for_file: avoid_print

import 'package:flutter/material.dart';

class GoNavigationObserver extends NavigatorObserver {
  static List<String> backStack = [];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    print('🔍 NavigationObserver - didPush: ${route.settings.name}');
    backStack.add(route.settings.name ?? '');
    print(backStack.toString());
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    print('🔍 NavigationObserver - didPop: ${route.settings.name}');
    backStack.removeLast();
    print(backStack.toString());
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    print(
        '🔍 NavigationObserver - didReplace: ${newRoute?.settings.name} -> ${oldRoute?.settings.name}');
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    print('🔍 NavigationObserver - didRemove: ${route.settings.name}');
  }

  @override
  String toString() {
    return backStack.toString();
  }
}
