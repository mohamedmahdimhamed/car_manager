import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../features/clients/data/client_repository.dart';
import '../features/clients/domain/client.dart';
import '../features/drivers/data/driver_repository.dart';
import '../features/drivers/domain/driver.dart';
import '../features/fuel/data/fuel_repository.dart';
import '../features/fuel/domain/fuel_log.dart';
import '../features/maintenance/data/service_repository.dart';
import '../features/maintenance/domain/service_record.dart';
import '../features/notifications/data/local_notification_scheduler.dart';
import '../features/notifications/domain/reminders.dart';
import '../features/trips/data/trip_repository.dart';
import '../features/trips/domain/trip.dart';
import '../features/repairs/data/repair_repository.dart';
import '../features/repairs/domain/repair.dart';
import '../features/vehicles/data/vehicle_repository.dart';
import '../features/vehicles/domain/vehicle.dart';
import '../features/expenses/data/expense_repository.dart';
import '../features/expenses/domain/expense.dart';
import '../features/poultry/data/poultry_repositories.dart';
import '../features/poultry/domain/poultry_records.dart';
import 'domain/crud.dart';
import 'presentation/crud_controller.dart';
import 'presentation/theme_controller.dart';
import 'presentation/locale_controller.dart';

class AppDeps {
  AppDeps._(
      this.fuel,
      this.trips,
      this.service,
      this.drivers,
      this.clients,
      this.repairs,
      this.vehicles,
      this.expenses,
      this.poultryBatches,
      this.poultryCosts,
      this.poultrySales,
      this.poultryMortalities,
      this.theme,
      this.locale,
      this._scheduler);

  final CrudController<FuelLog> fuel;
  final CrudController<Trip> trips;
  final CrudController<ServiceRecord> service;
  final CrudController<Driver> drivers;
  final CrudController<Client> clients;
  final CrudController<Repair> repairs;
  final CrudController<Vehicle> vehicles;
  final CrudController<Expense> expenses;
  final CrudController<PoultryBatch> poultryBatches;
  final CrudController<PoultryCost> poultryCosts;
  final CrudController<PoultrySale> poultrySales;
  final CrudController<PoultryMortality> poultryMortalities;
  final ThemeController theme;
  final LocaleController locale;
  final ReminderScheduler _scheduler;

  /// Re-plans every phone notification from the current data.
  Future<void> syncReminders() => _scheduler.sync(BuildReminders()(
        trips: trips.items,
        service: service.items,
        drivers: drivers.items,
        clients: clients.items,
      ));

  static Future<AppDeps> init() async {
    final p = await SharedPreferences.getInstance();
    final scheduler = LocalNotificationScheduler();
    try {
      await scheduler.init();
    } catch (e) {
      debugPrint('Notifications unavailable: $e');
    }
    CrudController<T> make<T extends Entity>(CrudRepository<T> r) =>
        CrudController<T>(GetAll<T>(r), SaveItem<T>(r), DeleteItem<T>(r))
          ..load();
    return AppDeps._(
      make(FuelRepository(p)),
      make(TripRepository(p)),
      make(ServiceRepository(p)),
      make(DriverRepository(p)),
      make(ClientRepository(p)),
      make(RepairRepository(p)),
      make(VehicleRepository(p)),
      make(ExpenseRepository(p)),
      make(PoultryBatchRepository(p)),
      make(PoultryCostRepository(p)),
      make(PoultrySaleRepository(p)),
      make(PoultryMortalityRepository(p)),
      ThemeController(p),
      LocaleController(p),
      scheduler,
    );
  }
}
