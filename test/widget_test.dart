import 'package:eventhub_campus/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('EventHub app renders login shell', (tester) async {
    await tester.pumpWidget(const EventHubApp());

    expect(find.text('EventHub Campus'), findsWidgets);
    expect(find.text('Connexion'), findsOneWidget);
  });
}
