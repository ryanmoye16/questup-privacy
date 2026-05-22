import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:questup/providers/user_provider.dart';
import 'package:questup/screens/auth_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AuthScreen', () {
    late UserProvider userProvider;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      userProvider = UserProvider();
      await Future.delayed(Duration.zero);
    });

    Widget createWidgetUnderTest() {
      return MaterialApp(
        theme: ThemeData.light(),
        home: ChangeNotifierProvider<UserProvider>.value(
          value: userProvider,
          child: AuthScreen(
            getDisplayName: () => 'TestUser',
            onSkip: () {},
          ),
        ),
      );
    }

    testWidgets('renders sign in title by default', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      expect(find.text('Sign in to your account'), findsOneWidget);
    });

    testWidgets('renders email and password fields', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      expect(find.byType(TextField), findsWidgets);
    });

    testWidgets('renders submit button', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      expect(find.text('Sign In'), findsOneWidget);
    });

    testWidgets('renders toggle to sign up mode', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      expect(find.text("Don't have an account? Sign up"), findsOneWidget);
    });

    testWidgets('shows error for empty email on submit', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      // Enter password but leave email empty
      final textFields = find.byType(TextField);
      final passwordField = textFields.last;
      await tester.enterText(passwordField, 'password123');
      
      // Tap submit button
      await tester.tap(find.text('Sign In'));
      await tester.pump();
      
      expect(find.text('Please enter your email'), findsOneWidget);
    });

    testWidgets('shows error for empty password on submit', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      // Enter email but leave password empty
      final textFields = find.byType(TextField);
      final emailField = textFields.first;
      await tester.enterText(emailField, 'test@example.com');
      
      // Tap submit button
      await tester.tap(find.text('Sign In'));
      await tester.pump();
      
      expect(find.text('Please enter your password'), findsOneWidget);
    });

    testWidgets('shows error for empty email and password', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      // Tap submit with empty fields
      await tester.tap(find.text('Sign In'));
      await tester.pump();
      
      expect(find.text('Please enter your email'), findsOneWidget);
    });

    testWidgets('toggles to sign up mode', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      expect(find.text('Sign in to your account'), findsOneWidget);
      
      // Find and tap the toggle button
      final toggleButtons = find.byType(TextButton);
      await tester.tap(toggleButtons.first);
      await tester.pump();
      
      expect(find.text('Create your account'), findsOneWidget);
      expect(find.text('Already have an account? Sign in'), findsOneWidget);
    });

    testWidgets('shows name field in sign up mode', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      // Toggle to sign up
      final toggleButtons = find.byType(TextButton);
      await tester.tap(toggleButtons.first);
      await tester.pump();
      
      expect(find.text('Your Name'), findsOneWidget);
    });

    testWidgets('shows confirm password field in sign up mode', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      // Toggle to sign up
      final toggleButtons = find.byType(TextButton);
      await tester.tap(toggleButtons.first);
      await tester.pump();
      
      expect(find.text('Confirm Password'), findsOneWidget);
    });

    testWidgets('shows error for empty name in sign up mode', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      // Toggle to sign up
      final toggleButtons = find.byType(TextButton);
      await tester.tap(toggleButtons.first);
      await tester.pump();
      
      // Fill email and password but not name
      final textFields = find.byType(TextField);
      await tester.enterText(textFields.at(1), 'test@example.com');
      await tester.enterText(textFields.at(2), 'password123');
      
      // Tap submit button
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();
      
      expect(find.text('Please enter your name'), findsOneWidget);
    });

    testWidgets('renders Google sign in button', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      expect(find.text('Continue with Google'), findsOneWidget);
    });

    testWidgets('renders skip button', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      expect(find.text('Continue without account'), findsOneWidget);
    });

testWidgets('skip button is rendered', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      // Verify skip button exists and is rendered
      expect(find.text('Continue without account'), findsOneWidget);
    });

    testWidgets('renders header icon', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      expect(find.byIcon(Icons.account_circle), findsOneWidget);
    });

    testWidgets('renders divider with or text', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      expect(find.text('or'), findsOneWidget);
    });

    testWidgets('renders description text', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      expect(find.text('Welcome back! Your progress is waiting.'), findsOneWidget);
    });

    testWidgets('form validation triggers on empty submit', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      await tester.tap(find.text('Sign In'));
      await tester.pump();
      
      // Should show email error since it's first
      expect(find.text('Please enter your email'), findsOneWidget);
    });

    testWidgets('submit button exists', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      // Find the ElevatedButton
      final buttons = find.byType(ElevatedButton);
      expect(buttons, findsOneWidget);
    });

    testWidgets('text fields use correct keyboard types', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      final textFields = find.byType(TextField);
      expect(textFields, findsNWidgets(2)); // email and password
      
      // Email field should have email keyboard
      final emailField = tester.widget<TextField>(textFields.first);
      expect(emailField.keyboardType, TextInputType.emailAddress);
    });

    testWidgets('password fields are obscured', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      final textFields = find.byType(TextField);
      final passwordField = tester.widget<TextField>(textFields.last);
      expect(passwordField.obscureText, true);
    });

    testWidgets('has proper scroll view for small screens', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });

    testWidgets('renders in safe area', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      expect(find.byType(SafeArea), findsOneWidget);
    });
  });
}