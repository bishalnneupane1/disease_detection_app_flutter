import 'package:crop_disease_detector/widgets/developer_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('names the developer and opens their website', (tester) async {
    final opened = <Uri>[];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: DeveloperCard(openLink: (link) async {
          opened.add(link);
          return true;
        }),
      ),
    ));

    expect(find.text('Developed by'), findsOneWidget);
    expect(find.text('Bishal Nneupane'), findsOneWidget);
    await tester.tap(find.text('Website'));
    expect(opened, [Uri.parse('https://www.bishalnneupane.com.np/')]);
  });

  testWidgets('says so when a link cannot be opened', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: DeveloperCard(openLink: (_) async => false)),
    ));
    await tester.tap(find.text('GitHub'));
    await tester.pump();
    expect(find.textContaining('Could not open'), findsOneWidget);
  });
}
