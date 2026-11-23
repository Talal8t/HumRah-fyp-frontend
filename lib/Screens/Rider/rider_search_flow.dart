import 'package:flutter/material.dart';
import 'package:fyp/Screens/Common/general_error_screen.dart';
import 'package:fyp/models/place_result.dart';
import 'package:fyp/models/rider_ride.dart';
import 'package:fyp/models/vehicle_configuration.dart';
import 'package:fyp/services/rider_ride_service.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/rider_screen_layout.dart';
import 'package:fyp/Screens/Rider/rider_journey_screen.dart';

class RiderSeatSelectionScreen extends StatefulWidget {
  final RiderRideService service;
  final PlaceResult pickup;
  final PlaceResult destination;
  final bool scheduled;
  const RiderSeatSelectionScreen({
    super.key,
    required this.service,
    required this.pickup,
    required this.destination,
    this.scheduled = false,
  });
  @override
  State<RiderSeatSelectionScreen> createState() =>
      _RiderSeatSelectionScreenState();
}

class _RiderSeatSelectionScreenState extends State<RiderSeatSelectionScreen> {
  final Set<SeatPosition> _seats = {};
  int _bags = 0;
  DateTime? _departure;
  String? _error;
  @override
  void initState() {
    super.initState();
    if (widget.scheduled) {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      _departure = DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 8, 30);
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final current = _departure ?? now;
    final date = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateUtils.dateOnly(now),
      lastDate: now.add(const Duration(days: 90)),
    );
    if (!mounted || date == null) return;
    setState(() {
      _departure = DateTime(
        date.year,
        date.month,
        date.day,
        current.hour,
        current.minute,
      );
      _error = null;
    });
  }

  Future<void> _pickTime() async {
    final current = _departure ?? DateTime.now();
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (!mounted || time == null) return;
    setState(() {
      _departure = DateTime(
        current.year,
        current.month,
        current.day,
        time.hour,
        time.minute,
      );
      _error = null;
    });
  }

  Widget _seat(SeatPosition? seat) {
    final selected = _seats.contains(seat);
    final label = seat?.label ?? 'Driver';
    return Expanded(
      child: Semantics(
        selected: selected,
        button: seat != null,
        label: label,
        child: InkWell(
          onTap: seat == null
              ? null
              : () => setState(() {
                  selected ? _seats.remove(seat) : _seats.add(seat);
                }),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                Container(
                  width: 52,
                  height: 58,
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.orange
                        : seat == null
                        ? AppColors.cream
                        : Colors.white,
                    border: Border.all(
                      color: selected ? AppColors.orange : AppColors.border,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    seat == null ? Icons.block : Icons.event_seat_outlined,
                    color: selected ? Colors.white : AppColors.grey,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 10),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static bool _explainedAutomaticSeat = false;

  Future<void> _skipSeat() async {
    if (!_explainedAutomaticSeat) {
      final agreed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Let HumRah choose your seat?'),
          content: const Text(
            'An available seat will be selected automatically for each matching ride. Your seat is confirmed when the driver accepts.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Choose a seat'),
            ),
            AppButton(
              title: 'Use automatic selection',
              onPressed: () => Navigator.pop(context, true),
            ),
          ],
        ),
      );
      if (!mounted || agreed != true) return;
      _explainedAutomaticSeat = true;
    }
    _continue(automaticSeat: true);
  }

  void _continue({bool automaticSeat = false}) {
    final search = RiderSearch(
      pickup: widget.pickup,
      destination: widget.destination,
      seats: automaticSeat ? {} : _seats,
      automaticSeat: automaticSeat,
      luggageBags: _bags,
      departure: _departure,
    );
    final error = search.validationError(DateTime.now());
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            RiderMatchingRidesScreen(service: widget.service, search: search),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => RiderPage(
    title: widget.scheduled ? 'Schedule Ride' : 'Choose Your Seat',
    footer: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppButton(
          title: widget.scheduled ? 'Schedule Ride' : 'Continue',
          height: 54,
          borderRadius: 12,
          onPressed: _seats.isEmpty ? null : _continue,
        ),
        TextButton(
          onPressed: _skipSeat,
          child: const Text('Skip seat selection'),
        ),
      ],
    ),
    children: [
      riderNote(
        widget.scheduled
            ? 'Plan your ride for later.'
            : 'Select your preferred available seat.',
      ),
      RiderCard(
        children: [
          riderInfo('From', widget.pickup.address),
          const Divider(),
          riderInfo('To', widget.destination.address),
        ],
      ),
      if (widget.scheduled)
        RiderCard(
          children: [
            const Text(
              'Departure',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Date'),
              subtitle: Text(
                MaterialLocalizations.of(context).formatMediumDate(_departure!),
              ),
              leading: const Icon(
                Icons.calendar_month_outlined,
                color: AppColors.orange,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: _pickDate,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Time'),
              subtitle: Text(
                TimeOfDay.fromDateTime(_departure!).format(context),
              ),
              leading: const Icon(
                Icons.schedule_rounded,
                color: AppColors.orange,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: _pickTime,
            ),
          ],
        ),
      RiderCard(
        children: [
          const Center(
            child: Text(
              'FRONT',
              style: TextStyle(fontSize: 10, color: AppColors.grey),
            ),
          ),
          const Divider(indent: 60, endIndent: 60),
          Row(
            children: [
              _seat(SeatPosition.frontPassenger),
              const Spacer(),
              _seat(null),
            ],
          ),
          Row(
            children: [
              _seat(SeatPosition.rearLeft),
              _seat(SeatPosition.rearMiddle),
              _seat(SeatPosition.rearRight),
            ],
          ),
          const Center(
            child: Text(
              'REAR',
              style: TextStyle(fontSize: 10, color: AppColors.grey),
            ),
          ),
        ],
      ),
      riderNote(
        'Available seats are provisional until the driver accepts your request.',
      ),
      RiderCard(
        children: [
          const Text(
            'Selected seats',
            style: TextStyle(fontSize: 11, color: AppColors.grey),
          ),
          const SizedBox(height: 6),
          Text(
            _seats.isEmpty
                ? 'No seat selected'
                : _seats.map((s) => s.label).join(', '),
          ),
        ],
      ),
      RiderCard(
        children: [
          const Text('Preferences & Luggage'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final (count, label) in [
                (0, 'None'),
                (1, '1 small bag'),
                (2, '2 small bags'),
              ])
                ChoiceChip(
                  label: Text(label),
                  selected: _bags == count,
                  onSelected: (_) => setState(() => _bags = count),
                ),
            ],
          ),
          const SizedBox(height: 8),
          riderNote('Saved rider preferences apply to sample ride matching.'),
        ],
      ),
      if (_error != null)
        Text(_error!, style: const TextStyle(color: Colors.red)),
    ],
  );
}

class RiderMatchingRidesScreen extends StatefulWidget {
  final RiderRideService service;
  final RiderSearch search;
  const RiderMatchingRidesScreen({
    super.key,
    required this.service,
    required this.search,
  });
  @override
  State<RiderMatchingRidesScreen> createState() =>
      _RiderMatchingRidesScreenState();
}

class _RiderMatchingRidesScreenState extends State<RiderMatchingRidesScreen> {
  List<RiderOffer> _rides = [];
  RiderOffer? _selected;
  bool _loading = true;
  String? _error;
  double _maxContribution = double.infinity;
  final Set<String> _filters = {};
  int _minimumSeats = 0;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rides = await widget.service.search(widget.search);
      if (!mounted) return;
      setState(() {
        _rides = rides;
        _selected = rides.isEmpty ? null : rides.first;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Unable to search rides. Please try again.');
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => GeneralErrorScreen(onRetry: _load)),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _filter() async {
    final maximum =
        500.0 * (widget.search.automaticSeat ? 1 : widget.search.seats.length);
    double value = _maxContribution.isFinite ? _maxContribution : maximum;
    final filters = Set<String>.of(_filters);
    int minimumSeats = _minimumSeats;
    final applied = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, update) => SizedBox(
          height: MediaQuery.sizeOf(context).height * .8,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Filter Rides',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView(
                    children: [
                      const Text('Maximum estimated contribution'),
                      Slider(
                        min: 0,
                        max: maximum,
                        divisions: 20,
                        value: value,
                        label: 'PKR ${value.round()}',
                        onChanged: (v) => update(() => value = v),
                      ),
                      Text('PKR ${value.round()}'),
                      const SizedBox(height: 16),
                      const Text('Ride Preferences'),
                      Wrap(
                        spacing: 8,
                        children:
                            [
                                  'Quiet ride',
                                  'Conversation okay',
                                  'No smoking',
                                  'Air conditioning',
                                ]
                                .map(
                                  (label) => FilterChip(
                                    label: Text(label),
                                    selected: filters.contains(label),
                                    onSelected: (selected) => update(() {
                                      selected
                                          ? filters.add(label)
                                          : filters.remove(label);
                                    }),
                                  ),
                                )
                                .toList(),
                      ),
                      const SizedBox(height: 16),
                      const Text('Travel Preferences'),
                      Wrap(
                        spacing: 8,
                        children:
                            [
                                  'Daily commute',
                                  'University',
                                  'Work',
                                  'City-to-city',
                                  'Weekend travel',
                                  'Courier',
                                ]
                                .map(
                                  (label) => FilterChip(
                                    label: Text(label),
                                    selected: filters.contains(label),
                                    onSelected: (selected) => update(() {
                                      selected
                                          ? filters.add(label)
                                          : filters.remove(label);
                                    }),
                                  ),
                                )
                                .toList(),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<int>(
                        key: ValueKey(minimumSeats),
                        initialValue: minimumSeats,
                        decoration: const InputDecoration(
                          labelText: 'Available seats',
                        ),
                        items: List.generate(
                          5,
                          (i) => DropdownMenuItem(
                            value: i,
                            child: Text(i == 0 ? 'Any seats' : '$i+ seats'),
                          ),
                        ),
                        onChanged: (v) => update(() => minimumSeats = v ?? 0),
                      ),
                      const SizedBox(height: 12),
                      riderNote(
                        'Filters apply to the demonstration dataset only.',
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => update(() {
                          value = maximum;
                          filters.clear();
                          minimumSeats = 0;
                        }),
                        child: const Text('Reset'),
                      ),
                    ),
                    Expanded(
                      child: AppButton(
                        title: 'Apply Filters',
                        onPressed: () => Navigator.pop(sheetContext, true),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (!mounted || applied != true) return;
    setState(() {
      _maxContribution = value;
      _filters
        ..clear()
        ..addAll(filters);
      _minimumSeats = minimumSeats;
      final visible = _visible;
      if (!visible.contains(_selected)) {
        _selected = visible.isEmpty ? null : visible.first;
      }
    });
  }

  List<RiderOffer> get _visible => _rides
      .where(
        (ride) =>
            ride.contributionPkr *
                    (widget.search.automaticSeat
                        ? 1
                        : widget.search.seats.length) <=
                _maxContribution &&
            (ride.freeSeatCount ?? ride.availableSeats.length) >=
                _minimumSeats &&
            ride.preferences.containsAll(_filters),
      )
      .toList();
  @override
  Widget build(BuildContext context) {
    final visible = _visible;
    return RiderPage(
      title: _loading ? 'Finding a Ride' : 'Matching Rides',
      footer: AppButton(
        title: visible.isEmpty ? 'Try Again' : 'View Ride',
        height: 54,
        borderRadius: 12,
        onPressed: _loading
            ? null
            : visible.isEmpty
            ? _load
            : () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RiderRideDetailsScreen(
                    service: widget.service,
                    offer: _selected ?? visible.first,
                  ),
                ),
              ),
      ),
      children: [
        Text(
          '${widget.search.pickup.address} → ${widget.search.destination.address}',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        riderNote(
          widget.search.departure == null
              ? 'Instant · ${(widget.search.automaticSeat ? 1 : widget.search.seats.length)} seat(s)'
              : '${widget.search.departure} · ${(widget.search.automaticSeat ? 1 : widget.search.seats.length)} seat(s)',
        ),
        if (widget.service is MockRiderRideService)
          const Chip(
            avatar: Icon(Icons.science_outlined, color: AppColors.orange),
            label: Text('Offline sample rides'),
          ),
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(60),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.orange),
            ),
          ),
        if (_error != null) ...[
          Text(_error!),
          TextButton(onPressed: _load, child: const Text('Try Again')),
        ],
        if (!_loading && _error == null) ...[
          Row(
            children: [
              Expanded(child: Text('${visible.length} rides match your route')),
              IconButton(
                tooltip: 'Filter rides',
                onPressed: _filter,
                icon: riderIcon('filter_rides44_px_touch_target'),
              ),
            ],
          ),
          if (visible.isEmpty) ...[
            const SizedBox(height: 24),
            const Text(
              'No rides match your preferences',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            RiderCard(
              children: [
                riderInfo(
                  'YOUR TRIP',
                  '${widget.search.pickup.address} → ${widget.search.destination.address}',
                ),
              ],
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Adjust Preferences'),
            ),
            TextButton(
              onPressed: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => RiderSeatSelectionScreen(
                    service: widget.service,
                    pickup: widget.search.pickup,
                    destination: widget.search.destination,
                    scheduled: true,
                  ),
                ),
              ),
              child: const Text('Schedule for Later'),
            ),
          ],
          ...visible.map(
            (offer) => InkWell(
              onTap: () => setState(() => _selected = offer),
              borderRadius: BorderRadius.circular(16),
              child: RiderOfferCard(offer: offer, selected: _selected == offer),
            ),
          ),
        ],
      ],
    );
  }
}

class RiderOfferCard extends StatelessWidget {
  final RiderOffer offer;
  final bool selected;
  const RiderOfferCard({super.key, required this.offer, this.selected = false});
  @override
  Widget build(BuildContext context) => RiderCard(
    selected: selected,
    children: [
      Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFFFFEADD),
            foregroundColor: AppColors.orange,
            child: Text(offer.initials),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  offer.driverName,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    riderIcon('icon_rating'),
                    const SizedBox(width: 4),
                    Text(
                      offer.isServerOffer
                          ? 'Unavailable'
                          : offer.rating.toString(),
                      style: const TextStyle(
                        color: AppColors.grey,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Text(
            TimeOfDay.fromDateTime(offer.departure).format(context),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      const SizedBox(height: 12),
      _routeLine('icon_pickup_pin', 'Pickup: ${offer.search.pickup.address}'),
      _routeLine(
        'icon_destination',
        'Drop-off: ${offer.search.destination.address}',
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 12,
        runSpacing: 8,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              riderIcon('icon_seats'),
              const SizedBox(width: 4),
              Text(
                '${(offer.freeSeatCount ?? offer.availableSeats.length)} seats available',
                style: const TextStyle(fontSize: 11, color: AppColors.grey),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              riderIcon('icon_vehicle'),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  offer.vehicle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: AppColors.grey),
                ),
              ),
            ],
          ),
        ],
      ),
      const SizedBox(height: 8),
      riderInfo(
        offer.isServerOffer
            ? 'Matched by IIS'
            : '${offer.routeMatch}% sample route match',
        offer.isServerOffer
            ? 'Quote after request'
            : 'Est. PKR ${(offer.contributionPkr * offer.search.seats.length).round()}',
      ),
    ],
  );
  Widget _routeLine(String icon, String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        riderIcon(icon),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
      ],
    ),
  );
}

class RiderRideDetailsScreen extends StatefulWidget {
  final RiderRideService service;
  final RiderOffer offer;
  const RiderRideDetailsScreen({
    super.key,
    required this.service,
    required this.offer,
  });
  @override
  State<RiderRideDetailsScreen> createState() => _RiderRideDetailsScreenState();
}

class _RiderRideDetailsScreenState extends State<RiderRideDetailsScreen> {
  bool _sending = false;
  String? _error;
  Future<void> _request() async {
    if (_sending) return;
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.cream,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Confirm Join Request',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                riderNote(
                  'Review your ride details before sending the request.',
                ),
                riderInfo('Driver', widget.offer.driverName),
                riderInfo('Pickup', widget.offer.search.pickup.address),
                riderInfo('Drop-off', widget.offer.search.destination.address),
                riderInfo(
                  'Seats requested',
                  widget.offer.search.seats.length.toString(),
                ),
                riderInfo(
                  'Estimated contribution',
                  widget.offer.isServerOffer
                      ? 'Quote after request'
                      : 'PKR ${(widget.offer.contributionPkr * widget.offer.search.seats.length).round()}',
                ),
                const SizedBox(height: 10),
                AppButton(
                  title: 'Send Request',
                  onPressed: () => Navigator.pop(sheetContext, true),
                ),
                const SizedBox(height: 8),
                AppButton(
                  title: 'Not Now',
                  variant: AppButtonVariant.outlined,
                  onPressed: () => Navigator.pop(sheetContext, false),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final booking = await widget.service.request(widget.offer);
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              RiderJourneyScreen(service: widget.service, booking: booking),
        ),
      );
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error
              .toString()
              .replaceFirst('Bad state: ', '')
              .replaceFirst('Invalid argument(s): ', ''),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => RiderPage(
    title: 'Ride Details',
    footer: AppButton(
      title: 'Request to Join',
      borderRadius: 12,
      height: 54,
      isLoading: _sending,
      loadingText: 'Sending request...',
      onPressed: _request,
    ),
    children: [
      RiderOfferCard(offer: widget.offer, selected: true),
      RiderCard(
        children: [
          riderInfo('Vehicle', widget.offer.vehicle),
          riderInfo('Number plate', widget.offer.plate),
          const Divider(),
          riderInfo('YOUR PICKUP', widget.offer.search.pickup.address),
          riderInfo('YOUR DROP-OFF', widget.offer.search.destination.address),
          riderInfo(
            'Departure',
            TimeOfDay.fromDateTime(widget.offer.departure).format(context),
          ),
        ],
      ),
      RiderCard(
        children: [
          const Text('RIDE DETAILS'),
          riderInfo(
            'Seats available',
            (widget.offer.freeSeatCount ?? widget.offer.availableSeats.length)
                .toString(),
          ),
          riderInfo(
            'Seats requested',
            widget.offer.search.seats.length.toString(),
          ),
          riderInfo(
            'Preferred seats',
            widget.offer.search.seats.map((s) => s.label).join(', '),
          ),
          riderInfo('Luggage bags', widget.offer.search.luggageBags.toString()),
          riderNote(widget.offer.preferences.join(' · ')),
        ],
      ),
      RiderCard(
        children: [
          const Text('ESTIMATED CONTRIBUTION'),
          const SizedBox(height: 8),
          Text(
            widget.offer.isServerOffer
                ? 'Quote after request'
                : 'PKR ${(widget.offer.contributionPkr * widget.offer.search.seats.length).round()}',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          riderNote(
            widget.offer.isServerOffer
                ? 'Request the ride to review the fare from the server.'
                : 'Sample estimate. Final contribution may adjust based on the shared journey. No payment is collected.',
          ),
        ],
      ),
      if (_error != null)
        Text(_error!, style: const TextStyle(color: Colors.red)),
    ],
  );
}
