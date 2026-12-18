import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:dwi_aulia_net/providers/admin_provider.dart';
import 'package:dwi_aulia_net/providers/auth_provider.dart';
import 'package:dwi_aulia_net/providers/customer_provider.dart';
import 'package:dwi_aulia_net/providers/notification_provider.dart';
import 'package:dwi_aulia_net/ui/auth/login_screen.dart';

void main() {
  testWidgets('Login screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => AdminProvider()),
          ChangeNotifierProvider(create: (_) => CustomerProvider()),
          ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ],
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    expect(find.text('WIFA DWIAULIA'), findsOneWidget);
    expect(find.text('Masuk Ke Akun'), findsOneWidget);
    expect(find.text('Username'), findsOneWidget);
  });
}
