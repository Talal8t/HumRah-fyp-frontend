// Group schedule ki selected occurrence ka data aglay screens tak bhejo.
// Personal ride mein yeh object null hoga.
class GroupRidePlan {
  final int groupId;
  final int scheduleId;
  final String groupName;
  final DateTime departureUtc;

  const GroupRidePlan({
    required this.groupId,
    required this.scheduleId,
    required this.groupName,
    required this.departureUtc,
  });
}
