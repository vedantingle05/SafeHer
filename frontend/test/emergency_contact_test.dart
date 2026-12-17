import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:safeher/models/data_models.dart';
import 'package:safeher/screens/profile_screen.dart';
import 'package:safeher/services/auth_service.dart';

void main() {
  testWidgets('Contact form retains details after failure and shows saved contact',
      (tester) async {
    final auth = _ContactAuth();
    await tester.pumpWidget(
      ChangeNotifierProvider<AuthService>.value(
        value: auth,
        child: const MaterialApp(home: ProfileScreen()),
      ),
    );
    await tester.tap(find.text('Add Contact'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), '  Sam  ');
    await tester.enterText(find.byType(TextField).at(1), '+919876543210');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('Saving…'), findsOneWidget);
    expect(tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
        isNull);
    auth.pending.complete(false);
    await tester.pumpAndSettle();

    expect(find.text('Could not reach the server.'), findsOneWidget);
    expect(find.text('+919876543210'), findsOneWidget);
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    auth.pending.complete(true);
    await tester.pumpAndSettle();

    expect(find.text('Add Emergency Contact'), findsNothing);
    expect(find.text('Sam'), findsOneWidget);
    expect(find.text('+919876543210'), findsOneWidget);
  });
}

class _ContactAuth extends ChangeNotifier implements AuthService {
  List<EmergencyContact> _contacts = [];
  late Completer<bool> pending;

  @override
  UserModel get currentUser => UserModel(
        id: 'user',
        name: 'Jane',
        email: 'jane@example.com',
        emergencyContacts: _contacts,
      );

  @override
  bool get isProfileLoading => false;

  @override
  String get error => 'Could not reach the server.';

  @override
  Future<bool> addEmergencyContact(EmergencyContact contact) async {
    pending = Completer<bool>();
    final saved = await pending.future;
    if (saved) {
      _contacts = [contact];
      notifyListeners();
    }
    return saved;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
