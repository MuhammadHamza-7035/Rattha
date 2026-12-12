/// Local user preferences owned by the Settings feature.
///
/// P09 only needs the two study-related values. The full Settings screen
/// (P12) will grow this contract; the data implementation here is a small
/// stub backed by `shared_preferences`.
abstract interface class SettingsRepository {
  /// Whether rating a card should trigger a haptic tap. Defaults to `true`.
  Future<bool> isHapticsEnabled();

  Future<void> setHapticsEnabled(bool enabled);

  /// Index into the three study card text sizes (0 = normal, 1 = large,
  /// 2 = extra large).
  Future<int> cardTextSizeIndex();

  Future<void> setCardTextSizeIndex(int index);

  /// Cards required per local day to hit the daily goal. Defaults to `20`.
  Future<int> dailyGoal();

  Future<void> setDailyGoal(int cards);
}
