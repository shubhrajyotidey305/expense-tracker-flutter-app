import 'package:expense_tracker_flutter_app/main.dart';
import 'package:expense_tracker_flutter_app/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAuthService extends AuthService {
  FakeAuthService() : super();

  @override
  Future<bool> isLoggedIn() async => false;

  @override
  Future<bool> refreshToken() async => false;
}

void main() {
  testWidgets('shows login screen when user is not authenticated',
      (WidgetTester tester) async {
    await tester.pumpWidget(ExpenseTrackerApp(authService: FakeAuthService()));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
  });
}
