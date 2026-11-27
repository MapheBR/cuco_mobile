import 'package:flutter/widgets.dart';

/// Single navigator key shared by all scene coordinators.
abstract final class AppNavigator {
  static final GlobalKey<NavigatorState> key = GlobalKey<NavigatorState>();
}
