# Poultry Manager

Flutter application for managing broiler flock cycles. The interface supports
Arabic (right-to-left), French and English.

## Features

- Track each flock from day-old chicks; the sale window is 38–70 days, and a
  cycle cannot be closed outside that duration. The dashboard shows current
  age and flags overdue cycles.
- Record feed, water, gas, medicine and bedding costs with quantity and unit
  price. Medicine records include a name and disease/reason.
- Record sales by client, phone number, weight and price per kilogram, with
  paid/unpaid status.
- Record mortality against a flock; cumulative deaths cannot exceed the
  starting chick count.
- Review remaining birds, total costs, sales revenue and outstanding payments.

“Menuiserie” was interpreted as bedding/wood shavings (litière) because the
requested quantity was in sacks.

## Run

```shell
flutter pub get
flutter run
```

Records are stored locally on the device using `shared_preferences`; this
version does not synchronize data between devices.

## Validate

```shell
flutter analyze
flutter test
```
