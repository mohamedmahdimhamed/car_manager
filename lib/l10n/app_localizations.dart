import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Poultry Manager'**
  String get appTitle;

  /// No description provided for @batches.
  ///
  /// In en, this message translates to:
  /// **'Flock cycles'**
  String get batches;

  /// No description provided for @poultryCosts.
  ///
  /// In en, this message translates to:
  /// **'Farm costs'**
  String get poultryCosts;

  /// No description provided for @poultrySales.
  ///
  /// In en, this message translates to:
  /// **'Sales & clients'**
  String get poultrySales;

  /// No description provided for @mortality.
  ///
  /// In en, this message translates to:
  /// **'Mortality'**
  String get mortality;

  /// No description provided for @activeBatches.
  ///
  /// In en, this message translates to:
  /// **'Active cycles'**
  String get activeBatches;

  /// No description provided for @birdsRemaining.
  ///
  /// In en, this message translates to:
  /// **'Birds remaining'**
  String get birdsRemaining;

  /// No description provided for @totalCosts.
  ///
  /// In en, this message translates to:
  /// **'Total costs'**
  String get totalCosts;

  /// No description provided for @totalRevenue.
  ///
  /// In en, this message translates to:
  /// **'Sales revenue'**
  String get totalRevenue;

  /// No description provided for @outstandingPayments.
  ///
  /// In en, this message translates to:
  /// **'Outstanding'**
  String get outstandingPayments;

  /// No description provided for @currentCycles.
  ///
  /// In en, this message translates to:
  /// **'Current cycles'**
  String get currentCycles;

  /// No description provided for @noBatches.
  ///
  /// In en, this message translates to:
  /// **'No flock cycles yet'**
  String get noBatches;

  /// No description provided for @newBatch.
  ///
  /// In en, this message translates to:
  /// **'New flock cycle'**
  String get newBatch;

  /// No description provided for @editBatch.
  ///
  /// In en, this message translates to:
  /// **'Edit flock cycle'**
  String get editBatch;

  /// No description provided for @batchName.
  ///
  /// In en, this message translates to:
  /// **'Cycle name'**
  String get batchName;

  /// No description provided for @chicksCount.
  ///
  /// In en, this message translates to:
  /// **'Day-old chicks'**
  String get chicksCount;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Arrival date'**
  String get startDate;

  /// No description provided for @cycleWindow.
  ///
  /// In en, this message translates to:
  /// **'Target cycle: 38–70 days'**
  String get cycleWindow;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'Cycle end date (optional)'**
  String get endDate;

  /// No description provided for @cycleCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed in {days} days'**
  String cycleCompleted(Object days);

  /// No description provided for @noActiveBatches.
  ///
  /// In en, this message translates to:
  /// **'No active flock cycles'**
  String get noActiveBatches;

  /// No description provided for @cycleDurationInvalid.
  ///
  /// In en, this message translates to:
  /// **'A flock cycle must last between 38 and 70 days'**
  String get cycleDurationInvalid;

  /// No description provided for @cycleDay.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String cycleDay(Object day);

  /// No description provided for @saleWindowOpen.
  ///
  /// In en, this message translates to:
  /// **'Ready for sale'**
  String get saleWindowOpen;

  /// No description provided for @daysUntilEligible.
  ///
  /// In en, this message translates to:
  /// **'{days} days until sale window'**
  String daysUntilEligible(Object days);

  /// No description provided for @cycleOverdue.
  ///
  /// In en, this message translates to:
  /// **'Past the 70-day limit'**
  String get cycleOverdue;

  /// No description provided for @batch.
  ///
  /// In en, this message translates to:
  /// **'Flock cycle'**
  String get batch;

  /// No description provided for @allBatches.
  ///
  /// In en, this message translates to:
  /// **'All cycles'**
  String get allBatches;

  /// No description provided for @noCosts.
  ///
  /// In en, this message translates to:
  /// **'No farm costs recorded'**
  String get noCosts;

  /// No description provided for @newCost.
  ///
  /// In en, this message translates to:
  /// **'Add farm cost'**
  String get newCost;

  /// No description provided for @editCost.
  ///
  /// In en, this message translates to:
  /// **'Edit farm cost'**
  String get editCost;

  /// No description provided for @costType.
  ///
  /// In en, this message translates to:
  /// **'Cost category'**
  String get costType;

  /// No description provided for @costName.
  ///
  /// In en, this message translates to:
  /// **'Product or medicine name'**
  String get costName;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity (bags, tanks, bottles)'**
  String get quantity;

  /// No description provided for @unitPrice.
  ///
  /// In en, this message translates to:
  /// **'Price per unit'**
  String get unitPrice;

  /// No description provided for @disease.
  ///
  /// In en, this message translates to:
  /// **'Disease or reason'**
  String get disease;

  /// No description provided for @feed.
  ///
  /// In en, this message translates to:
  /// **'Feed (bags)'**
  String get feed;

  /// No description provided for @water.
  ///
  /// In en, this message translates to:
  /// **'Water (cisterns)'**
  String get water;

  /// No description provided for @gas.
  ///
  /// In en, this message translates to:
  /// **'Gas (bottles)'**
  String get gas;

  /// No description provided for @medicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get medicine;

  /// No description provided for @bedding.
  ///
  /// In en, this message translates to:
  /// **'Bedding (bags)'**
  String get bedding;

  /// No description provided for @noSales.
  ///
  /// In en, this message translates to:
  /// **'No sales recorded'**
  String get noSales;

  /// No description provided for @newSale.
  ///
  /// In en, this message translates to:
  /// **'Record sale'**
  String get newSale;

  /// No description provided for @editSale.
  ///
  /// In en, this message translates to:
  /// **'Edit sale'**
  String get editSale;

  /// No description provided for @weightKg.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get weightKg;

  /// No description provided for @pricePerKg.
  ///
  /// In en, this message translates to:
  /// **'Price per kg'**
  String get pricePerKg;

  /// No description provided for @saleTotal.
  ///
  /// In en, this message translates to:
  /// **'Sale total'**
  String get saleTotal;

  /// No description provided for @noMortalities.
  ///
  /// In en, this message translates to:
  /// **'No mortality recorded'**
  String get noMortalities;

  /// No description provided for @newMortality.
  ///
  /// In en, this message translates to:
  /// **'Record mortality'**
  String get newMortality;

  /// No description provided for @editMortality.
  ///
  /// In en, this message translates to:
  /// **'Edit mortality'**
  String get editMortality;

  /// No description provided for @deathCount.
  ///
  /// In en, this message translates to:
  /// **'Number of deaths'**
  String get deathCount;

  /// No description provided for @deathCountTooHigh.
  ///
  /// In en, this message translates to:
  /// **'Deaths cannot exceed the number of chicks in this cycle'**
  String get deathCountTooHigh;

  /// No description provided for @positiveNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a number greater than zero'**
  String get positiveNumber;

  /// No description provided for @futureStartDate.
  ///
  /// In en, this message translates to:
  /// **'Arrival date cannot be in the future'**
  String get futureStartDate;

  /// No description provided for @remainingBirds.
  ///
  /// In en, this message translates to:
  /// **'Birds left'**
  String get remainingBirds;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @fuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get fuel;

  /// No description provided for @trips.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get trips;

  /// No description provided for @service.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get service;

  /// No description provided for @repairs.
  ///
  /// In en, this message translates to:
  /// **'Repairs'**
  String get repairs;

  /// No description provided for @vehicles.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get vehicles;

  /// No description provided for @expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenses;

  /// No description provided for @drivers.
  ///
  /// In en, this message translates to:
  /// **'Drivers'**
  String get drivers;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @french.
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get french;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabe'**
  String get arabic;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @deleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get deleted;

  /// No description provided for @addedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Added successfully'**
  String get addedSuccessfully;

  /// No description provided for @changesSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes saved'**
  String get changesSaved;

  /// No description provided for @deleteEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry?'**
  String get deleteEntryTitle;

  /// No description provided for @deleteEntryMessage.
  ///
  /// In en, this message translates to:
  /// **'This action can be undone immediately after deletion.'**
  String get deleteEntryMessage;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredField;

  /// No description provided for @invalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Invalid number'**
  String get invalidNumber;

  /// No description provided for @optionalField.
  ///
  /// In en, this message translates to:
  /// **'{field} (optional)'**
  String optionalField(Object field);

  /// No description provided for @loadingRecords.
  ///
  /// In en, this message translates to:
  /// **'Loading records'**
  String get loadingRecords;

  /// No description provided for @addRecordAction.
  ///
  /// In en, this message translates to:
  /// **'Add record'**
  String get addRecordAction;

  /// No description provided for @addRecordMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a record to start building this section.'**
  String get addRecordMessage;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// No description provided for @errorMessage.
  ///
  /// In en, this message translates to:
  /// **'Please check the data and try again.'**
  String get errorMessage;

  /// No description provided for @clients.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get clients;

  /// No description provided for @customers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customers;

  /// No description provided for @allClients.
  ///
  /// In en, this message translates to:
  /// **'All clients'**
  String get allClients;

  /// No description provided for @filterByClient.
  ///
  /// In en, this message translates to:
  /// **'Filter trips by client'**
  String get filterByClient;

  /// No description provided for @noTripsForSelectedClient.
  ///
  /// In en, this message translates to:
  /// **'No trips found for this client.'**
  String get noTripsForSelectedClient;

  /// No description provided for @noClients.
  ///
  /// In en, this message translates to:
  /// **'No clients yet'**
  String get noClients;

  /// No description provided for @newClient.
  ///
  /// In en, this message translates to:
  /// **'New client'**
  String get newClient;

  /// No description provided for @editClient.
  ///
  /// In en, this message translates to:
  /// **'Edit client'**
  String get editClient;

  /// No description provided for @clientName.
  ///
  /// In en, this message translates to:
  /// **'Client name'**
  String get clientName;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @unpaidAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount} unpaid'**
  String unpaidAmount(Object amount);

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @clientNotFound.
  ///
  /// In en, this message translates to:
  /// **'Client not found'**
  String get clientNotFound;

  /// No description provided for @noTripsForClient.
  ///
  /// In en, this message translates to:
  /// **'No trips for this client yet.'**
  String get noTripsForClient;

  /// No description provided for @tripsByMonth.
  ///
  /// In en, this message translates to:
  /// **'Trips by month'**
  String get tripsByMonth;

  /// No description provided for @recentTrips.
  ///
  /// In en, this message translates to:
  /// **'Recent trips'**
  String get recentTrips;

  /// No description provided for @revenueByMonth.
  ///
  /// In en, this message translates to:
  /// **'Revenue by month'**
  String get revenueByMonth;

  /// No description provided for @distanceByMonth.
  ///
  /// In en, this message translates to:
  /// **'Distance by month'**
  String get distanceByMonth;

  /// No description provided for @kilometers.
  ///
  /// In en, this message translates to:
  /// **'{value} km'**
  String kilometers(Object value);

  /// No description provided for @tripCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No trips} =1{1 trip} other{{count} trips}}'**
  String tripCount(num count);

  /// No description provided for @noDrivers.
  ///
  /// In en, this message translates to:
  /// **'No drivers added'**
  String get noDrivers;

  /// No description provided for @newDriver.
  ///
  /// In en, this message translates to:
  /// **'New driver'**
  String get newDriver;

  /// No description provided for @editDriver.
  ///
  /// In en, this message translates to:
  /// **'Edit driver'**
  String get editDriver;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @licenseNumber.
  ///
  /// In en, this message translates to:
  /// **'License number'**
  String get licenseNumber;

  /// No description provided for @licenseExpiry.
  ///
  /// In en, this message translates to:
  /// **'License expiry'**
  String get licenseExpiry;

  /// No description provided for @license.
  ///
  /// In en, this message translates to:
  /// **'License'**
  String get license;

  /// No description provided for @expires.
  ///
  /// In en, this message translates to:
  /// **'expires'**
  String get expires;

  /// No description provided for @noFillUps.
  ///
  /// In en, this message translates to:
  /// **'No fill-ups yet'**
  String get noFillUps;

  /// No description provided for @newFillUp.
  ///
  /// In en, this message translates to:
  /// **'New fill-up'**
  String get newFillUp;

  /// No description provided for @editFillUp.
  ///
  /// In en, this message translates to:
  /// **'Edit fill-up'**
  String get editFillUp;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @liters.
  ///
  /// In en, this message translates to:
  /// **'Liters'**
  String get liters;

  /// No description provided for @pricePerLiter.
  ///
  /// In en, this message translates to:
  /// **'Price per liter'**
  String get pricePerLiter;

  /// No description provided for @odometerKm.
  ///
  /// In en, this message translates to:
  /// **'Odometer (km)'**
  String get odometerKm;

  /// No description provided for @station.
  ///
  /// In en, this message translates to:
  /// **'Station'**
  String get station;

  /// No description provided for @fillUp.
  ///
  /// In en, this message translates to:
  /// **'Fill-up'**
  String get fillUp;

  /// No description provided for @noServiceRecords.
  ///
  /// In en, this message translates to:
  /// **'No service records'**
  String get noServiceRecords;

  /// No description provided for @newService.
  ///
  /// In en, this message translates to:
  /// **'New service'**
  String get newService;

  /// No description provided for @editService.
  ///
  /// In en, this message translates to:
  /// **'Edit service'**
  String get editService;

  /// No description provided for @serviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Service (oil change, tires…)'**
  String get serviceTitle;

  /// No description provided for @cost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get cost;

  /// No description provided for @nextDueDate.
  ///
  /// In en, this message translates to:
  /// **'Next due date'**
  String get nextDueDate;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @noTrips.
  ///
  /// In en, this message translates to:
  /// **'No trips recorded'**
  String get noTrips;

  /// No description provided for @newTrip.
  ///
  /// In en, this message translates to:
  /// **'New trip'**
  String get newTrip;

  /// No description provided for @editTrip.
  ///
  /// In en, this message translates to:
  /// **'Edit trip'**
  String get editTrip;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get to;

  /// No description provided for @distanceKm.
  ///
  /// In en, this message translates to:
  /// **'Distance (km)'**
  String get distanceKm;

  /// No description provided for @calculateDistanceOnMap.
  ///
  /// In en, this message translates to:
  /// **'Calculate road distance on map'**
  String get calculateDistanceOnMap;

  /// No description provided for @startingPoint.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startingPoint;

  /// No description provided for @destinationPoint.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get destinationPoint;

  /// No description provided for @searchPlace.
  ///
  /// In en, this message translates to:
  /// **'Search place or address'**
  String get searchPlace;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @mapPickerHint.
  ///
  /// In en, this message translates to:
  /// **'Search for a place or tap the map to set the selected point.'**
  String get mapPickerHint;

  /// No description provided for @noPlacesFound.
  ///
  /// In en, this message translates to:
  /// **'No places found. Try a different search.'**
  String get noPlacesFound;

  /// No description provided for @selectBothPoints.
  ///
  /// In en, this message translates to:
  /// **'Choose both a start and destination first.'**
  String get selectBothPoints;

  /// No description provided for @calculateRoadDistance.
  ///
  /// In en, this message translates to:
  /// **'Calculate road distance'**
  String get calculateRoadDistance;

  /// No description provided for @calculatingRoute.
  ///
  /// In en, this message translates to:
  /// **'Calculating route…'**
  String get calculatingRoute;

  /// No description provided for @useRouteDistance.
  ///
  /// In en, this message translates to:
  /// **'Use this distance'**
  String get useRouteDistance;

  /// No description provided for @calculatedRoadDistance.
  ///
  /// In en, this message translates to:
  /// **'{distance} km road distance'**
  String calculatedRoadDistance(Object distance);

  /// No description provided for @mapServiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Map services are unavailable. Check your internet connection and try again.'**
  String get mapServiceUnavailable;

  /// No description provided for @feeBilled.
  ///
  /// In en, this message translates to:
  /// **'Fee billed'**
  String get feeBilled;

  /// No description provided for @payment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get payment;

  /// No description provided for @driver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get driver;

  /// No description provided for @noClient.
  ///
  /// In en, this message translates to:
  /// **'No client'**
  String get noClient;

  /// No description provided for @unpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get unpaid;

  /// No description provided for @paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// No description provided for @markedPaid.
  ///
  /// In en, this message translates to:
  /// **'Marked as paid'**
  String get markedPaid;

  /// No description provided for @markedUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Marked as unpaid'**
  String get markedUnpaid;

  /// No description provided for @myCar.
  ///
  /// In en, this message translates to:
  /// **'My Car'**
  String get myCar;

  /// No description provided for @whatNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'What needs your attention'**
  String get whatNeedsAttention;

  /// No description provided for @keyNumbers.
  ///
  /// In en, this message translates to:
  /// **'Key numbers'**
  String get keyNumbers;

  /// No description provided for @spendingLastSixMonths.
  ///
  /// In en, this message translates to:
  /// **'Spending, last 6 months'**
  String get spendingLastSixMonths;

  /// No description provided for @tripsByClient.
  ///
  /// In en, this message translates to:
  /// **'Trips by client'**
  String get tripsByClient;

  /// No description provided for @distanceByDriver.
  ///
  /// In en, this message translates to:
  /// **'Distance by driver'**
  String get distanceByDriver;

  /// No description provided for @currentMonthSpending.
  ///
  /// In en, this message translates to:
  /// **'{month} spending'**
  String currentMonthSpending(Object month);

  /// No description provided for @vsLastMonth.
  ///
  /// In en, this message translates to:
  /// **'{percent}% vs last month'**
  String vsLastMonth(Object percent);

  /// No description provided for @dieselAndService.
  ///
  /// In en, this message translates to:
  /// **'Diesel {diesel} · Service {service}'**
  String dieselAndService(Object diesel, Object service);

  /// No description provided for @revenueAndNet.
  ///
  /// In en, this message translates to:
  /// **'Revenue {revenue} · Net {net}'**
  String revenueAndNet(Object net, Object revenue);

  /// No description provided for @toCollect.
  ///
  /// In en, this message translates to:
  /// **'To collect {amount} · {count} unpaid trip(s)'**
  String toCollect(Object amount, Object count);

  /// No description provided for @costPerKm.
  ///
  /// In en, this message translates to:
  /// **'Cost per km'**
  String get costPerKm;

  /// No description provided for @consumption.
  ///
  /// In en, this message translates to:
  /// **'Consumption'**
  String get consumption;

  /// No description provided for @averageDieselPrice.
  ///
  /// In en, this message translates to:
  /// **'Average diesel price'**
  String get averageDieselPrice;

  /// No description provided for @distance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distance;

  /// No description provided for @tracked.
  ///
  /// In en, this message translates to:
  /// **'tracked'**
  String get tracked;

  /// No description provided for @perLiter.
  ///
  /// In en, this message translates to:
  /// **'per liter'**
  String get perLiter;

  /// No description provided for @per100Km.
  ///
  /// In en, this message translates to:
  /// **'per 100 km'**
  String get per100Km;

  /// No description provided for @lastTank.
  ///
  /// In en, this message translates to:
  /// **'last tank {value}'**
  String lastTank(Object value);

  /// No description provided for @recentClient.
  ///
  /// In en, this message translates to:
  /// **'Recent client'**
  String get recentClient;

  /// No description provided for @noClientLabel.
  ///
  /// In en, this message translates to:
  /// **'No client'**
  String get noClientLabel;

  /// No description provided for @estProfit.
  ///
  /// In en, this message translates to:
  /// **'Est. profit'**
  String get estProfit;

  /// No description provided for @needsFeeFuelData.
  ///
  /// In en, this message translates to:
  /// **'needs fee + fuel data'**
  String get needsFeeFuelData;

  /// No description provided for @addFeesOnTrips.
  ///
  /// In en, this message translates to:
  /// **'add fees on trips'**
  String get addFeesOnTrips;

  /// No description provided for @allCollected.
  ///
  /// In en, this message translates to:
  /// **'all collected'**
  String get allCollected;

  /// No description provided for @profitMargin.
  ///
  /// In en, this message translates to:
  /// **'margin {percent}%'**
  String profitMargin(Object percent);

  /// No description provided for @revenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get revenue;

  /// No description provided for @tripLabel.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get tripLabel;

  /// No description provided for @average.
  ///
  /// In en, this message translates to:
  /// **'avg {value} km'**
  String average(Object value);

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @spending.
  ///
  /// In en, this message translates to:
  /// **'Spending'**
  String get spending;

  /// No description provided for @unpaidTripsToCollect.
  ///
  /// In en, this message translates to:
  /// **'Unpaid trips to collect'**
  String get unpaidTripsToCollect;

  /// No description provided for @unpaidTripsBody.
  ///
  /// In en, this message translates to:
  /// **'{count} trip(s) unpaid, {amount} in total'**
  String unpaidTripsBody(Object amount, Object count);

  /// No description provided for @serviceDueSoon.
  ///
  /// In en, this message translates to:
  /// **'Service due soon'**
  String get serviceDueSoon;

  /// No description provided for @serviceDueBody.
  ///
  /// In en, this message translates to:
  /// **'{service} is due on {date}'**
  String serviceDueBody(Object date, Object service);

  /// No description provided for @licenseExpiring.
  ///
  /// In en, this message translates to:
  /// **'License expiring'**
  String get licenseExpiring;

  /// No description provided for @licenseExpiringBody.
  ///
  /// In en, this message translates to:
  /// **'{driver}’s license expires on {date}'**
  String licenseExpiringBody(Object date, Object driver);
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar': return AppLocalizationsAr();
    case 'en': return AppLocalizationsEn();
    case 'fr': return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
