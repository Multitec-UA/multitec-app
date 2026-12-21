abstract final class DbStores {
  /// Events an older version of the app let the member join. Nothing writes
  /// it any more; the sign out still clears what is left on the device.
  static const joinedScheduleItems = 'joined_schedule_items';

  /// Every store with member data, cleared on sign out.
  static const all = [joinedScheduleItems];
}
