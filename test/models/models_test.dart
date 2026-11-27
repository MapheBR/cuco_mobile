import 'package:cuco_mobile/core/network/api_exception.dart';
import 'package:cuco_mobile/data/models/auth_response.dart';
import 'package:cuco_mobile/data/models/shift.dart';
import 'package:cuco_mobile/data/models/shift_page.dart';
import 'package:cuco_mobile/data/models/shift_summary.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Models', () {
    test('Shift.fromJson/toJson round-trips all contract fields', () {
      final json = <String, dynamic>{
        'id': 'shift-001',
        'title': 'Recepção',
        'sector': 'Recepção',
        'date': '2026-11-28',
        'startTime': '08:00',
        'endTime': '16:00',
        'status': 'pending',
        'collaboratorId': 'user-1',
        'collaboratorName': 'Ana',
        'notes': 'Levar crachá.',
        'createdAt': '2026-11-20T10:00:00Z',
      };

      final shift = Shift.fromJson(json);

      expect(shift.status, ShiftStatus.pending);
      expect(shift.toJson(), json);
    });

    test('ShiftStatus.fromJson falls back to cancelled for unknown values', () {
      expect(ShiftStatus.fromJson('confirmed'), ShiftStatus.confirmed);
      expect(ShiftStatus.fromJson('PENDING'), ShiftStatus.pending);
      expect(ShiftStatus.fromJson('other'), ShiftStatus.cancelled);
      expect(ShiftStatus.confirmed.label, 'Confirmada');
    });

    test('copyWith returns a new immutable instance', () {
      final original = Shift.fromJson(<String, dynamic>{
        'id': 'shift-001',
        'title': 'Original',
        'sector': 'Recepção',
        'date': '2026-11-28',
        'startTime': '08:00',
        'endTime': '16:00',
        'status': 'pending',
        'collaboratorId': 'user-1',
        'collaboratorName': 'Ana',
        'notes': null,
        'createdAt': '2026-11-20T10:00:00Z',
      });

      final updated = original.copyWith(title: 'Novo título');

      expect(identical(original, updated), isFalse);
      expect(original.title, 'Original');
      expect(updated.title, 'Novo título');
    });

    test('ShiftPage.fromJson handles empty items', () {
      final page = ShiftPage.fromJson(<String, dynamic>{
        'items': <dynamic>[],
        'page': 2,
        'perPage': 10,
        'total': 0,
        'totalPages': 0,
      });

      expect(page.isEmpty, isTrue);
      expect(page.page, 2);
    });

    test('ShiftSummary.fromJson converts num to double', () {
      final summary = ShiftSummary.fromJson(<String, dynamic>{
        'total': 6,
        'confirmed': 3,
        'pending': 2,
        'cancelled': 1,
        'totalHours': 48,
        'weekHours': 24.5,
      });

      expect(summary.totalHours, 48.0);
      expect(summary.weekHours, 24.5);
    });

    test('AuthResponse.fromJson builds the nested user', () {
      final response = AuthResponse.fromJson(<String, dynamic>{
        'token': 'mock-jwt-user-1',
        'tokenType': 'Bearer',
        'expiresIn': 3600,
        'user': <String, dynamic>{
          'id': 'user-1',
          'name': 'Ana Ribeiro',
          'email': 'ana@cuco.com.br',
          'role': 'collaborator',
        },
      });

      expect(response.isBearer, isTrue);
      expect(response.user.name, 'Ana Ribeiro');
      expect(response.toJson()['user'], isA<Map<String, dynamic>>());
    });

    test('ApiException.fromResponse reads the standard error envelope', () {
      final exception = ApiException.fromResponse(
        statusCode: 401,
        decodedBody: <dynamic, dynamic>{
          'error': <dynamic, dynamic>{
            'code': 'invalid_credentials',
            'message': 'E-mail ou senha incorretos.',
          },
        },
      );

      expect(exception.code, 'invalid_credentials');
      expect(exception.message, 'E-mail ou senha incorretos.');
      expect(exception.isUnauthorized, isTrue);
    });

    test('ApiException.fromResponse has a generic fallback', () {
      final exception = ApiException.fromResponse(
        statusCode: 500,
        decodedBody: null,
      );

      expect(exception.code, 'http_error');
      expect(exception.message, contains('Servidor indisponível'));
    });
  });
}
