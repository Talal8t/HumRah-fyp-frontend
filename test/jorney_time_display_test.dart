import 'package:flutter_test/flutter_test.dart';
import 'package:fyp/models/journey_state.dart';

void main() {
  test('Complete AM and PM including midnight and noon', () {
    expect(
      JourneyState.displayLocalDateTime(DateTime(2026, 12, 8, 0)),
      '8 Dec 2026, 12:00 AM',
    );
    expect(
      JourneyState.displayLocalDateTime(DateTime(2026, 12, 8, 8, 12)),
      '8 Dec 2026, 8:12 AM',
    );
    expect(
      JourneyState.displayLocalDateTime(DateTime(2026, 12, 8, 12)),
      '8 Dec 2026, 12:00 PM',
    );
    expect(
      JourneyState.displayLocalDateTime(DateTime(2026, 12, 8, 17, 3)),
      '8 Dec 2026, 5:03 PM',
    );
  });
  test('Missing values and UTC conversion', () {
    expect(JourneyState.displayBackendDateTime(null), 'Unavailable');
    expect(JourneyState.displayBackendDateTime('invalid'), 'Unavailable');
    expect(
      JourneyState.displayLocalDateTime(null, fallback: 'Select date and time'),
      'Select date and time',
    );
    expect(
      JourneyState.displayBackendDateTime('2026-12-08T03:12:00'),
      JourneyState.displayLocalDateTime(DateTime.utc(2026, 12, 8, 3, 12)),
    );
    expect(
      JourneyState.displayBackendDateTime('2026-12-08T08:12:00+05:00'),
      JourneyState.displayBackendDateTime('2026-12-08T03:12:00Z'),
    );
  });
  test('Search expiry still uses earlier timestamp', () {
    final plan = <String, dynamic>{
      'planStatus': 'Active',
      'createdAt': '2026-12-08T03:00:00Z',
      'expiresAt': '2026-12-08T03:30:00Z',
      'departureWindowEnd': '2026-12-08T04:00:00Z',
    };
    expect(JourneyState.searchEnd(plan), DateTime.utc(2026, 12, 8, 3, 30));
    expect(
      JourneyState.canSearch(plan, now: DateTime.utc(2026, 12, 8, 3, 30)),
      false,
    );
    expect(
      JourneyState.remainingProgress(
        plan,
        now: DateTime.utc(2026, 12, 8, 3, 15),
      ),
      0.5,
    );
  });
}
