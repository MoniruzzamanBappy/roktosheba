import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('RoktoSheba app basic widget test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: Text('Rokto Sheba'))),
      ),
    );

    expect(find.text('RoktoSheba'), findsOneWidget);
  });
}
