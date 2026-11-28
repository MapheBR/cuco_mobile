import 'package:cuco_mobile/data/services/preferences_storage.dart';
import 'package:cuco_mobile/data/services/session_storage.dart';
import 'package:cuco_mobile/data/models/user.dart';
import 'package:cuco_mobile/shared/app_session.dart';
import 'package:cuco_mobile/shared/session_manager.dart';
import 'package:flutter_test/flutter_test.dart';

class _SecureFake implements SessionStorage {
  String? token;
  int clears = 0;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String value) async => token = value;

  @override
  Future<void> clear() async {
    token = null;
    clears++;
  }
}

class _PrefsFake implements PreferencesStorage {
  final Map<String, String> values = <String, String>{};

  @override
  Future<String?> readLastEmail() async => values['last_email'];

  @override
  Future<void> saveLastEmail(String email) async =>
      values['last_email'] = email;

  @override
  Future<void> clearSession() async => values.clear();
}

void main() {
  late _SecureFake secure;
  late _PrefsFake prefs;

  setUp(() {
    secure = _SecureFake();
    prefs = _PrefsFake();
    SessionManager.storage = secure;
    SessionManager.preferences = prefs;
    appSession.value = null;
  });

  tearDown(() {
    appSession.value = null;
  });

  test('save guarda o token somente no storage seguro', () async {
    const session = AppSession(user: fakeUser, token: 'jwt-super-secreto');

    await SessionManager.save(session);

    expect(secure.token, 'jwt-super-secreto');
    expect(appSession.value, same(session));
    expect(prefs.values.containsKey('token'), isFalse);
    expect(prefs.values.values, isNot(contains('jwt-super-secreto')));
  });

  test('saveLastEmail guarda apenas o e-mail nas preferencias', () async {
    await SessionManager.preferences.saveLastEmail('ana@cuco.com.br');

    expect(prefs.values, <String, String>{'last_email': 'ana@cuco.com.br'});
  });

  test('clear apaga token, preferencias e a sessao em memoria', () async {
    await SessionManager.save(const AppSession(user: fakeUser, token: 'jwt'));
    await SessionManager.preferences.saveLastEmail('ana@cuco.com.br');

    await SessionManager.clear();

    expect(secure.token, isNull);
    expect(secure.clears, 1);
    expect(prefs.values, isEmpty);
    expect(appSession.value, isNull);
  });
}

const fakeUser = User(
  id: 'user-1',
  name: 'Ana Ribeiro',
  email: 'ana@cuco.com.br',
  role: 'collaborator',
);
