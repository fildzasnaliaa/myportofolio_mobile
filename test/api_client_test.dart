import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

const _baseUrl = 'http://test.local';

Map<String, dynamic> _experienceJson() => {
  'id': 'exp-1',
  'title': 'Coordinator of Event Division',
  'description': 'Ibnu Hajar Musabaqah Festival',
  'category': 'volunteer',
  'category_display': 'Volunteer',
  'thumbnail': null,
  'started_at': '2024-10-01T00:00:00Z',
  'ended_at': null,
  'is_ongoing': true,
  'star_count': 2,
  'is_starred': false,
};

void main() {
  group('ApiClient.getExperiences', () {
    test('sends a public GET and parses the list', () async {
      late http.Request captured;
      final client = MockClient((request) async {
        captured = request;
        return http.Response(jsonEncode([_experienceJson()]), 200);
      });
      final api = ApiClient(client: client, baseUrl: _baseUrl);

      final experiences = await api.getExperiences();

      expect(captured.method, 'GET');
      expect(captured.url.toString(), '$_baseUrl/api/v1/experience/');
      expect(captured.headers.containsKey('Authorization'), isFalse);
      expect(experiences, hasLength(1));
      expect(experiences.single.categoryDisplay, 'Volunteer');
      expect(experiences.single.thumbnail, '');
      expect(experiences.single.endedAt, isNull);
      expect(experiences.single.starCount, 2);
    });

    test('throws ApiException on server error', () async {
      final client = MockClient((request) async => http.Response('oops', 500));
      final api = ApiClient(client: client, baseUrl: _baseUrl);

      expect(
        api.getExperiences(),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 500),
        ),
      );
    });
  });

  group('ApiClient.createExperience', () {
    final experience = Experience(
      id: 'should-not-be-sent',
      title: 'Secretary',
      description: 'OSMIB SMA IHBS',
      category: 'volunteer',
      startedAt: DateTime.utc(2024, 2, 1),
    );

    test('sends token and snake_case body without read-only fields', () async {
      late http.Request captured;
      final client = MockClient((request) async {
        captured = request;
        return http.Response(jsonEncode(_experienceJson()), 201);
      });
      final api = ApiClient(client: client, baseUrl: _baseUrl);

      await api.createExperience(experience, token: 'abc123');

      final body = jsonDecode(captured.body) as Map<String, dynamic>;
      expect(captured.method, 'POST');
      expect(captured.headers['Authorization'], 'Token abc123');
      expect(body['started_at'], '2024-02-01T00:00:00.000Z');
      expect(body['ended_at'], isNull);
      expect(body.containsKey('id'), isFalse);
      expect(body.containsKey('is_ongoing'), isFalse);
      expect(body.containsKey('category_display'), isFalse);
      expect(body.containsKey('star_count'), isFalse);
    });

    test('throws ApiException with 401 when token is invalid', () async {
      final client = MockClient(
        (request) async => http.Response('{"detail": "Invalid token."}', 401),
      );
      final api = ApiClient(client: client, baseUrl: _baseUrl);

      expect(
        api.createExperience(experience, token: 'expired'),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401),
        ),
      );
    });
  });
}
