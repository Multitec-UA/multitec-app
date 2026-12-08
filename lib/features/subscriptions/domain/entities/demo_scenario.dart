/// Which person the demo data pretends to be, so every state of the
/// subscription screens can be shown.
enum DemoScenario {
  active,
  expiring,
  expired,
  pendingApproval,
  noAutoRenew,
  feePaymentFailed,
  seatPaymentFailed,
  programmeFull,
  applicationRejected,
  applicationRefunded,
  notMember,
  junta;

  static DemoScenario fromName(String? name) => DemoScenario.values.firstWhere(
    (s) => s.name == name,
    orElse: () => DemoScenario.active,
  );
}
