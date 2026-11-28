import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

import 'data/models/shift.dart';
import 'data/models/user.dart';
import 'scenes/attendance/attendance_factory.dart';
import 'scenes/calendar/calendar_factory.dart';
import 'scenes/forgot_password/forgot_password_factory.dart';
import 'scenes/home/home_factory.dart';
import 'scenes/login/login_factory.dart';
import 'scenes/notifications/notifications_factory.dart';
import 'scenes/profile/profile_factory.dart';
import 'scenes/shifts/shifts_factory.dart';
import 'scenes/shift_detail/shift_detail_factory.dart';
import 'scenes/splash/splash_factory.dart';
import 'scenes/swaps/swaps_factory.dart';
import 'shared/app_navigator.dart';
import 'shared/app_session.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Flutter Web draws a yellow focus ring around the root view on load.
  // Touch mode keeps keyboard focus working without the visual artifact.
  FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTouch;
  runApp(const CucoApp());
}

/// Root widget: identidade v4, splash-first flow and named routes used by
/// every scene coordinator.
class CucoApp extends StatelessWidget {
  const CucoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CUCO — Gestão de Escalas',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),

      // As wireframes v4 são claras. Sem isto, o tema segue o sistema
      // operacional e o login/sheet abrem escuros (bug visualreportado).
      themeMode: ThemeMode.light,
      navigatorKey: AppNavigator.key,
      initialRoute: '/splash',
      onGenerateInitialRoutes: (initialRoute) => [
        MaterialPageRoute<void>(builder: (_) => SplashFactory.make()),
      ],
      routes: <String, WidgetBuilder>{
        '/splash': (_) => SplashFactory.make(),
        '/login': (_) => LoginFactory.make(),
        '/forgot-password': (_) => ForgotPasswordFactory.make(),
        '/home': (_) => HomeFactory.make(
              session: appSession.value ??
                  AppSession(
                    user: const UserPreviewUser(),
                    token: 'preview-token',
                  ),
            ),
        '/calendar': (_) => CalendarFactory.make(),
        '/shifts': (_) => ShiftsFactory.make(),
        '/notifications': (_) => NotificationsFactory.make(),
        '/swaps': (_) => SwapsFactory.make(),
        '/attendance': (_) => AttendanceFactory.make(),
        '/shift-detail': (context) => ShiftDetailFactory.make(
              shift: (ModalRoute.of(context)?.settings.arguments as Shift?) ??
                  ShiftDetailFactory.previewShift,
            ),
        '/profile': (_) => ProfileFactory.make(user: ProfileFactory.currentUser),
      },
    );
  }
}

/// Preview user used when the app is opened directly on a deep link.
class UserPreviewUser extends User {
  const UserPreviewUser()
    : super(
        id: 'user-preview',
        name: 'Ana Ribeiro',
        email: 'ana@cuco.com.br',
        role: 'collaborator',
      );
}
