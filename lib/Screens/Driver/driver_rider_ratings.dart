import 'package:flutter/material.dart';
import 'package:fyp/models/driver_ride_request.dart';
import 'package:fyp/services/driver_ride_requests_service.dart';
import 'package:fyp/services/humrah_api.dart';
import 'package:fyp/theme/app_colors.dart';

class DriverRiderRatings extends StatelessWidget {
  const DriverRiderRatings({super.key, required this.service});

  final DriverRideRequestsService service;

  @override
  Widget build(BuildContext context) {
    final live = service;
    if (live is! IisDriverRideRequestsService) return const SizedBox.shrink();

    return Column(
      children: [
        for (final rider in live.requests)
          if (rider.status == DriverRequestStatus.droppedOff &&
              live.bookingIdFor(rider.id) != null)
            OutlinedButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => _RiderRatingDialog(
                  bookingId: live.bookingIdFor(rider.id)!,
                  riderName: rider.riderName,
                ),
              ),
              child: Text('Rate ${rider.riderName}'),
            ),
      ],
    );
  }
}

class _RiderRatingDialog extends StatefulWidget {
  const _RiderRatingDialog({required this.bookingId, required this.riderName});

  final int bookingId;
  final String riderName;

  @override
  State<_RiderRatingDialog> createState() => _RiderRatingDialogState();
}

class _RiderRatingDialogState extends State<_RiderRatingDialog> {
  final _review = TextEditingController();
  int _score = 0;
  bool _busy = true;
  bool _canRate = false;
  bool _alreadyRated = false;
  String? _error;

  String get _path => '/api/ratings/bookings/${widget.bookingId}';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _review.dispose();
    super.dispose();
  }

  Future<void> _load({bool submit = false}) async {
    final api = HumrahApi.instance;
    final token = api.token;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (submit) {
        await api.request(
          'POST',
          _path,
          body: {
            'score': _score,
            'reviewText': _review.text.trim(),
            'feedbackTags': [],
          },
        );
      }
      if (!mounted || token != api.token) return;
      // Save ke baad server se rating dobara load karo.
      final status = await api.request('GET', '$_path/mine') as Map;
      if (!mounted || token != api.token) return;
      final saved = status['myRating'] as Map?;
      setState(() {
        _canRate = status['canRate'] == true;
        _alreadyRated = saved != null;
        if (saved != null) {
          _score = saved['score'] as int;
          _review.text = saved['reviewText'] as String? ?? '';
        }
      });
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Rate ${widget.riderName}'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_busy) const LinearProgressIndicator(),
          if (_error != null) ...[
            Text(_error!),
            TextButton(
              onPressed: _busy ? null : () => _load(),
              child: const Text('Reload'),
            ),
          ],
          if (_alreadyRated) const Text('Rating saved'),
          if (!_busy && _error == null && !_canRate && !_alreadyRated)
            const Text('This booking is not eligible for rating yet.'),
          if (_canRate || _alreadyRated) ...[
            Wrap(
              children: List.generate(
                5,
                (index) => IconButton(
                  tooltip: 'Rate ${index + 1} stars',
                  color: AppColors.orange,
                  icon: Icon(index < _score ? Icons.star : Icons.star_border),
                  onPressed: _busy || !_canRate
                      ? null
                      : () => setState(() => _score = index + 1),
                ),
              ),
            ),
            TextField(
              controller: _review,
              readOnly: _busy || !_canRate,
              maxLength: 1000,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Comment (optional)',
              ),
            ),
          ],
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: _busy ? null : () => Navigator.pop(context),
        child: const Text('Close'),
      ),
      if (_canRate)
        FilledButton(
          onPressed: _busy || _score == 0 ? null : () => _load(submit: true),
          child: const Text('Save rating'),
        ),
    ],
  );
}
