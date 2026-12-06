import 'package:flutter/material.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/rating_service.dart';

import 'package:fyp/theme/app_colors.dart';

// Driver aur Rider dono isi rating sheet ko use karenge
class RatingSheet extends StatefulWidget {
  final int bookingId;

  // Parent screen ki verified session
  final String expectedSessionId;

  const RatingSheet({
    super.key,
    required this.bookingId,
    required this.expectedSessionId,
  });

  @override
  State<RatingSheet> createState() => _RatingSheetState();
}

class _RatingSheetState extends State<RatingSheet> {
  // =====================================
  // SERVICES
  // =====================================

  final ApiService api = ApiService();

  final SessionService session = SessionService();

  late final RatingService ratingService;

  // =====================================
  // CONTROLLERS
  // =====================================

  final TextEditingController commentController = TextEditingController();

  // =====================================
  // STATE VARIABLES
  // =====================================

  // Backend ka current rating status
  Map<String, dynamic>? ratingStatus;

  // Selected stars
  int selectedScore = 0;

  // Selected feedback options
  List<String> selectedTags = [];

  bool isLoading = false;

  bool isSubmitting = false;

  bool sessionLost = false;

  String? errorMessage;

  // =====================================
  // INITIALIZATION
  // =====================================

  @override
  void initState() {
    super.initState();

    ratingService = RatingService(
      protectedApi: ProtectedApiService(api: api, session: session),
    );

    // Sheet open hone par current rating status lo
    loadRatingStatus();
  }

  // =====================================
  // COMPUTED PROPERTIES
  // =====================================

  bool get canRate => ratingStatus?['canRate'] == true;

  bool get alreadyRated => ratingStatus?['alreadyRated'] == true;

  String get reviewedUserName =>
      ratingStatus?['reviewedUserName']?.toString() ?? 'Participant';

  List<String> get feedbackOptions {
    final options = ratingStatus?['feedbackOptions'];

    if (options is List) {
      return options.whereType<String>().toList();
    }

    return [];
  }

  bool get canSubmit =>
      canRate &&
      !alreadyRated &&
      !isLoading &&
      !isSubmitting &&
      !sessionLost &&
      errorMessage == null &&
      selectedScore >= 1 &&
      selectedScore <= 5;

  // =====================================
  // SESSION VERIFICATION
  // =====================================

  Future<void> verifySession() async {
    final currentSessionId = await session.getSessionId();

    // Parent screen aur current session same honi chahiye
    if (currentSessionId == null ||
        currentSessionId != widget.expectedSessionId) {
      throw SessionChangedException();
    }
  }

  // Session ya booking access lost hone par data clear karo
  void clearPrivateData() {
    if (!mounted) return;

    setState(() {
      ratingStatus = null;

      selectedScore = 0;

      selectedTags = [];

      commentController.clear();

      sessionLost = true;

      errorMessage = 'Rating unavailable. Please reopen this screen.';
    });
  }

  // =====================================
  // LOAD RATING STATUS
  // =====================================

  Future<void> loadRatingStatus() async {
    if (!mounted || isLoading || isSubmitting || sessionLost) {
      return;
    }

    setState(() {
      isLoading = true;

      errorMessage = null;
    });

    try {
      // Current session verify karo
      await verifySession();

      if (!mounted) return;

      // Backend se rating status retrieve karo
      final data = await ratingService.getMyRatingStatus(widget.bookingId);

      // Response receive hone ke baad session verify karo
      await verifySession();

      if (!mounted) return;

      setState(() {
        applyRatingStatus(data);
      });
    } on SessionChangedException {
      clearPrivateData();
    } catch (e) {
      await handleError(e, 'Unable to load rating status.');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // =====================================
  // APPLY BACKEND STATUS
  // =====================================

  void applyRatingStatus(Map<String, dynamic> data) {
    ratingStatus = data;

    // Agar feedback options change ho jayein
    // toh unsupported selected tags remove karo
    selectedTags.removeWhere((tag) => !feedbackOptions.contains(tag));

    // Already rated ho toh saved rating display hogi
    if (alreadyRated) {
      selectedTags = [];

      selectedScore = 0;

      commentController.clear();
    }

    errorMessage = null;
  }

  // =====================================
  // COMMON ERROR HANDLING
  // =====================================

  Future<void> handleError(Object error, String message) async {
    try {
      await verifySession();
    } catch (_) {
      clearPrivateData();
      return;
    }

    if (!mounted) return;

    // Unauthorized ya unavailable booking
    if (error is ApiResponseException &&
        (error.statusCode == 401 ||
            error.statusCode == 403 ||
            error.statusCode == 404)) {
      clearPrivateData();
      return;
    }

    setState(() {
      errorMessage = message;
    });
  }

  // =====================================
  // SELECT RATING
  // =====================================

  void selectRating(int score) {
    if (!canRate ||
        isLoading ||
        isSubmitting ||
        sessionLost ||
        errorMessage != null) {
      return;
    }

    setState(() {
      selectedScore = score;
    });
  }

  // =====================================
  // SELECT FEEDBACK TAG
  // =====================================

  void toggleFeedback(String tag) {
    if (!canRate ||
        isLoading ||
        isSubmitting ||
        sessionLost ||
        errorMessage != null ||
        !feedbackOptions.contains(tag)) {
      return;
    }

    setState(() {
      if (selectedTags.contains(tag)) {
        // Already selected hai toh remove karo
        selectedTags.remove(tag);
      } else if (selectedTags.length < 3) {
        // Maximum 3 tags select kar sakte hain
        selectedTags.add(tag);
      }
    });
  }

  // =====================================
  // SUBMIT RATING
  // =====================================

  Future<void> submitRating() async {
    if (!mounted || !canSubmit) return;

    // Keyboard close karo
    FocusScope.of(context).unfocus();

    // Current selected values save karo
    final score = selectedScore;

    final comment = commentController.text.trim();

    final tags = List<String>.from(selectedTags);

    setState(() {
      isSubmitting = true;

      errorMessage = null;
    });

    try {
      await verifySession();

      if (!mounted) return;

      // Actual backend POST request
      final result = await ratingService.submitRating(
        widget.bookingId,
        score: score,
        reviewText: comment,
        feedbackTags: tags,
      );

      await verifySession();

      if (!mounted) return;

      // Successful response mein saved rating honi chahiye
      if (result['alreadyRated'] != true ||
          result['myRating'] is! Map<String, dynamic>) {
        throw StateError('Rating confirmation unavailable.');
      }

      setState(() {
        applyRatingStatus(result);
      });
    } on SessionChangedException {
      clearPrivateData();
    } catch (e) {
      // Failed response ka matlab hamesha failed save nahi hota

      if (e is ApiResponseException &&
          (e.statusCode == 401 || e.statusCode == 403 || e.statusCode == 404)) {
        await handleError(e, 'Rating access unavailable.');
      } else {
        // Dobara POST karne ke bajaye backend status check karo
        await recoverRatingStatus();
      }
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  // =====================================
  // RECOVER AFTER FAILED SUBMISSION
  // =====================================

  Future<void> recoverRatingStatus() async {
    try {
      await verifySession();

      if (!mounted) return;

      // Check karo rating database mein save hui ya nahi
      final data = await ratingService.getMyRatingStatus(widget.bookingId);

      await verifySession();

      if (!mounted) return;

      setState(() {
        applyRatingStatus(data);
      });

      // Rating exist nahi karti toh user ko inform karo
      if (!alreadyRated && canRate) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Rating was not confirmed. '
              'Please review and submit again.',
            ),
          ),
        );
      }
    } on SessionChangedException {
      clearPrivateData();
    } catch (e) {
      // Status verify na ho toh submission disable rakho
      await handleError(e, 'Submission not confirmed. Refresh rating status.');
    }
  }

  // =====================================
  // RATING LABEL
  // =====================================

  String get ratingLabel {
    switch (selectedScore) {
      case 1:
        return 'Poor';

      case 2:
        return 'Fair';

      case 3:
        return 'Good';

      case 4:
        return 'Very good';

      case 5:
        return 'Excellent';

      default:
        return 'Tap a star to rate';
    }
  }

  // =====================================
  // UNAVAILABLE REASON
  // =====================================

  String get unavailableMessage {
    switch (ratingStatus?['unavailableReason']) {
      case 'BookingNotCompleted':
        return 'This booking must be completed first.';

      case 'RideNotCompleted':
        return 'Complete your journey before rating passengers.';

      default:
        return 'Rating is currently unavailable.';
    }
  }

  // =====================================
  // STAR SELECTION WIDGET
  // =====================================

  Widget buildStars() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,

      children: List.generate(5, (index) {
        final score = index + 1;

        return IconButton(
          tooltip: 'Rate $score out of 5',

          onPressed: isSubmitting || isLoading || errorMessage != null
              ? null
              : () => selectRating(score),

          iconSize: 32,

          icon: Icon(
            score <= selectedScore
                ? Icons.star_rounded
                : Icons.star_border_rounded,

            color: score <= selectedScore ? AppColors.orange : AppColors.border,
          ),
        );
      }),
    );
  }

  // =====================================
  // FEEDBACK CHIPS
  // =====================================

  Widget buildFeedbackChips() {
    return Wrap(
      spacing: 8,

      runSpacing: 8,

      children: feedbackOptions.map((tag) {
        final selected = selectedTags.contains(tag);

        return FilterChip(
          label: Text(tag),

          selected: selected,

          showCheckmark: false,

          selectedColor: AppColors.cream,

          backgroundColor: Colors.white,

          side: BorderSide(
            color: selected ? AppColors.orange : AppColors.border,
          ),

          labelStyle: TextStyle(
            color: selected ? AppColors.orange : AppColors.black,

            fontSize: 12,
          ),

          onSelected: isSubmitting || isLoading || errorMessage != null
              ? null
              : (_) => toggleFeedback(tag),
        );
      }).toList(),
    );
  }

  // =====================================
  // RATING FORM
  // =====================================

  Widget buildRatingForm() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(16),

        border: Border.all(color: AppColors.border),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Text(
            'Your rating',

            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppColors.black,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'How was your experience?',

            style: TextStyle(color: AppColors.grey, fontSize: 13),
          ),

          const SizedBox(height: 14),

          buildStars(),

          Center(
            child: Text(
              ratingLabel,

              style: const TextStyle(
                color: AppColors.orange,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Backend options available hon toh chips show karo
          if (feedbackOptions.isNotEmpty) ...[
            const Text(
              'Quick Feedback · Optional',

              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: AppColors.black,
              ),
            ),

            const SizedBox(height: 10),

            buildFeedbackChips(),

            const SizedBox(height: 20),
          ],

          const Text(
            'Add a comment · Optional',

            style: TextStyle(
              color: AppColors.black,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 8),

          TextField(
            controller: commentController,

            enabled: !isSubmitting && !isLoading && errorMessage == null,

            maxLength: 200,

            maxLines: 3,

            decoration: InputDecoration(
              hintText: 'Share your experience...',

              hintStyle: const TextStyle(color: AppColors.grey, fontSize: 13),

              filled: true,

              fillColor: const Color(0xFFF8F6F2),

              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),

                borderSide: const BorderSide(color: AppColors.border),
              ),

              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),

                borderSide: const BorderSide(color: AppColors.border),
              ),

              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),

                borderSide: const BorderSide(color: AppColors.orange),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // SAVED RATING
  // =====================================

  Widget buildSavedRating() {
    final saved = ratingStatus?['myRating'];

    if (saved is! Map<String, dynamic>) {
      return const Text('Rating already submitted. Details unavailable.');
    }

    final score = saved['score'];

    final review = saved['reviewText']?.toString() ?? '';

    final rawTags = saved['feedbackTags'];

    final tags = rawTags is List
        ? rawTags.whereType<String>().toList()
        : <String>[];

    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(16),

        border: Border.all(color: AppColors.border),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Icon(
            Icons.check_circle_outline,

            color: AppColors.orange,

            size: 42,
          ),

          const SizedBox(height: 12),

          Text(
            reviewedUserName,

            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
          ),

          const SizedBox(height: 12),

          if (score is int && score >= 1 && score <= 5)
            Row(
              children: List.generate(5, (index) {
                return Icon(
                  index < score
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,

                  color: AppColors.orange,

                  size: 28,
                );
              }),
            ),

          const SizedBox(height: 8),

          Text(
            '$score / 5 stars',

            style: const TextStyle(
              color: AppColors.orange,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            'Rating saved for this completed booking.',

            style: TextStyle(color: AppColors.grey, fontSize: 13),
          ),

          if (tags.isNotEmpty) ...[
            const SizedBox(height: 16),

            const Text('Quick Feedback'),

            const SizedBox(height: 8),

            Wrap(
              spacing: 8,

              runSpacing: 8,

              children: tags.map((tag) {
                return Chip(label: Text(tag), backgroundColor: AppColors.cream);
              }).toList(),
            ),
          ],

          if (review.isNotEmpty) ...[
            const SizedBox(height: 16),

            const Text(
              'Your comment',

              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 6),

            Text(review),
          ],
        ],
      ),
    );
  }

  // =====================================
  // ERROR WIDGET
  // =====================================

  Widget buildError() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: Colors.red.shade50,

        borderRadius: BorderRadius.circular(10),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            errorMessage ?? '',

            style: const TextStyle(color: Colors.red, fontSize: 13),
          ),

          if (!sessionLost)
            TextButton(
              onPressed: isLoading || isSubmitting ? null : loadRatingStatus,

              child: const Text('Refresh Status'),
            ),
        ],
      ),
    );
  }

  // =====================================
  // CLOSE SHEET
  // =====================================

  void closeSheet() {
    if (isSubmitting) return;

    // Parent ko batana rating available hai ya nahi
    Navigator.pop(context, alreadyRated);
  }

  // =====================================
  // FOOTER BUTTONS
  // =====================================

  Widget buildButtons() {
    if (alreadyRated || !canRate || sessionLost) {
      return SizedBox(
        width: double.infinity,

        child: OutlinedButton(
          onPressed: isSubmitting ? null : closeSheet,

          child: Text(alreadyRated ? 'Close Rating' : 'Close'),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: isSubmitting ? null : closeSheet,

            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.black,

              minimumSize: const Size(0, 50),

              side: const BorderSide(color: AppColors.border),

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),

            child: const Text('Not Now'),
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          flex: 2,

          child: ElevatedButton(
            onPressed: canSubmit ? submitRating : null,

            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.orange,

              foregroundColor: Colors.white,

              minimumSize: const Size(0, 50),

              elevation: 0,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),

            child: isSubmitting
                ? const SizedBox(
                    height: 20,
                    width: 20,

                    child: CircularProgressIndicator(
                      strokeWidth: 2,

                      color: AppColors.orange,
                    ),
                  )
                : const Text('Submit Rating'),
          ),
        ),
      ],
    );
  }

  // =====================================
  // MAIN WIDGET
  // =====================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Saving ke waqt back button disable karo
      canPop: !isSubmitting,

      child: SafeArea(
        top: false,

        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),

          child: Container(
            padding: const EdgeInsets.all(20),

            decoration: const BoxDecoration(
              color: Color(0xFFF8F6F2),

              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),

            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,

                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  // Bottom sheet handle
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,

                      decoration: BoxDecoration(
                        color: AppColors.border,

                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    alreadyRated
                        ? 'Rating Submitted'
                        : 'Rate $reviewedUserName',

                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.black,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    alreadyRated
                        ? 'Your saved rating for this journey.'
                        : 'Share your experience.',

                    style: const TextStyle(color: AppColors.grey, fontSize: 13),
                  ),

                  const SizedBox(height: 20),

                  if (isLoading)
                    const Padding(
                      padding: EdgeInsets.all(35),

                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.orange,
                        ),
                      ),
                    )
                  else if (!sessionLost && ratingStatus != null) ...[
                    if (alreadyRated)
                      buildSavedRating()
                    else if (canRate)
                      buildRatingForm()
                    else
                      Text(
                        unavailableMessage,

                        style: const TextStyle(color: AppColors.grey),
                      ),
                  ],

                  if (errorMessage != null) ...[
                    const SizedBox(height: 12),

                    buildError(),
                  ],

                  const SizedBox(height: 20),

                  buildButtons(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // =====================================
  // RELEASE RESOURCES
  // =====================================

  @override
  void dispose() {
    commentController.dispose();

    api.close();

    super.dispose();
  }
}
