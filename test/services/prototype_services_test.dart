import 'dart:convert';

import 'package:cuco_mobile/core/network/api_client.dart';
import 'package:cuco_mobile/data/services/attendance_service.dart';
import 'package:cuco_mobile/data/services/notification_service.dart';
import 'package:cuco_mobile/data/services/password_recovery_service.dart';
import 'package:cuco_mobile/data/services/preference_service.dart';
import 'package:cuco_mobile/data/services/swap_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

ApiClient _client(http.Client mock) => ApiClient(
  baseUrl: 'http://localhost:3000/api/v1',
  token: 'mock-jwt-user-1',
  httpClient: mock,
);

void main() {
  group('Serviços do protótipo funcional', () {
    test('NotificationService lê a lista e marca como lidas', () async {
      final methods = <String>[];
      final client = MockClient((request) async {
        methods.add(request.method);
        if (request.method == 'GET') {
          return http.Response(
            jsonEncode({
              'items': [
                {
                  'id': 'n1',
                  'title': 'Escala publicada',
                  'body': 'Sábado publicado.',
                  'type': 'shift',
                  'read': false,
                },
              ],
              'unreadCount': 1,
            }),
            200,
          );
        }
        return http.Response(jsonEncode({'unreadCount': 0}), 200);
      });

      final service = NotificationService(_client(client));
      final snapshot = await service.list();
      expect(snapshot.unreadCount, 1);
      expect(snapshot.items.single.title, 'Escala publicada');
      expect(snapshot.items.single.unread, isTrue);
      expect(await service.markAllRead(), 0);
      expect(methods, <String>['GET', 'PATCH']);
    });

    test('SwapService cria e cancela com os verbos corretos', () async {
      final calls = <String>[];
      final client = MockClient((request) async {
        calls.add('${request.method} ${request.url.path}');
        if (request.method == 'POST') {
          expect(jsonDecode(request.body)['title'], 'Próximo turno');
          return http.Response(
            jsonEncode({
              'id': 'swap-new',
              'title': 'Próximo turno',
              'subtitle': 'Para Carlos',
              'status': 'awaiting',
            }),
            201,
          );
        }
        return http.Response('', 204);
      });

      final service = SwapService(_client(client));
      final created = await service.create(
        title: 'Próximo turno',
        subtitle: 'Para Carlos',
      );
      expect(created.id, 'swap-new');
      expect(created.status, 'awaiting');
      await service.cancel(created.id);
      expect(calls, ['POST /api/v1/swaps', 'DELETE /api/v1/swaps/swap-new']);
    });

    test(
      'AttendanceService usa a ação enviada e lê o relógio do servidor',
      () async {
        final client = MockClient((request) async {
          expect(jsonDecode(request.body)['action'], 'exit');
          return http.Response(
            jsonEncode({
              'date': '2026-11-28',
              'entry': '08:00',
              'break': '12:00',
              'exit': '16:00',
              'worked': '8h00',
              'location': 'Recepção',
            }),
            200,
          );
        });

        final data = await AttendanceService(_client(client)).clock('exit');
        expect(data.exit, '16:00');
        expect(data.worked, '8h00');
        expect(data.location, 'Recepção');
      },
    );

    test('PreferenceService persiste os dois switches', () async {
      final client = MockClient((request) async {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['reminder'], isFalse);
        expect(body['swapAlert'], isTrue);
        return http.Response(jsonEncode(body), 200);
      });

      final saved = await PreferenceService(_client(client))
          .update(const PreferencesData(reminder: false, swapAlert: true));
      expect(saved.reminder, isFalse);
      expect(saved.swapAlert, isTrue);
    });

    test('PasswordRecoveryService devolve a mensagem neutra', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/api/v1/auth/forgot-password');
        return http.Response(
          jsonEncode({'message': 'Se houver uma conta, enviamos um link.'}),
          202,
        );
      });

      final message = await PasswordRecoveryService(_client(client))
          .request('a@b.com');
      expect(message, contains('Se houver uma conta'));
    });
  });
}
