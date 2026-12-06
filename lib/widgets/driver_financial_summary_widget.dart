import 'package:flutter/material.dart';

// Yeh widget sirf backend data display karta hai.
// Is mein API request, timer ya fare calculation nahi hai.
class DriverFinancialSummaryWidget extends StatelessWidget {
  final Map<String, dynamic>? summary;
  final String unavailableMessage;

  const DriverFinancialSummaryWidget({
    super.key,
    required this.summary,
    this.unavailableMessage =
        'Financial summary unavailable. Checking on the next ride update.',
  });

  static const accent = Color(0xFFE86A2A);
  static const ink = Color(0xFF252525);
  static const muted = Color(0xFF77716B);
  static const border = Color(0xFFDED8D0);
  static const green = Color(0xFF278347);

  bool validAmount(dynamic value) => value is num && value.isFinite;

  String money(dynamic value, {String fallback = 'Unavailable'}) {
    if (value is! num || !value.isFinite) return fallback;
    return 'Rs. ${value.toStringAsFixed(2)}';
  }

  Widget label(String text) => Text(
    text,
    style: const TextStyle(color: muted, fontSize: 12, height: 1.4),
  );

  Widget detail(String name, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: label(name)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: ink,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );

  String statusText(dynamic status) {
    switch (status) {
      case 'PickedUp':
        return 'Onboard';
      case 'Completed':
        return 'Dropped off';
      case 'NoShow':
        return 'No show';
      case 'Arrived':
        return 'At pickup';
      default:
        return status?.toString() ?? 'Unavailable';
    }
  }

  Widget passengerRow(Map<String, dynamic> passenger) {
    final rawName = passenger['riderName'];
    final name = rawName is String && rawName.trim().isNotEmpty
        ? rawName.trim()
        : 'Passenger';
    final excluded = passenger['isIncluded'] != true;
    final status = passenger['bookingStatus'];
    final noCharge = status == 'Cancelled' || status == 'NoShow';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: const Color(0xFFFCEDE3),
            foregroundColor: accent,
            child: Text(String.fromCharCode(name.runes.first).toUpperCase()),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
                label(statusText(status)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            noCharge
                ? 'No charge'
                : excluded
                ? 'Excluded'
                : money(passenger['payableAmount'], fallback: 'Pending'),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = summary;
    final complete = data?['contributionsComplete'] == true;
    final finalized = data?['isFinalized'] == true && complete;
    final cancelled = data?['rideStatus'] == 'Cancelled';
    final coverage = data?['contributionCoveragePercentage'];
    final balance = data?['baseCostBalance'];
    final rawPassengers = data?['passengers'];
    final passengers = rawPassengers is List
        ? rawPassengers.whereType<Map<String, dynamic>>().toList()
        : <Map<String, dynamic>>[];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.account_balance_wallet_outlined, color: accent),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Journey finances',
                  style: TextStyle(
                    color: ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (data == null)
            label(unavailableMessage)
          else ...[
            label(
              cancelled
                  ? 'Cancelled ride'
                  : finalized
                  ? 'Finalized passenger contributions'
                  : complete
                  ? 'Estimated contributions'
                  : 'Waiting for calculation',
            ),
            const SizedBox(height: 10),
            detail(
              'Original estimated journey cost',
              money(data['baseJourneyCost']),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F7F1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  label(
                    finalized
                        ? 'Total finalized contributions'
                        : 'Total passenger contributions',
                  ),
                  const SizedBox(height: 4),
                  Text(
                    complete
                        ? money(
                            data['passengerContributionTotal'],
                            fallback: 'Pending',
                          )
                        : 'Pending',
                    style: const TextStyle(
                      color: green,
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            if (!cancelled && complete) ...[
              const SizedBox(height: 8),
              // Negative balance ko chhupana nahi: yeh profit nahi hai.
              detail(
                'Remaining base expense (before extra costs)',
                money(balance),
              ),
              if (coverage is num && coverage.isFinite && coverage >= 0) ...[
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    // Sirf progress bar ki visual range 0–100% hai.
                    value: (coverage / 100).clamp(0.0, 1.0).toDouble(),
                    color: green,
                    backgroundColor: const Color(0xFFE8E3DD),
                    minHeight: 7,
                  ),
                ),
                const SizedBox(height: 6),
                label(
                  '${coverage.toStringAsFixed(2)}% of original estimated cost covered',
                ),
              ],
            ],
            const Divider(height: 24),
            const Text(
              'Passenger contributions',
              style: TextStyle(fontWeight: FontWeight.w700, color: ink),
            ),
            const SizedBox(height: 6),
            if (passengers.isEmpty) label('No passenger bookings yet.'),
            for (final passenger in passengers) passengerRow(passenger),
            const Divider(height: 24),
            if (!cancelled) ...[
              detail(
                'Actual additional expense',
                money(data['additionalJourneyCost'], fallback: 'Not measured'),
              ),
              if (validAmount(data['totalJourneyCost']))
                detail('Total journey cost', money(data['totalJourneyCost'])),
              if (validAmount(data['driverContribution']))
                detail(
                  'Driver contribution',
                  money(data['driverContribution']),
                ),
              if (validAmount(data['netSavings']))
                detail('Net savings', money(data['netSavings'])),
              if (data['netSavings'] == null)
                label(
                  'Actual net savings are not available because additional travel costs have not been measured.',
                ),
              const SizedBox(height: 6),
            ],
            label(
              'Contributions are amounts payable, not confirmed payments received.',
            ),
          ],
        ],
      ),
    );
  }
}
