// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Poultry Manager';

  @override
  String get batches => 'Flock cycles';

  @override
  String get poultryCosts => 'Farm costs';

  @override
  String get poultrySales => 'Sales & clients';

  @override
  String get mortality => 'Mortality';

  @override
  String get activeBatches => 'Active cycles';

  @override
  String get birdsRemaining => 'Birds remaining';

  @override
  String get totalCosts => 'Total costs';

  @override
  String get totalRevenue => 'Sales revenue';

  @override
  String get outstandingPayments => 'Outstanding';

  @override
  String get currentCycles => 'Current cycles';

  @override
  String get noBatches => 'No flock cycles yet';

  @override
  String get newBatch => 'New flock cycle';

  @override
  String get editBatch => 'Edit flock cycle';

  @override
  String get batchName => 'Cycle name';

  @override
  String get chicksCount => 'Day-old chicks';

  @override
  String get startDate => 'Arrival date';

  @override
  String get cycleWindow => 'Target cycle: 38–70 days';

  @override
  String get endDate => 'Cycle end date (optional)';

  @override
  String cycleCompleted(Object days) {
    return 'Completed in $days days';
  }

  @override
  String get noActiveBatches => 'No active flock cycles';

  @override
  String get cycleDurationInvalid => 'A flock cycle must last between 38 and 70 days';

  @override
  String cycleDay(Object day) {
    return 'Day $day';
  }

  @override
  String get saleWindowOpen => 'Ready for sale';

  @override
  String daysUntilEligible(Object days) {
    return '$days days until sale window';
  }

  @override
  String get cycleOverdue => 'Past the 70-day limit';

  @override
  String get batch => 'Flock cycle';

  @override
  String get allBatches => 'All cycles';

  @override
  String get noCosts => 'No farm costs recorded';

  @override
  String get newCost => 'Add farm cost';

  @override
  String get editCost => 'Edit farm cost';

  @override
  String get costType => 'Cost category';

  @override
  String get costName => 'Product or medicine name';

  @override
  String get quantity => 'Quantity (bags, tanks, bottles)';

  @override
  String get unitPrice => 'Price per unit';

  @override
  String get disease => 'Disease or reason';

  @override
  String get feed => 'Feed (bags)';

  @override
  String get water => 'Water (cisterns)';

  @override
  String get gas => 'Gas (bottles)';

  @override
  String get medicine => 'Medicine';

  @override
  String get bedding => 'Bedding (bags)';

  @override
  String get noSales => 'No sales recorded';

  @override
  String get newSale => 'Record sale';

  @override
  String get editSale => 'Edit sale';

  @override
  String get weightKg => 'Weight (kg)';

  @override
  String get pricePerKg => 'Price per kg';

  @override
  String get saleTotal => 'Sale total';

  @override
  String get noMortalities => 'No mortality recorded';

  @override
  String get newMortality => 'Record mortality';

  @override
  String get editMortality => 'Edit mortality';

  @override
  String get deathCount => 'Number of deaths';

  @override
  String get deathCountTooHigh => 'Deaths cannot exceed the number of chicks in this cycle';

  @override
  String get positiveNumber => 'Enter a number greater than zero';

  @override
  String get futureStartDate => 'Arrival date cannot be in the future';

  @override
  String get remainingBirds => 'Birds left';

  @override
  String get overview => 'Overview';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get fuel => 'Fuel';

  @override
  String get trips => 'Trips';

  @override
  String get service => 'Service';

  @override
  String get repairs => 'Repairs';

  @override
  String get vehicles => 'Vehicles';

  @override
  String get expenses => 'Expenses';

  @override
  String get drivers => 'Drivers';

  @override
  String get settings => 'Settings';

  @override
  String get theme => 'Theme';

  @override
  String get language => 'Language';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get english => 'English';

  @override
  String get french => 'Français';

  @override
  String get arabic => 'Arabe';

  @override
  String get add => 'Add';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get undo => 'Undo';

  @override
  String get tryAgain => 'Try again';

  @override
  String get deleted => 'Deleted';

  @override
  String get addedSuccessfully => 'Added successfully';

  @override
  String get changesSaved => 'Changes saved';

  @override
  String get deleteEntryTitle => 'Delete this entry?';

  @override
  String get deleteEntryMessage => 'This action can be undone immediately after deletion.';

  @override
  String get requiredField => 'Required';

  @override
  String get invalidNumber => 'Invalid number';

  @override
  String optionalField(Object field) {
    return '$field (optional)';
  }

  @override
  String get loadingRecords => 'Loading records';

  @override
  String get addRecordAction => 'Add record';

  @override
  String get addRecordMessage => 'Add a record to start building this section.';

  @override
  String get somethingWentWrong => 'Something went wrong';

  @override
  String get errorMessage => 'Please check the data and try again.';

  @override
  String get clients => 'Clients';

  @override
  String get customers => 'Customers';

  @override
  String get allClients => 'All clients';

  @override
  String get filterByClient => 'Filter trips by client';

  @override
  String get noTripsForSelectedClient => 'No trips found for this client.';

  @override
  String get noClients => 'No clients yet';

  @override
  String get newClient => 'New client';

  @override
  String get editClient => 'Edit client';

  @override
  String get clientName => 'Client name';

  @override
  String get phone => 'Phone';

  @override
  String unpaidAmount(Object amount) {
    return '$amount unpaid';
  }

  @override
  String get notes => 'Notes';

  @override
  String get clientNotFound => 'Client not found';

  @override
  String get noTripsForClient => 'No trips for this client yet.';

  @override
  String get tripsByMonth => 'Trips by month';

  @override
  String get recentTrips => 'Recent trips';

  @override
  String get revenueByMonth => 'Revenue by month';

  @override
  String get distanceByMonth => 'Distance by month';

  @override
  String kilometers(Object value) {
    return '$value km';
  }

  @override
  String tripCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trips',
      one: '1 trip',
      zero: 'No trips',
    );
    return '$_temp0';
  }

  @override
  String get noDrivers => 'No drivers added';

  @override
  String get newDriver => 'New driver';

  @override
  String get editDriver => 'Edit driver';

  @override
  String get fullName => 'Full name';

  @override
  String get licenseNumber => 'License number';

  @override
  String get licenseExpiry => 'License expiry';

  @override
  String get license => 'License';

  @override
  String get expires => 'expires';

  @override
  String get noFillUps => 'No fill-ups yet';

  @override
  String get newFillUp => 'New fill-up';

  @override
  String get editFillUp => 'Edit fill-up';

  @override
  String get date => 'Date';

  @override
  String get liters => 'Liters';

  @override
  String get pricePerLiter => 'Price per liter';

  @override
  String get odometerKm => 'Odometer (km)';

  @override
  String get station => 'Station';

  @override
  String get fillUp => 'Fill-up';

  @override
  String get noServiceRecords => 'No service records';

  @override
  String get newService => 'New service';

  @override
  String get editService => 'Edit service';

  @override
  String get serviceTitle => 'Service (oil change, tires…)';

  @override
  String get cost => 'Cost';

  @override
  String get nextDueDate => 'Next due date';

  @override
  String get next => 'Next';

  @override
  String get noTrips => 'No trips recorded';

  @override
  String get newTrip => 'New trip';

  @override
  String get editTrip => 'Edit trip';

  @override
  String get from => 'From';

  @override
  String get to => 'To';

  @override
  String get distanceKm => 'Distance (km)';

  @override
  String get calculateDistanceOnMap => 'Calculate road distance on map';

  @override
  String get startingPoint => 'Start';

  @override
  String get destinationPoint => 'Destination';

  @override
  String get searchPlace => 'Search place or address';

  @override
  String get search => 'Search';

  @override
  String get mapPickerHint => 'Search for a place or tap the map to set the selected point.';

  @override
  String get noPlacesFound => 'No places found. Try a different search.';

  @override
  String get selectBothPoints => 'Choose both a start and destination first.';

  @override
  String get calculateRoadDistance => 'Calculate road distance';

  @override
  String get calculatingRoute => 'Calculating route…';

  @override
  String get useRouteDistance => 'Use this distance';

  @override
  String calculatedRoadDistance(Object distance) {
    return '$distance km road distance';
  }

  @override
  String get mapServiceUnavailable => 'Map services are unavailable. Check your internet connection and try again.';

  @override
  String get feeBilled => 'Fee billed';

  @override
  String get payment => 'Payment';

  @override
  String get driver => 'Driver';

  @override
  String get noClient => 'No client';

  @override
  String get unpaid => 'Unpaid';

  @override
  String get paid => 'Paid';

  @override
  String get markedPaid => 'Marked as paid';

  @override
  String get markedUnpaid => 'Marked as unpaid';

  @override
  String get myCar => 'My Car';

  @override
  String get whatNeedsAttention => 'What needs your attention';

  @override
  String get keyNumbers => 'Key numbers';

  @override
  String get spendingLastSixMonths => 'Spending, last 6 months';

  @override
  String get tripsByClient => 'Trips by client';

  @override
  String get distanceByDriver => 'Distance by driver';

  @override
  String currentMonthSpending(Object month) {
    return '$month spending';
  }

  @override
  String vsLastMonth(Object percent) {
    return '$percent% vs last month';
  }

  @override
  String dieselAndService(Object diesel, Object service) {
    return 'Diesel $diesel · Service $service';
  }

  @override
  String revenueAndNet(Object net, Object revenue) {
    return 'Revenue $revenue · Net $net';
  }

  @override
  String toCollect(Object amount, Object count) {
    return 'To collect $amount · $count unpaid trip(s)';
  }

  @override
  String get costPerKm => 'Cost per km';

  @override
  String get consumption => 'Consumption';

  @override
  String get averageDieselPrice => 'Average diesel price';

  @override
  String get distance => 'Distance';

  @override
  String get tracked => 'tracked';

  @override
  String get perLiter => 'per liter';

  @override
  String get per100Km => 'per 100 km';

  @override
  String lastTank(Object value) {
    return 'last tank $value';
  }

  @override
  String get recentClient => 'Recent client';

  @override
  String get noClientLabel => 'No client';

  @override
  String get estProfit => 'Est. profit';

  @override
  String get needsFeeFuelData => 'needs fee + fuel data';

  @override
  String get addFeesOnTrips => 'add fees on trips';

  @override
  String get allCollected => 'all collected';

  @override
  String profitMargin(Object percent) {
    return 'margin $percent%';
  }

  @override
  String get revenue => 'Revenue';

  @override
  String get tripLabel => 'Trips';

  @override
  String average(Object value) {
    return 'avg $value km';
  }

  @override
  String get month => 'Month';

  @override
  String get spending => 'Spending';

  @override
  String get unpaidTripsToCollect => 'Unpaid trips to collect';

  @override
  String unpaidTripsBody(Object amount, Object count) {
    return '$count trip(s) unpaid, $amount in total';
  }

  @override
  String get serviceDueSoon => 'Service due soon';

  @override
  String serviceDueBody(Object date, Object service) {
    return '$service is due on $date';
  }

  @override
  String get licenseExpiring => 'License expiring';

  @override
  String licenseExpiringBody(Object date, Object driver) {
    return '$driver’s license expires on $date';
  }
}
