enum ClaudeSeatState {
  none,
  requested,
  active,
  cancelling,
  cancelled;

  bool get canRequest => this == none || this == cancelled;
  bool get hasSeat => this == active || this == cancelling;
}
