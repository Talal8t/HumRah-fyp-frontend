enum DepartureMode { leaveNow, scheduleLater }

enum RideVisibility { public, group }

enum ConversationPreference { noPreference, quietRide, happyToChat }

class RideDetailsConfiguration {
  final DepartureMode departureMode;

  // Leave Now mein null rahega.
  // Actual start time backend publish/start
  // event ke mutabiq set karega.
  final DateTime? scheduledDeparture;

  // Complete journey cost, per seat nahi.
  final double journeyCostPkr;

  final RideVisibility visibility;

  // Group visibility mein selected group ID
  final String? groupId;

  final ConversationPreference conversation;

  final bool noSmoking;
  final String riderNote;

  const RideDetailsConfiguration({
    required this.departureMode,
    this.scheduledDeparture,
    required this.journeyCostPkr,
    required this.visibility,
    this.groupId,
    required this.conversation,
    required this.noSmoking,
    required this.riderNote,
  });

  // Data complete aur valid hai ya nahi?
  bool get isValid {
    if (!journeyCostPkr.isFinite || journeyCostPkr <= 0) {
      return false;
    }

    if (riderNote.length > 200) {
      return false;
    }

    if (visibility == RideVisibility.group &&
        (groupId == null || groupId!.isEmpty)) {
      return false;
    }

    if (departureMode == DepartureMode.scheduleLater) {
      return scheduledDeparture != null &&
          scheduledDeparture!.isAfter(DateTime.now());
    }

    return true;
  }
}
