import 'package:flutter/material.dart';

class RiderFareBreakdownWidget extends StatelessWidget {
  // Backend se received fare object.
  final Map<dynamic, dynamic>? fare;

  // Rider ne kitni seats request ki hain.
  final int? requestedSeats;

  // Compact mode matching cards ke liye hai.
  final bool compact;

  const RiderFareBreakdownWidget({
    super.key,
    required this.fare,
    this.requestedSeats,
    this.compact = false,
  });

  // =====================================
  // COLORS
  // =====================================

  static const Color accent = Color(0xFFE86A2A);

  static const Color ink = Color(0xFF252525);

  static const Color muted = Color(0xFF77716B);

  static const Color border = Color(0xFFDED8D0);

  static const Color tint = Color(0xFFFCEDE3);

  static const Color green = Color(0xFF278347);

  static const Color lightGreen = Color(0xFFEFF6EF);

  // =====================================
  // VALIDATE NUMERIC VALUE
  // =====================================

  bool validNumber(dynamic value) {
    // Backend ka number int ya double ho sakta hai.
    return value is num && value.isFinite && value >= 0;
  }

  // =====================================
  // VALIDATE MAIN FARE
  // =====================================

  bool get validFare {
    if (fare == null) {
      return false;
    }

    final estimate = fare!['estimatedAmount'];

    final maximum = fare!['maximumAmount'];

    if (!validNumber(estimate) || !validNumber(maximum)) {
      return false;
    }

    // Maximum contribution estimate se kam nahi honi chahiye.
    return maximum >= estimate && fare!['currency'] == 'PKR';
  }

  // =====================================
  // FORMAT AMOUNT
  // =====================================

  String money(dynamic value) {
    // Missing amount ko zero assume nahi karna.
    if (!validNumber(value) || fare?['currency'] != 'PKR') {
      return 'Unavailable';
    }

    return 'Rs. ${(value as num).toStringAsFixed(2)}';
  }

  // =====================================
  // FORMAT DISTANCE
  // =====================================

  String distance(dynamic value) {
    if (!validNumber(value)) {
      return 'Unavailable';
    }

    return '${(value as num).toStringAsFixed(2)} km';
  }

  // =====================================
  // COMMON LABEL
  // =====================================

  Widget label(String text) {
    return Text(
      text,
      style: const TextStyle(color: muted, fontSize: 12, height: 1.4),
    );
  }

  // =====================================
  // COMMON DETAIL ROW
  // =====================================

  Widget detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Expanded(
            flex: 3,

            child: Text(
              title,

              style: const TextStyle(color: muted, fontSize: 13),
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            flex: 2,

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
  }

  // =====================================
  // UNAVAILABLE FARE
  // =====================================

  Widget buildUnavailableFare() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: const Color(0xFFF6F4F0),

        borderRadius: BorderRadius.circular(12),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Row(
            children: [
              Icon(Icons.info_outline, color: muted, size: 20),

              SizedBox(width: 8),

              Expanded(
                child: Text(
                  'Contribution unavailable',

                  style: TextStyle(color: ink, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          label(
            'The latest contribution could not '
            'be established. Review the ride again.',
          ),
        ],
      ),
    );
  }

  // =====================================
  // COMPACT FINANCIAL CARD
  // =====================================

  Widget buildCompactFare() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: tint,

        borderRadius: BorderRadius.circular(12),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          label('Estimated contribution'),

          const SizedBox(height: 4),

          Text(
            money(fare?['estimatedAmount']),

            style: const TextStyle(
              color: accent,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            'Maximum ${money(fare?['maximumAmount'])}',

            style: const TextStyle(
              color: ink,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),

          if (requestedSeats != null && requestedSeats! > 0) ...[
            const SizedBox(height: 4),

            label(
              'Total for $requestedSeats '
              '${requestedSeats == 1 ? 'seat' : 'seats'}',
            ),
          ],
        ],
      ),
    );
  }

  // =====================================
  // PRICE PROTECTION INFORMATION
  // =====================================

  Widget buildPriceProtection() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: lightGreen,

        borderRadius: BorderRadius.circular(10),
      ),

      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Icon(Icons.verified_user_outlined, color: green, size: 20),

              SizedBox(width: 8),

              Expanded(
                child: Text(
                  'Price protection',

                  style: TextStyle(
                    color: green,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 8),

          Text(
            'Your confirmed contribution cannot '
            'exceed your accepted maximum. Once '
            'your fare is locked, your payable '
            'amount cannot exceed the locked fare.',

            style: TextStyle(color: green, fontSize: 12, height: 1.5),
          ),
        ],
      ),
    );
  }

  // =====================================
  // DETAILED FINANCIAL CARD
  // =====================================

  Widget buildDetailedFare() {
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
              Icon(
                Icons.account_balance_wallet_outlined,
                color: accent,
                size: 23,
              ),

              SizedBox(width: 10),

              Expanded(
                child: Text(
                  'Contribution breakdown',

                  style: TextStyle(
                    color: ink,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Estimated contribution highlight karna.
          Container(
            width: double.infinity,

            padding: const EdgeInsets.all(14),

            decoration: BoxDecoration(
              color: tint,

              borderRadius: BorderRadius.circular(10),
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                label('Estimated contribution'),

                const SizedBox(height: 4),

                Text(
                  money(fare?['estimatedAmount']),

                  style: const TextStyle(
                    color: accent,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 4),

                label(
                  'Total estimated contribution '
                  'for your requested seats.',
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          detailRow(
            'Shared journey distance',

            distance(fare?['sharedDistanceKm']),
          ),

          if (requestedSeats != null && requestedSeats! > 0)
            detailRow('Requested seats', requestedSeats.toString()),

          const Divider(height: 24),

          const Text(
            'Cost breakdown',

            style: TextStyle(
              color: ink,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          // Backend ki calculated amounts directly show karo.
          detailRow(
            'Shared journey contribution',

            money(fare?['sharedJourneyAmount']),
          ),

          detailRow(
            'Estimated detour contribution',

            money(fare?['eligibleDetourAmount']),
          ),

          detailRow('Platform fee', money(fare?['platformFeeAmount'])),

          const Divider(height: 24),

          label('Maximum contribution'),

          const SizedBox(height: 6),

          Text(
            money(fare?['maximumAmount']),

            style: const TextStyle(
              color: ink,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          label(
            'This is the maximum contribution '
            'you are being asked to accept.',
          ),

          const SizedBox(height: 14),

          buildPriceProtection(),

          const SizedBox(height: 12),

          label(
            'The final contribution is determined '
            'by the backend when the journey '
            'is completed.',
          ),
        ],
      ),
    );
  }

  // =====================================
  // MAIN WIDGET
  // =====================================

  @override
  Widget build(BuildContext context) {
    // Invalid ya missing fare safely handle karo.
    if (!validFare) {
      return buildUnavailableFare();
    }

    // Matching list ke liye chota card.
    if (compact) {
      return buildCompactFare();
    }

    // Confirmation aur details ke liye full card.
    return buildDetailedFare();
  }
}
