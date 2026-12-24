// Runs the real app on a device. Only the HTTP layer is faked, so no backend
// server is needed.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:integration_test/integration_test.dart';
import 'package:vehicle_rental_app/core/dio_client.dart';
import 'package:vehicle_rental_app/main.dart' as app;
import 'package:vehicle_rental_app/utils/constants/text_strings.dart';
import 'package:vehicle_rental_app/widgets/login_sign_button.dart';
import 'package:vehicle_rental_app/widgets/navigation_menu.dart';

const email = 'sara@example.com';
const password = 'Secret123';
const token = 'tok-9f8e7d6c5b4a3f2e1d0c9b8a';

const user = {
  'id': 7,
  'name': 'Sara',
  'email': email,
  'phone': '0599123456',
  'role': 'customer',
  'is_active': 1,
  'is_approved': 1,
};

class FakeServer implements HttpClientAdapter {
  final requests = <String>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    await requestStream?.drain<void>();
    requests.add('${options.method} ${options.uri.path}');
    final path = options.uri.path;
    final Object body = path.endsWith('/login') ||
            path.endsWith('/register/customer')
        ? {'token': token, 'data': user}
        : {'data': <Object>[]};
    return ResponseBody.fromString(jsonEncode(body), 200, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });
  }

  @override
  void close({bool force = false}) {}
}

/// The app shows endless spinners, so `pumpAndSettle` cannot be used.
Future<void> waitFor(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 300; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) {
      // Let the page transition finish.
      for (var j = 0; j < 10; j++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      return;
    }
  }
  fail('Timed out waiting for $finder');
}

Future<void> press(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(finder);
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('login, logout and registration', (tester) async {
    final logs = <String>[];
    final layoutProblems = <String>[];
    final originalOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      // Report screen overflows without failing the login flow on them.
      if (details.exceptionAsString().contains('overflowed')) {
        layoutProblems.add(details.exceptionAsString());
      } else {
        originalOnError?.call(details);
      }
    };

    final server = FakeServer();
    DioClient.dio.httpClientAdapter = server;

    const secure = FlutterSecureStorage();
    await secure.deleteAll();
    // What an older version of the app left behind.
    await secure.write(key: 'remember_password', value: 'OldSecret1');
    await GetStorage.init();
    await GetStorage().write('isFirstTime', false);

    final loginButton =
        find.widgetWithText(LoginSignButton, RTexts.loginBtn);
    final fields = find.byType(TextFormField);

    await runZoned(() async {
      app.main();
      await waitFor(tester, loginButton);

      // The saved password is gone and the field starts empty.
      expect(await secure.read(key: 'remember_password'), isNull);
      expect(tester.widget<TextFormField>(fields.at(1)).controller!.text, '');

      // Log in with "remember me".
      await tester.enterText(fields.at(0), email);
      await tester.enterText(fields.at(1), password);
      await press(tester, find.byType(Checkbox));
      await press(tester, loginButton);
      await waitFor(tester, find.byType(NavigationMenu));

      expect(await secure.read(key: 'token'), token);
      expect(await secure.read(key: 'role'), 'customer');
      expect(await secure.read(key: 'remember_email'), email);
      expect(await secure.read(key: 'remember_password'), isNull);

      // Log out from the profile tab.
      await press(tester, find.byIcon(Iconsax.user_copy).last);
      await waitFor(tester, find.text('تسجيل خروج'));
      await press(tester, find.text('تسجيل خروج'));
      await waitFor(tester, find.text('نعم'));
      await press(tester, find.text('نعم'));
      await waitFor(tester, loginButton);

      expect(await secure.read(key: 'token'), isNull);
      expect(await secure.read(key: 'role'), isNull);

      // Register a new customer.
      await press(tester, find.text(RTexts.signupBtn));
      final signupButton =
          find.widgetWithText(LoginSignButton, RTexts.signupBtn);
      await waitFor(tester, signupButton);
      final values = [
        'Sara Ali',
        email,
        '0599123456',
        password,
        password,
      ];
      for (var i = 0; i < values.length; i++) {
        await tester.enterText(fields.at(i), values[i]);
      }
      await press(tester, signupButton);
      await waitFor(tester, find.byType(NavigationMenu));

      expect(await secure.read(key: 'token'), token);
      expect(server.requests, contains('POST /api/register/customer'));
    }, zoneSpecification: ZoneSpecification(
      print: (self, parent, zone, line) {
        logs.add(line);
        parent.print(zone, line);
      },
    ));

    FlutterError.onError = originalOnError;
    for (final problem in layoutProblems) {
      debugPrint('LAYOUT: $problem');
    }

    // Neither the token nor the password may reach the logs.
    final output = logs.join('\n');
    expect(output, isNot(contains(token.substring(0, 12))));
    expect(output, isNot(contains(password)));
  });
}
