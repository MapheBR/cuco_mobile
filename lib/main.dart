import 'dart:async';

import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/bootstrap/session_bootstrap.dart';
import 'core/config/app_config.dart';
import 'core/network/api_client.dart';
import 'data/models/shift.dart';
import 'data/services/auth_service.dart';
import 'data/services/preferences_storage.dart';
import 'data/services/session_storage.dart';
import 'scenes/admin/admin_area.dart';
import 'scenes/attendance/attendance_factory.dart';
import 'scenes/calendar/calendar_factory.dart';
import 'scenes/forgot_password/forgot_password_factory.dart';
import 'scenes/login/login_factory.dart';
import 'scenes/notifications/notifications_factory.dart';
import 'scenes/shift_detail/shift_detail_factory.dart';
import 'scenes/splash/splash_factory.dart';
import 'shared/app_navigator.dart';
import 'shared/app_session.dart';
import 'shared/main_shell.dart';
import 'shared/main_tab_coordinator.dart';
import 'shared/session_manager.dart';

/// Inicializa o storage real e restaura a sessão antes de renderizar.
/// Com token válido o app abre direto na Home; sem token, na splash.
Future<void> main({
  SessionStorage? sessionStorage,
  PreferencesStorage? preferencesStorage,
}) async {
  WidgetsFlutterBinding.ensureInitialized();

  SessionManager.storage =
      sessionStorage ?? SecureSessionStorage(const FlutterSecureStorage());
  SessionManager.preferences =
      preferencesStorage ??
      SharedPreferencesStorage(await SharedPreferences.getInstance());

  final restored = await SessionBootstrap(
    storage: SessionManager.storage,
    auth: HttpAuthService(ApiClient(baseUrl: AppConfig.baseUrl)),
  ).restore();
  if (restored != null) appSession.value = restored;

  // Qualquer 401 em rota autenticada encerra a sessão e volta ao login.
  ApiClient.onUnauthorized = () {
    if (appSession.value == null) return;
    unawaited(SessionManager.clear());
    sessionNotice.value = kSessionExpiredMessage;
    final navigator = AppNavigator.key.currentState;
    if (navigator != null) {
      navigator.pushNamedAndRemoveUntil('/login', (_) => false);
    }
  };

  runApp(CucoApp(initialRoute: restored != null ? '/main' : '/splash'));
}

/// Root widget: identidade v4, splash-first flow and named routes used by
/// every scene coordinator.
class CucoApp extends StatelessWidget {
  const CucoApp({super.key, this.initialRoute = '/splash'});

  /// Rota inicial decidida pelo bootstrap: `/main` com sessão, `/splash` sem.
  final String initialRoute;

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
      initialRoute: initialRoute,
      routes: <String, WidgetBuilder>{
        '/splash': (_) => SplashFactory.make(),
        '/login': (_) => LoginFactory.make(),
        '/forgot-password': (_) => ForgotPasswordFactory.make(),
        '/main': (context) => _protected(
              () => MainShell(
                session: appSession.value!,
                initialTab:
                    (ModalRoute.of(context)?.settings.arguments as int?) ??
                    MainTabs.home,
              ),
            ),
        '/home': (_) => _protected(
              () => MainShell(
                session: appSession.value!,
                initialTab: MainTabs.home,
              ),
            ),
        '/shifts': (_) => _protected(
              () => MainShell(
                session: appSession.value!,
                initialTab: MainTabs.shifts,
              ),
            ),
        '/swaps': (_) => _protected(
              () => MainShell(
                session: appSession.value!,
                initialTab: MainTabs.swaps,
              ),
            ),
        '/profile': (_) => _protected(
              () => MainShell(
                session: appSession.value!,
                initialTab: MainTabs.profile,
              ),
            ),
        '/admin': (_) => _protectedAdmin(
              () => AdminArea(session: appSession.value!),
            ),
        '/calendar': (_) => _protected(CalendarFactory.make),
        '/notifications': (_) => _protected(NotificationsFactory.make),
        '/attendance': (_) => _protected(AttendanceFactory.make),
        '/shift-detail': (context) => _protected(
              () => ShiftDetailFactory.make(
                shift:
                    (ModalRoute.of(context)?.settings.arguments as Shift?) ??
                    ShiftDetailFactory.previewShift,
              ),
            ),
      },
    );
  }
}

/// Rotas autenticadas nunca mostram dados de preview: sem sessão, vão ao login.
Widget _protected(Widget Function() builder) {
  if (appSession.value == null) return LoginFactory.make();
  return builder();
}

/// Admin exige role servidor; nome/e-mail/cliente nao promovem.
Widget _protectedAdmin(Widget Function() builder) {
  final session = appSession.value;
  if (session == null || session.user.role != 'admin') return LoginFactory.make();
  return builder();
}

