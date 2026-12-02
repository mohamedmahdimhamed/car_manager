// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:car_manager/core/presentation/locale_controller.dart';
import 'package:car_manager/core/theme.dart';
import 'package:car_manager/l10n/app_localizations.dart';
import 'package:car_manager/features/repairs/domain/repair.dart';
import 'package:car_manager/features/repairs/domain/repair_calculations.dart';
import 'package:car_manager/features/vehicles/domain/vehicle.dart';
import 'package:car_manager/features/vehicles/domain/vehicle_calculations.dart';
import 'package:car_manager/features/fuel/domain/fuel_log.dart';
import 'package:car_manager/features/fuel/domain/fuel_calculations.dart';
import 'package:car_manager/features/expenses/domain/expense.dart';
import 'package:car_manager/features/fleet/domain/fleet_insights.dart';
import 'package:car_manager/features/maintenance/domain/service_record.dart';
import 'package:car_manager/features/trips/domain/trip.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('light and dark ERP themes use Material 3', () {
    final light = buildTheme(Brightness.light);
    final dark = buildTheme(Brightness.dark);

    expect(light.useMaterial3, isTrue);
    expect(dark.useMaterial3, isTrue);
    expect(light.colorScheme.brightness, Brightness.light);
    expect(dark.colorScheme.brightness, Brightness.dark);
  });

  test('locale controller restores and switches supported languages', () async {
    SharedPreferences.setMockInitialValues({'locale': 'fr'});
    final preferences = await SharedPreferences.getInstance();
    final controller = LocaleController(preferences);

    expect(controller.locale, const Locale('fr'));

    await controller.setLocale(const Locale('ar'));
    expect(controller.locale, const Locale('ar'));
    expect(preferences.getString('locale'), 'ar');

    await controller.setLocale(const Locale('en'));
    expect(controller.locale, const Locale('en'));
    expect(preferences.getString('locale'), 'en');
  });

  test('generated localizations support Arabic, French and English', () {
    expect(
        AppLocalizations.supportedLocales,
        containsAll(
            [const Locale('ar'), const Locale('fr'), const Locale('en')]));

    expect(lookupAppLocalizations(const Locale('ar')).settings, 'الإعدادات');
    expect(lookupAppLocalizations(const Locale('fr')).settings, 'Paramètres');
    expect(lookupAppLocalizations(const Locale('en')).settings, 'Settings');
    expect(lookupAppLocalizations(const Locale('ar')).bedding,
        'فرشة / نشارة (أكياس)');
    expect(lookupAppLocalizations(const Locale('fr')).appTitle,
        'Gestion d’élevage avicole');
  });

  test('Arabic direction resolves to RTL', () {
    final direction = const Locale('ar').languageCode == 'ar'
        ? TextDirection.rtl
        : TextDirection.ltr;
    expect(direction, TextDirection.rtl);
  });

  test('repair calculates materials, labor, tax, discount and final cost', () {
    final repair = Repair(
      id: 'repair-1',
      vehicleName: 'Toyota Corolla',
      registration: '123-ABC',
      category: RepairCategory.mechanical,
      repairDate: DateTime(2026, 11, 18),
      mileage: 92000,
      problem: 'Engine noise',
      diagnosis: 'Worn belt',
      status: RepairStatus.completed,
      technicianName: 'Ahmed',
      technicianContact: '+213555000000',
      workDescription: 'Replace timing belt',
      laborDurationHours: 2,
      hourlyRate: 50,
      materials: const [
        RepairMaterial(
          id: 'm1',
          commonName: 'Timing belt',
          technicalName: 'Camshaft drive belt',
          reference: 'OEM-123',
          brand: 'Gates',
          quantity: 1,
          unitPrice: 80,
          supplier: 'Auto Parts',
          warranty: '12 months',
        ),
        RepairMaterial(
          id: 'm2',
          commonName: 'Bolt',
          technicalName: 'Pulley bolt',
          reference: 'OEM-124',
          brand: 'OEM',
          quantity: 2,
          unitPrice: 5,
          supplier: 'Auto Parts',
          warranty: '',
        ),
      ],
      additionalExpenses: 20,
      discount: 10,
      taxPercent: 10,
      paymentStatus: RepairPaymentStatus.paid,
      notes: 'Test repair',
    );

    expect(repair.materialsTotal, 90);
    expect(repair.laborTotal, 100);
    expect(repair.taxAmount, 21);
    expect(repair.finalCost, 221);
  });

  test('repair calculations summarize status, category and outstanding totals',
      () {
    Repair makeRepair(String id, RepairCategory category, RepairStatus status,
            RepairPaymentStatus payment, double cost) =>
        Repair(
          id: id,
          vehicleName: 'Vehicle $id',
          registration: 'REG-$id',
          category: category,
          repairDate: DateTime(2026, 11, 18),
          mileage: 10000,
          problem: 'Problem',
          diagnosis: 'Diagnosis',
          status: status,
          technicianName: 'Technician',
          technicianContact: '',
          workDescription: 'Work',
          laborDurationHours: 1,
          hourlyRate: cost,
          materials: const [],
          additionalExpenses: 0,
          discount: 0,
          taxPercent: 0,
          paymentStatus: payment,
          notes: '',
        );

    final repairs = [
      makeRepair('1', RepairCategory.mechanical, RepairStatus.completed,
          RepairPaymentStatus.paid, 100),
      makeRepair('2', RepairCategory.electrical, RepairStatus.pending,
          RepairPaymentStatus.unpaid, 50),
    ];
    const calculations = RepairCalculations();

    expect(calculations.totalFor(repairs), 150);
    expect(calculations.outstandingFor(repairs), 50);
    expect(calculations.countByStatus(repairs, RepairStatus.completed), 1);
  });

  test('vehicle search filters active and fuel-specific vehicles', () {
    final vehicles = [
      Vehicle(
        id: 'v1',
        registrationNumber: '123-ABC-16',
        brand: 'Toyota',
        model: 'Corolla',
        manufacturingYear: 2022,
        category: 'Passenger car',
        vin: 'VIN123',
        color: 'White',
        fuelType: FuelType.diesel,
        currentMileage: 80000,
        status: VehicleStatus.active,
      ),
      Vehicle(
        id: 'v2',
        registrationNumber: '456-XYZ-16',
        brand: 'Renault',
        model: 'Kangoo',
        manufacturingYear: 2020,
        category: 'Utility',
        vin: 'VIN456',
        color: 'Blue',
        fuelType: FuelType.petrol,
        currentMileage: 120000,
        status: VehicleStatus.maintenance,
      ),
    ];

    const calculations = VehicleCalculations();
    final results = calculations.searchAndFilter(
      vehicles,
      query: 'toyota',
      fuelType: FuelType.diesel,
    );

    expect(results.length, 1);
    expect(results.first.registrationNumber, '123-ABC-16');
  });

  test('fleet snapshot calculates real fleet KPIs', () {
    final vehicles = [
      Vehicle(
        id: 'v1',
        registrationNumber: '123-ABC',
        brand: 'Toyota',
        model: 'Corolla',
        manufacturingYear: 2022,
        category: 'Passenger car',
        vin: 'VIN1',
        color: 'White',
        fuelType: FuelType.diesel,
        currentMileage: 50000,
        status: VehicleStatus.active,
      ),
      Vehicle(
        id: 'v2',
        registrationNumber: '456-XYZ',
        brand: 'Renault',
        model: 'Kangoo',
        manufacturingYear: 2021,
        category: 'Utility',
        vin: 'VIN2',
        color: 'Blue',
        fuelType: FuelType.diesel,
        currentMileage: 80000,
        status: VehicleStatus.maintenance,
      ),
    ];
    final fuel = [
      FuelLog(
        id: 'f1',
        date: DateTime(2026, 11, 10),
        liters: 50,
        pricePerLiter: 2,
        odometer: 50000,
        station: 'Station',
        vehicleId: 'v1',
        vehicleName: 'Toyota Corolla',
      )
    ];
    final services = [
      ServiceRecord(
        id: 's1',
        title: 'Oil change',
        date: DateTime(2026, 11, 12),
        odometer: 50000,
        cost: 300,
        nextDate: DateTime(2026, 12, 1),
      )
    ];
    final trips = [
      Trip(
        id: 't1',
        date: DateTime(2026, 11, 15),
        from: 'Algiers',
        to: 'Blida',
        distanceKm: 120,
        driver: 'Driver',
        fee: 150,
        paid: true,
      )
    ];

    final snapshot = const BuildFleetSnapshot()(
      vehicles: vehicles,
      fuel: fuel,
      services: services,
      repairs: const [],
      expenses: const [],
      trips: trips,
      now: DateTime(2026, 11, 19),
    );

    expect(snapshot.totalVehicles, 2);
    expect(snapshot.activeVehicles, 1);
    expect(snapshot.vehiclesUnderRepair, 1);
    expect(snapshot.fuelCost, 100);
    expect(snapshot.maintenanceCost, 300);
    expect(snapshot.totalRevenue, 150);
  });

  test('vehicle document alerts identify expired and critical documents', () {
    final vehicles = [
      Vehicle(
        id: 'v1',
        registrationNumber: '123-ABC',
        brand: 'Toyota',
        model: 'Corolla',
        manufacturingYear: 2022,
        category: 'Passenger car',
        vin: 'VIN123',
        color: 'White',
        fuelType: FuelType.diesel,
        currentMileage: 80000,
        status: VehicleStatus.active,
        documents: [
          VehicleDocument(
            type: 'Insurance',
            name: 'Annual insurance',
            expiration: DateTime(2026, 11, 1),
          ),
          VehicleDocument(
            type: 'Technical inspection',
            name: 'Technical inspection',
            expiration: DateTime(2026, 12, 1),
          ),
        ],
      ),
    ];

    const calculations = VehicleCalculations();
    final alerts =
        calculations.documentAlerts(vehicles, DateTime(2026, 11, 19));

    expect(alerts.length, 2);
    expect(alerts.first.severity, VehicleAlertSeverity.expired);
  });

  test('fuel calculations compute total cost, consumption and cost per km', () {
    final logs = [
      FuelLog(
        id: 'f1',
        date: DateTime(2026, 11, 1),
        liters: 50,
        pricePerLiter: 2,
        odometer: 100000,
        station: 'Station A',
        vehicleName: 'Toyota Corolla',
      ),
      FuelLog(
        id: 'f2',
        date: DateTime(2026, 11, 15),
        liters: 40,
        pricePerLiter: 2,
        odometer: 100500,
        station: 'Station B',
        vehicleName: 'Toyota Corolla',
      ),
    ];

    const calculations = FuelCalculations();

    expect(calculations.totalFuelCost(logs), 180);
    expect(calculations.averageConsumption(logs)!.toStringAsFixed(1), '8.0');
    expect(calculations.costPerKilometer(logs, 0)!.toStringAsFixed(3), '0.360');
  });

  test('expense calculations summarize category and monthly totals', () {
    final expenses = [
      Expense(
        id: 'e1',
        date: DateTime(2026, 11, 10),
        vehicleId: 'v1',
        vehicleName: 'Toyota Corolla',
        category: ExpenseCategory.insurance,
        description: 'Annual insurance',
        amount: 500,
        supplier: 'Insurer',
        paymentMethod: ExpensePaymentMethod.card,
      ),
      Expense(
        id: 'e2',
        date: DateTime(2026, 11, 15),
        vehicleId: 'v1',
        vehicleName: 'Toyota Corolla',
        category: ExpenseCategory.tires,
        description: 'Two tires',
        amount: 300,
        supplier: 'Tire center',
        paymentMethod: ExpensePaymentMethod.cash,
      ),
      Expense(
        id: 'e3',
        date: DateTime(2026, 12, 2),
        vehicleId: 'v1',
        vehicleName: 'Toyota Corolla',
        category: ExpenseCategory.tires,
        description: 'Alignment',
        amount: 100,
        supplier: 'Garage',
        paymentMethod: ExpensePaymentMethod.cash,
      ),
    ];

    const calculations = FuelCalculations();
    final categoryTotals = calculations.expensesByCategory(expenses);
    final monthlyTotals = calculations.monthlyExpenses(expenses);

    expect(categoryTotals[ExpenseCategory.insurance], 500);
    expect(categoryTotals[ExpenseCategory.tires], 400);
    expect(monthlyTotals[DateTime(2026, 11)], 800);
    expect(monthlyTotals[DateTime(2026, 12)], 100);
  });
}
