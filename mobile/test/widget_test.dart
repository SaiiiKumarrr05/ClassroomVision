
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/main.dart';

void main() {
  testWidgets('Classroom Vision dashboard loads', (tester) async {
    await tester.pumpWidget(const ClassroomVisionApp());

    expect(find.text('CLASSROOM VISION'), findsOneWidget);
    expect(find.text('Good morning, Teacher 👋'), findsOneWidget);
    expect(find.text('Your teaching space'), findsOneWidget);
  });

  testWidgets('Teacher can open class details', (tester) async {
    await tester.pumpWidget(const ClassroomVisionApp());

    await tester.tap(find.text('Classes').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Computer Science 101').last);
    await tester.pumpAndSettle();

    expect(find.text('Class details'), findsOneWidget);
    expect(find.text('STUDENT ROSTER'), findsOneWidget);
    expect(find.text('Aarav Sharma'), findsOneWidget);
  });

  testWidgets('Teacher can add a student', (tester) async {
    await tester.pumpWidget(const ClassroomVisionApp());

    await tester.tap(find.text('Classes').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Computer Science 101').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add student'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Full name'),
      'Test Student',
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'Roll number'),
      'CS099',
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'Unique student ID'),
      'CV-CS-099',
    );

    await tester.tap(find.text('Save student'));
    await tester.pumpAndSettle();

    expect(find.text('6 shown'), findsOneWidget);
  });
}
