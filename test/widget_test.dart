import 'package:flutter_test/flutter_test.dart';

import 'package:seat_map_viewer/main.dart';

void main() {
  testWidgets('Seat map viewer renders without error', (WidgetTester tester) async {
    await tester.pumpWidget(const SeatMapViewerApp());

    // The app should show the venue seat map title
    expect(find.text('Venue Seat Map'), findsOneWidget);

    // The stage label should be visible
    expect(find.text('STAGE'), findsOneWidget);

    // The property control panel should be present
    expect(find.text('Adjust InteractiveViewer Properties'), findsOneWidget);
  });
}
