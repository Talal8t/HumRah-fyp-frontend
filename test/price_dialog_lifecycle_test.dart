import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fyp/Screens/Driver/driver_ride_details.dart';
import 'package:fyp/models/ride_draft.dart';
import 'package:fyp/models/road_route.dart';
import 'package:latlong2/latlong.dart';

void main() {
  testWidgets('price dialog validates, closes, reopens and survives route removal', (tester) async {
    const from = LatLng(33.5, 73);
    const to = LatLng(33.7, 73);
    final draft = RideDraft(
      pickupText: 'Pickup', destinationText: 'Destination',
      pickupPoint: from, destinationPoint: to, stopovers: [],
      selectedRoute: RoadRoute(id: 'fixture', points: [from, to], distanceKm: 10, durationMinutes: 20),
    );
    await tester.pumpWidget(MaterialApp(home: DriverRideDetailsScreen(draft: draft)));
    final amount = find.text('PKR 550');
    await tester.ensureVisible(amount);
    await tester.tap(amount);
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, '550.00'), '0');
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Enter a valid positive amount'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).last, '725.50');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('PKR 726'));
    await tester.tap(find.text('PKR 726'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('PKR 726'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
