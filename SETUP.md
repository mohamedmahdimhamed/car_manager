# Configuration and local data

- The application uses the Flutter localization files in `lib/l10n/` for
  Arabic, French and English. Arabic automatically uses a right-to-left layout.
- Poultry records are stored on the device with `shared_preferences`; there is
  currently no account, cloud synchronization or automatic backup.
- Flock age starts at day 1 on the arrival date. A cycle can only be closed
  between days 38 and 70; unclosed cycles older than day 70 are flagged.

Run `flutter pub get`, then `flutter run`. Verify changes with `flutter analyze`
and `flutter test`.
