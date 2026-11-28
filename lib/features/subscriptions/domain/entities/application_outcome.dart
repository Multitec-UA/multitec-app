/// Where a visitor's application to join stands.
enum ApplicationOutcome {
  /// Paid, waiting for the board (up to 48 h).
  pending,
  approved,
  rejected,

  /// Rejected and the payment went back to the card.
  refunded,
}
