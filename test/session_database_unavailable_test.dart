import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:http/http.dart' as http;

class TestApi extends ApiService {
  TestApi(this.meStatus, this.refreshStatus, {this.refreshBody = '{}'});

  final int meStatus;
  final int refreshStatus;
  final String refreshBody;

  @override
  Future<http.Response> get(
    String path, {
    String? token,
    Duration? timeout,
  }) async => http.Response('{}', meStatus);

  @override
  Future<http.Response> post(
    String path,
    Map<String, dynamic> data, {
    String? token,
    Duration? timeout,
  }) async => refreshStatus == -1
      ? throw http.ClientException('Fixture disconnect')
      : http.Response(refreshBody, refreshStatus);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  Future<SessionService> savedSession() async {
    final session = SessionService();
    await session.saveSession({
      'accessToken': 'fixture-access',
      'refreshToken': 'fixture-refresh',
      'sessionId': 'fixture-session',
      'sessionExpiresAt': '2030-01-01T00:00:00Z',
    });
    return session;
  }

  test(
    'read-only 503 and confirmed pre-rotation rejection preserve both tokens',
    () async {
      for (final api in [
        TestApi(503, 503),
        TestApi(
          401,
          409,
          refreshBody: '{"message":"Another operation is in progress. Refresh and retry."}',
        ),
        TestApi(
          401,
          503,
          refreshBody: '{"message":"Authentication completion awaits approved schema activation."}',
        ),
      ]) {
        final session = await savedSession();
        expect(await session.checkSession(api), SessionStatus.unavailable);
        expect(await session.getToken(), 'fixture-access');
        expect(await session.getRefreshToken(), 'fixture-refresh');
      }
    },
  );

  test(
    'an ambiguous database refresh failure cannot reuse the old token',
    () async {
      final session = await savedSession();
      expect(
        await session.checkSession(
          TestApi(401, 503, refreshBody: '{"code":"DATABASE_UNAVAILABLE"}'),
        ),
        SessionStatus.signedOut,
      );
      expect(await session.getRefreshToken(), isNull);
    },
  );

  test(
    'a refresh connection failure discards a potentially used token',
    () async {
      final session = await savedSession();
      expect(
        await session.checkSession(TestApi(401, -1)),
        SessionStatus.signedOut,
      );
      expect(await session.getRefreshToken(), isNull);
    },
  );

  test('a rejected refresh still clears invalid credentials', () async {
    final session = await savedSession();
    expect(
      await session.checkSession(TestApi(401, 401)),
      SessionStatus.signedOut,
    );
    expect(await session.getToken(), isNull);
    expect(await session.getRefreshToken(), isNull);
  });
}
