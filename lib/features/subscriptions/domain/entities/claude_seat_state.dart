enum ClaudeSeatState {
  none,
  requested,
  active,
  paymentFailed,
  cancelling,
  cancelled;

  bool get canRequest => this == none || this == cancelled;
  bool get hasSeat =>
      this == active || this == paymentFailed || this == cancelling;
}
