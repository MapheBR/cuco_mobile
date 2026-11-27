import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

import 'scenes/login/login_factory.dart';
import 'scenes/splash/splash_factory.dart';
import 'shared/app_navigator.dart';

void main() => runApp(const CucoApp());

/// Root widget: CUCO branding, splash-first flow and the shared navigator
/// used by every scene coordinator.
class CucoApp extends StatelessWidget {
  const CucoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CUCO — Gestão de Escalas',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      navigatorKey: AppNavigator.key,
      initialRoute: '/splash',
      routes: <String, WidgetBuilder>{
        '/splash': (_) => SplashFactory.make(),
        '/login': (_) => LoginFactory.make(),
      },
    );
  }
}
