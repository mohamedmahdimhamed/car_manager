import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:car_manager/features/poultry/data/poultry_repositories.dart';
import 'package:car_manager/features/poultry/domain/poultry_records.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('flock cycle counts the arrival date as day one and marks sale window',
      () {
    final today = DateTime.now();
    final dateOnlyToday = DateTime(today.year, today.month, today.day);

    PoultryBatch startingOn(DateTime date) => PoultryBatch(
          id: 'batch',
          name: 'Spring flock',
          startDate: date,
          initialBirds: 100,
        );

    final day37 = startingOn(dateOnlyToday.subtract(const Duration(days: 36)));
    final day38 = startingOn(dateOnlyToday.subtract(const Duration(days: 37)));
    final day70 = startingOn(dateOnlyToday.subtract(const Duration(days: 69)));
    final day71 = startingOn(dateOnlyToday.subtract(const Duration(days: 70)));
    final completed37 = PoultryBatch(
      id: 'completed-37',
      name: 'Too short',
      startDate: dateOnlyToday.subtract(const Duration(days: 36)),
      initialBirds: 50,
      closedAt: dateOnlyToday,
    );
    final completed38 = PoultryBatch(
      id: 'completed-38',
      name: 'Valid',
      startDate: dateOnlyToday.subtract(const Duration(days: 37)),
      initialBirds: 50,
      closedAt: dateOnlyToday,
    );
    final completed70 = PoultryBatch(
      id: 'completed-70',
      name: 'Valid',
      startDate: dateOnlyToday.subtract(const Duration(days: 69)),
      initialBirds: 50,
      closedAt: dateOnlyToday,
    );
    final completed71 = PoultryBatch(
      id: 'completed-71',
      name: 'Too long',
      startDate: dateOnlyToday.subtract(const Duration(days: 70)),
      initialBirds: 50,
      closedAt: dateOnlyToday,
    );

    expect(day37.ageInDays, 37);
    expect(day37.isInSaleWindow, isFalse);
    expect(day38.isInSaleWindow, isTrue);
    expect(day70.isInSaleWindow, isTrue);
    expect(day71.isOverdue, isTrue);
    expect(completed37.hasValidCycleDuration, isFalse);
    expect(completed38.hasValidCycleDuration, isTrue);
    expect(completed70.hasValidCycleDuration, isTrue);
    expect(completed71.hasValidCycleDuration, isFalse);
  });

  test('poultry records persist locally and calculate line totals', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    final batch = PoultryBatch(
      id: 'b1',
      name: 'Flock 1',
      startDate: DateTime(2026, 11, 1),
      initialBirds: 120,
      closedAt: DateTime(2026, 12, 8),
    );
    final cost = PoultryCost(
      id: 'c1',
      date: DateTime(2026, 11, 2),
      type: PoultryCostType.feed,
      quantity: 5,
      unitPrice: 42,
      batchId: batch.id,
      name: 'Starter feed',
    );
    final sale = PoultrySale(
      id: 's1',
      date: DateTime(2026, 12, 10),
      clientName: 'Amina',
      phone: '0550000000',
      weightKg: 12.5,
      pricePerKg: 450,
      paid: false,
      batchId: batch.id,
    );
    final mortality = PoultryMortality(
      id: 'm1',
      date: DateTime(2026, 11, 3),
      batchId: batch.id,
      count: 2,
    );

    await PoultryBatchRepository(preferences).save(batch);
    await PoultryCostRepository(preferences).save(cost);
    await PoultrySaleRepository(preferences).save(sale);
    await PoultryMortalityRepository(preferences).save(mortality);

    expect(cost.total, 210);
    expect(sale.total, 5625);
    final restoredBatch =
        (await PoultryBatchRepository(preferences).getAll()).single;
    expect(restoredBatch.name, batch.name);
    expect(restoredBatch.closedAt, batch.closedAt);
    expect((await PoultryCostRepository(preferences).getAll()).single.type,
        PoultryCostType.feed);
    final restoredSale =
        (await PoultrySaleRepository(preferences).getAll()).single;
    expect(restoredSale.clientName, 'Amina');
    expect(restoredSale.paid, isFalse);
    expect(
        (await PoultryMortalityRepository(preferences).getAll()).single.count,
        2);
  });
}
