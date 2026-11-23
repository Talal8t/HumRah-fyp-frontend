import 'package:flutter/material.dart';
import 'package:fyp/models/rider_ride.dart';
import 'package:fyp/services/rider_ride_service.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/rider_screen_layout.dart';
import 'package:fyp/Screens/Rider/rider_journey_screen.dart';

class RiderMyRidesScreen extends StatefulWidget {
  final RiderRideService service;
  final bool initialHistory;
  const RiderMyRidesScreen({
    super.key,
    required this.service,
    this.initialHistory = false,
  });
  @override
  State<RiderMyRidesScreen> createState() => _RiderMyRidesScreenState();
}

class _RiderMyRidesScreenState extends State<RiderMyRidesScreen> {
  late bool _history = widget.initialHistory;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.service,
    builder: (context, _) {
      final bookings = widget.service.bookings
          .where((b) => b.stage.isTerminal == _history)
          .toList()
          .reversed
          .toList();
      return RiderPage(
        title: 'My Rides',
        children: [
          Row(
            children: [
              Expanded(
                child: AppButton(
                  title: 'Upcoming',
                  variant: _history
                      ? AppButtonVariant.outlined
                      : AppButtonVariant.primary,
                  onPressed: () => setState(() => _history = false),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                  title: 'History',
                  variant: _history
                      ? AppButtonVariant.primary
                      : AppButtonVariant.outlined,
                  onPressed: () => setState(() => _history = true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          riderNote(
            'Offline demo · These are your in-session requests and bookings.',
          ),
          if (bookings.isEmpty)
            RiderCard(
              children: [
                const Text(
                  'No rides yet',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text(
                  _history
                      ? 'Your previous shared journeys will appear here.'
                      : 'Search for a ride and send a request to see it here.',
                ),
              ],
            ),
          ...bookings.map(
            (b) => RiderCard(
              selected: true,
              children: [
                Text(
                  '${b.offer.search.pickup.address} → ${b.offer.search.destination.address}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                riderInfo('Driver', b.offer.driverName),
                riderInfo(
                  'When',
                  '${MaterialLocalizations.of(context).formatMediumDate(b.offer.departure)} · ${TimeOfDay.fromDateTime(b.offer.departure).format(context)}',
                ),
                riderInfo('Status', b.stage.label),
                riderInfo(
                  'Seats',
                  b.offer.isServerOffer
                      ? (b.assignedSeatNumbers.isEmpty
                            ? 'Unassigned'
                            : b.assignedSeatNumbers.join(', '))
                      : b.offer.search.seats.length.toString(),
                ),
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => b.stage == RiderBookingStage.completed
                          ? RiderHistoricalDetailsScreen(
                              service: widget.service,
                              booking: b,
                            )
                          : RiderJourneyScreen(
                              service: widget.service,
                              booking: b,
                            ),
                    ),
                  ),
                  child: Text(
                    b.stage == RiderBookingStage.pending
                        ? 'View Request →'
                        : 'View Ride →',
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

class RiderHistoricalDetailsScreen extends StatelessWidget {
  final RiderRideService service;
  final RiderBooking booking;
  const RiderHistoricalDetailsScreen({
    super.key,
    required this.service,
    required this.booking,
  });
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: service,
    builder: (context, _) => RiderPage(
      title: 'Ride Details',
      footer: AppButton(title: 'Done', onPressed: () => Navigator.pop(context)),
      children: [
        const Text('COMPLETED'),
        const SizedBox(height: 12),
        RiderCard(
          children: [
            riderInfo('Pickup', booking.offer.search.pickup.address),
            riderInfo('Drop-off', booking.offer.search.destination.address),
            riderInfo('Driver', booking.offer.driverName),
            riderInfo('Vehicle', booking.offer.vehicle),
            riderInfo('Number plate', booking.offer.plate),
            riderInfo(
              booking.offer.isServerOffer
                  ? 'Final contribution'
                  : 'Sample final contribution',
              booking.offer.isServerOffer
                  ? (booking.finalFare == null
                        ? 'Pending settlement'
                        : 'PKR ${booking.finalFare}')
                  : 'PKR ${(booking.offer.contributionPkr * booking.offer.search.seats.length * .94).round()}',
            ),
            riderInfo(
              'Your rating',
              booking.rating == null
                  ? 'Not rated yet'
                  : '${booking.rating} / 5',
            ),
            riderInfo('Ride reference', booking.bookingId ?? booking.requestId),
          ],
        ),
        riderNote('In-session demo history. No payment was collected.'),
        AppButton(
          title: booking.rating == null ? 'Rate Driver' : 'View Trip Summary',
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            useSafeArea: true,
            isScrollControlled: true,
            builder: (_) =>
                RiderTripSummarySheet(service: service, booking: booking),
          ),
        ),
      ],
    ),
  );
}

class RiderActivityScreen extends StatelessWidget {
  final RiderRideService service;
  const RiderActivityScreen({super.key, required this.service});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: service,
    builder: (context, _) {
      final completed = service.bookings
          .where((b) => b.stage == RiderBookingStage.completed)
          .length;
      return RiderPage(
        title: 'Ride Activity & Ratings',
        children: [
          riderNote('Your completed shared journeys and reputation.'),
          RiderCard(
            children: [
              riderInfo('RIDER RATING', 'Not rated yet'),
              riderInfo('COMPLETED RIDES', completed.toString()),
            ],
          ),
          riderNote(
            'Ratings received from drivers require backend integration. Ratings you submit appear in your ride details.',
          ),
          AppButton(
            title: 'View Ride History',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    RiderMyRidesScreen(service: service, initialHistory: true),
              ),
            ),
          ),
        ],
      );
    },
  );
}
