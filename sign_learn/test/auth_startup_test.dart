// The start screen must never wait forever: whatever the server answers
// (an HTML page while a cloud host wakes up, a rejected old sign-in, nothing
// at all), AuthService.init() has to finish so the login screen can appear.
//
// Run with the test server address the test starts:
//   flutter test test/auth_startup_test.dart --dart-define=API_URL=http://127.0.0.1:8765

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sign_learn/services/auth_service.dart';

const _testServer = 'http://127.0.0.1:8765';

void main() {
  if (const String.fromEnvironment('API_URL') != _testServer) {
    test(
      'auth startup (needs --dart-define=API_URL=$_testServer)',
      () {},
      skip: 'run with --dart-define=API_URL=$_testServer',
    );
    return;
  }
  TestWidgetsFlutterBinding.ensureInitialized();
  // flutter_test answers every HTTP request with an empty 400; use the real
  // network so the requests reach the little server below.
  HttpOverrides.global = null;

  Future<void> startWith(int status, String contentType, String body) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 8765);
    server.listen((req) {
      req.response
        ..statusCode = status
        ..headers.set('content-type', contentType)
        ..write(body)
        ..close();
    });
    addTearDown(() => server.close(force: true));
    SharedPreferences.setMockInitialValues({'auth_token': 'old-laptop-token'});
    await AuthService.instance.init().timeout(const Duration(seconds: 10));
  }

  test('an HTML page instead of JSON still ends on the login screen', () async {
    await startWith(503, 'text/html', '<html>Service waking up</html>');
    expect(AuthService.instance.ready, isTrue);
    expect(AuthService.instance.currentUser, isNull);
  });

  test('an old token rejected by the new server is forgotten', () async {
    await startWith(401, 'application/json', '{"detail": "invalid-token"}');
    expect(AuthService.instance.ready, isTrue);
    expect(AuthService.instance.currentUser, isNull);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('auth_token'), isNull);
  });
}
