/// An application waiting for the board. First name only.
class PendingApproval {
  const PendingApproval({
    required this.id,
    required this.firstName,
    required this.paidHoursAgo,
    required this.hoursLeft,
  });

  final String id;
  final String firstName;
  final int paidHoursAgo;

  /// Of the 48 h the board has.
  final int hoursLeft;
}

/// A house service and whether it is fine.
class ServiceHealth {
  const ServiceHealth({required this.name, required this.ok});

  final String name;
  final bool ok;
}
