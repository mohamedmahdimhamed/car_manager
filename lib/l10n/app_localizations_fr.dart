// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Gestion d’élevage avicole';

  @override
  String get batches => 'Cycles d’élevage';

  @override
  String get poultryCosts => 'Charges d’élevage';

  @override
  String get poultrySales => 'Ventes et clients';

  @override
  String get mortality => 'Mortalité';

  @override
  String get activeBatches => 'Cycles en cours';

  @override
  String get birdsRemaining => 'Poulets restants';

  @override
  String get totalCosts => 'Total des charges';

  @override
  String get totalRevenue => 'Recettes des ventes';

  @override
  String get outstandingPayments => 'Impayés';

  @override
  String get currentCycles => 'Cycles en cours';

  @override
  String get noBatches => 'Aucun cycle d’élevage';

  @override
  String get newBatch => 'Nouveau cycle';

  @override
  String get editBatch => 'Modifier le cycle';

  @override
  String get batchName => 'Nom du cycle';

  @override
  String get chicksCount => 'Poussins d’un jour';

  @override
  String get startDate => 'Date d’arrivée';

  @override
  String get cycleWindow => 'Durée cible : 38 à 70 jours';

  @override
  String get endDate => 'Date de fin du cycle (facultative)';

  @override
  String cycleCompleted(Object days) {
    return 'Terminé en $days jours';
  }

  @override
  String get noActiveBatches => 'Aucun cycle d’élevage actif';

  @override
  String get cycleDurationInvalid => 'Un cycle doit durer entre 38 et 70 jours';

  @override
  String cycleDay(Object day) {
    return 'Jour $day';
  }

  @override
  String get saleWindowOpen => 'Prêt pour la vente';

  @override
  String daysUntilEligible(Object days) {
    return 'Encore $days jours avant la vente';
  }

  @override
  String get cycleOverdue => 'Limite de 70 jours dépassée';

  @override
  String get batch => 'Cycle d’élevage';

  @override
  String get allBatches => 'Tous les cycles';

  @override
  String get noCosts => 'Aucune charge enregistrée';

  @override
  String get newCost => 'Ajouter une charge';

  @override
  String get editCost => 'Modifier la charge';

  @override
  String get costType => 'Catégorie de charge';

  @override
  String get costName => 'Nom du produit ou médicament';

  @override
  String get quantity => 'Quantité (sacs, citernes, bouteilles)';

  @override
  String get unitPrice => 'Prix par unité';

  @override
  String get disease => 'Maladie ou motif';

  @override
  String get feed => 'Aliment (sacs)';

  @override
  String get water => 'Eau (citernes)';

  @override
  String get gas => 'Gaz (bouteilles)';

  @override
  String get medicine => 'Médicament';

  @override
  String get bedding => 'Litière / copeaux (sacs)';

  @override
  String get noSales => 'Aucune vente enregistrée';

  @override
  String get newSale => 'Enregistrer une vente';

  @override
  String get editSale => 'Modifier la vente';

  @override
  String get weightKg => 'Poids (kg)';

  @override
  String get pricePerKg => 'Prix par kg';

  @override
  String get saleTotal => 'Total de la vente';

  @override
  String get noMortalities => 'Aucune mortalité enregistrée';

  @override
  String get newMortality => 'Enregistrer une mortalité';

  @override
  String get editMortality => 'Modifier la mortalité';

  @override
  String get deathCount => 'Nombre de décès';

  @override
  String get deathCountTooHigh => 'Les décès ne peuvent pas dépasser le nombre de poussins du cycle';

  @override
  String get positiveNumber => 'Saisissez un nombre supérieur à zéro';

  @override
  String get futureStartDate => 'La date d’arrivée ne peut pas être future';

  @override
  String get remainingBirds => 'Poulets restants';

  @override
  String get overview => 'Vue d’ensemble';

  @override
  String get dashboard => 'Tableau de bord';

  @override
  String get fuel => 'Carburant';

  @override
  String get trips => 'Trajets';

  @override
  String get service => 'Entretien';

  @override
  String get repairs => 'Réparations';

  @override
  String get vehicles => 'Véhicules';

  @override
  String get expenses => 'Dépenses';

  @override
  String get drivers => 'Conducteurs';

  @override
  String get settings => 'Paramètres';

  @override
  String get theme => 'Thème';

  @override
  String get language => 'Langue';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get english => 'English';

  @override
  String get french => 'Français';

  @override
  String get arabic => 'العربية';

  @override
  String get add => 'Ajouter';

  @override
  String get save => 'Enregistrer';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get edit => 'Modifier';

  @override
  String get undo => 'Annuler';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get deleted => 'Supprimé';

  @override
  String get addedSuccessfully => 'Ajout effectué';

  @override
  String get changesSaved => 'Modifications enregistrées';

  @override
  String get deleteEntryTitle => 'Supprimer cette entrée ?';

  @override
  String get deleteEntryMessage => 'Cette action pourra être annulée immédiatement après la suppression.';

  @override
  String get requiredField => 'Obligatoire';

  @override
  String get invalidNumber => 'Nombre invalide';

  @override
  String optionalField(Object field) {
    return '$field (facultatif)';
  }

  @override
  String get loadingRecords => 'Chargement des données';

  @override
  String get addRecordAction => 'Ajouter une donnée';

  @override
  String get addRecordMessage => 'Ajoutez une donnée pour commencer à remplir cette section.';

  @override
  String get somethingWentWrong => 'Une erreur est survenue';

  @override
  String get errorMessage => 'Veuillez vérifier les données puis réessayer.';

  @override
  String get clients => 'Clients';

  @override
  String get customers => 'Clients';

  @override
  String get allClients => 'Tous les clients';

  @override
  String get filterByClient => 'Filtrer les trajets par client';

  @override
  String get noTripsForSelectedClient => 'Aucun trajet trouvé pour ce client.';

  @override
  String get noClients => 'Aucun client';

  @override
  String get newClient => 'Nouveau client';

  @override
  String get editClient => 'Modifier le client';

  @override
  String get clientName => 'Nom du client';

  @override
  String get phone => 'Téléphone';

  @override
  String unpaidAmount(Object amount) {
    return '$amount impayé';
  }

  @override
  String get notes => 'Notes';

  @override
  String get clientNotFound => 'Client introuvable';

  @override
  String get noTripsForClient => 'Aucun trajet pour ce client.';

  @override
  String get tripsByMonth => 'Trajets par mois';

  @override
  String get recentTrips => 'Trajets récents';

  @override
  String get revenueByMonth => 'Revenus par mois';

  @override
  String get distanceByMonth => 'Distance par mois';

  @override
  String kilometers(Object value) {
    return '$value km';
  }

  @override
  String tripCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trajets',
      one: '1 trajet',
      zero: 'Aucun trajet',
    );
    return '$_temp0';
  }

  @override
  String get noDrivers => 'Aucun conducteur ajouté';

  @override
  String get newDriver => 'Nouveau conducteur';

  @override
  String get editDriver => 'Modifier le conducteur';

  @override
  String get fullName => 'Nom complet';

  @override
  String get licenseNumber => 'Numéro du permis';

  @override
  String get licenseExpiry => 'Expiration du permis';

  @override
  String get license => 'Permis';

  @override
  String get expires => 'expire';

  @override
  String get noFillUps => 'Aucun plein enregistré';

  @override
  String get newFillUp => 'Nouveau plein';

  @override
  String get editFillUp => 'Modifier le plein';

  @override
  String get date => 'Date';

  @override
  String get liters => 'Litres';

  @override
  String get pricePerLiter => 'Prix au litre';

  @override
  String get odometerKm => 'Compteur kilométrique (km)';

  @override
  String get station => 'Station';

  @override
  String get fillUp => 'Plein';

  @override
  String get noServiceRecords => 'Aucun entretien enregistré';

  @override
  String get newService => 'Nouvel entretien';

  @override
  String get editService => 'Modifier l’entretien';

  @override
  String get serviceTitle => 'Entretien (vidange, pneus…) ';

  @override
  String get cost => 'Coût';

  @override
  String get nextDueDate => 'Prochaine échéance';

  @override
  String get next => 'Prochaine échéance';

  @override
  String get noTrips => 'Aucun trajet enregistré';

  @override
  String get newTrip => 'Nouveau trajet';

  @override
  String get editTrip => 'Modifier le trajet';

  @override
  String get from => 'Départ';

  @override
  String get to => 'Arrivée';

  @override
  String get distanceKm => 'Distance (km)';

  @override
  String get calculateDistanceOnMap => 'Calculer la distance routière sur la carte';

  @override
  String get startingPoint => 'Départ';

  @override
  String get destinationPoint => 'Destination';

  @override
  String get searchPlace => 'Rechercher un lieu ou une adresse';

  @override
  String get search => 'Rechercher';

  @override
  String get mapPickerHint => 'Recherchez un lieu ou touchez la carte pour choisir le point sélectionné.';

  @override
  String get noPlacesFound => 'Aucun lieu trouvé. Essayez une autre recherche.';

  @override
  String get selectBothPoints => 'Choisissez d’abord un départ et une destination.';

  @override
  String get calculateRoadDistance => 'Calculer la distance routière';

  @override
  String get calculatingRoute => 'Calcul de l’itinéraire…';

  @override
  String get useRouteDistance => 'Utiliser cette distance';

  @override
  String calculatedRoadDistance(Object distance) {
    return '$distance km par la route';
  }

  @override
  String get mapServiceUnavailable => 'Les services cartographiques sont indisponibles. Vérifiez votre connexion Internet et réessayez.';

  @override
  String get feeBilled => 'Montant facturé';

  @override
  String get payment => 'Paiement';

  @override
  String get driver => 'Conducteur';

  @override
  String get noClient => 'Aucun client';

  @override
  String get unpaid => 'Non payé';

  @override
  String get paid => 'Payé';

  @override
  String get markedPaid => 'Marqué comme payé';

  @override
  String get markedUnpaid => 'Marqué comme non payé';

  @override
  String get myCar => 'Mon véhicule';

  @override
  String get whatNeedsAttention => 'Points nécessitant votre attention';

  @override
  String get keyNumbers => 'Indicateurs clés';

  @override
  String get spendingLastSixMonths => 'Dépenses sur les 6 derniers mois';

  @override
  String get tripsByClient => 'Trajets par client';

  @override
  String get distanceByDriver => 'Distance par conducteur';

  @override
  String currentMonthSpending(Object month) {
    return 'Dépenses de $month';
  }

  @override
  String vsLastMonth(Object percent) {
    return '$percent % par rapport au mois dernier';
  }

  @override
  String dieselAndService(Object diesel, Object service) {
    return 'Carburant $diesel · Entretien $service';
  }

  @override
  String revenueAndNet(Object net, Object revenue) {
    return 'Revenus $revenue · Net $net';
  }

  @override
  String toCollect(Object amount, Object count) {
    return 'À encaisser $amount · $count trajet(s) impayé(s)';
  }

  @override
  String get costPerKm => 'Coût au km';

  @override
  String get consumption => 'Consommation';

  @override
  String get averageDieselPrice => 'Prix moyen du carburant';

  @override
  String get distance => 'Distance';

  @override
  String get tracked => 'parcourue';

  @override
  String get perLiter => 'par litre';

  @override
  String get per100Km => 'pour 100 km';

  @override
  String lastTank(Object value) {
    return 'dernier plein $value';
  }

  @override
  String get recentClient => 'Client récent';

  @override
  String get noClientLabel => 'Aucun client';

  @override
  String get estProfit => 'Bénéfice estimé';

  @override
  String get needsFeeFuelData => 'nécessite les frais et données carburant';

  @override
  String get addFeesOnTrips => 'ajoutez les frais aux trajets';

  @override
  String get allCollected => 'tout encaissé';

  @override
  String profitMargin(Object percent) {
    return 'marge $percent %';
  }

  @override
  String get revenue => 'Revenus';

  @override
  String get tripLabel => 'Trajets';

  @override
  String average(Object value) {
    return 'moy. $value km';
  }

  @override
  String get month => 'Mois';

  @override
  String get spending => 'Dépenses';

  @override
  String get unpaidTripsToCollect => 'Trajets impayés à encaisser';

  @override
  String unpaidTripsBody(Object amount, Object count) {
    return '$count trajet(s) impayé(s), $amount au total';
  }

  @override
  String get serviceDueSoon => 'Entretien à venir';

  @override
  String serviceDueBody(Object date, Object service) {
    return '$service est prévu le $date';
  }

  @override
  String get licenseExpiring => 'Permis bientôt expiré';

  @override
  String licenseExpiringBody(Object date, Object driver) {
    return 'Le permis de $driver expire le $date';
  }
}
