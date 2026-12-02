// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'إدارة تربية الدواجن';

  @override
  String get batches => 'دورات التربية';

  @override
  String get poultryCosts => 'تكاليف المزرعة';

  @override
  String get poultrySales => 'المبيعات والعملاء';

  @override
  String get mortality => 'النفوق';

  @override
  String get activeBatches => 'الدورات النشطة';

  @override
  String get birdsRemaining => 'الطيور المتبقية';

  @override
  String get totalCosts => 'إجمالي التكاليف';

  @override
  String get totalRevenue => 'إيرادات المبيعات';

  @override
  String get outstandingPayments => 'المبالغ المستحقة';

  @override
  String get currentCycles => 'الدورات الحالية';

  @override
  String get noBatches => 'لا توجد دورات تربية';

  @override
  String get newBatch => 'دورة تربية جديدة';

  @override
  String get editBatch => 'تعديل دورة التربية';

  @override
  String get batchName => 'اسم الدورة';

  @override
  String get chicksCount => 'كتاكيت عمر يوم';

  @override
  String get startDate => 'تاريخ الوصول';

  @override
  String get cycleWindow => 'مدة الدورة المستهدفة: ٣٨ إلى ٧٠ يوماً';

  @override
  String get endDate => 'تاريخ انتهاء الدورة (اختياري)';

  @override
  String cycleCompleted(Object days) {
    return 'اكتملت الدورة خلال $days يوماً';
  }

  @override
  String get noActiveBatches => 'لا توجد دورات تربية نشطة';

  @override
  String get cycleDurationInvalid => 'يجب أن تستمر دورة التربية من ٣٨ إلى ٧٠ يوماً';

  @override
  String cycleDay(Object day) {
    return 'اليوم $day';
  }

  @override
  String get saleWindowOpen => 'جاهز للبيع';

  @override
  String daysUntilEligible(Object days) {
    return 'باقي $days يوماً حتى موعد البيع';
  }

  @override
  String get cycleOverdue => 'تجاوز الحد الأقصى ٧٠ يوماً';

  @override
  String get batch => 'دورة التربية';

  @override
  String get allBatches => 'كل الدورات';

  @override
  String get noCosts => 'لا توجد تكاليف مسجلة';

  @override
  String get newCost => 'إضافة تكلفة';

  @override
  String get editCost => 'تعديل التكلفة';

  @override
  String get costType => 'فئة التكلفة';

  @override
  String get costName => 'اسم المنتج أو الدواء';

  @override
  String get quantity => 'الكمية (أكياس، صهاريج، قوارير)';

  @override
  String get unitPrice => 'سعر الوحدة';

  @override
  String get disease => 'المرض أو السبب';

  @override
  String get feed => 'علف (أكياس)';

  @override
  String get water => 'ماء (صهاريج)';

  @override
  String get gas => 'غاز (قوارير)';

  @override
  String get medicine => 'دواء';

  @override
  String get bedding => 'فرشة / نشارة (أكياس)';

  @override
  String get noSales => 'لا توجد مبيعات مسجلة';

  @override
  String get newSale => 'تسجيل عملية بيع';

  @override
  String get editSale => 'تعديل عملية البيع';

  @override
  String get weightKg => 'الوزن (كغ)';

  @override
  String get pricePerKg => 'السعر لكل كغ';

  @override
  String get saleTotal => 'إجمالي البيع';

  @override
  String get noMortalities => 'لا توجد حالات نفوق مسجلة';

  @override
  String get newMortality => 'تسجيل حالة نفوق';

  @override
  String get editMortality => 'تعديل حالة النفوق';

  @override
  String get deathCount => 'عدد الوفيات';

  @override
  String get deathCountTooHigh => 'لا يمكن أن يتجاوز عدد الوفيات عدد الكتاكيت في الدورة';

  @override
  String get positiveNumber => 'أدخل رقماً أكبر من صفر';

  @override
  String get futureStartDate => 'لا يمكن أن يكون تاريخ الوصول في المستقبل';

  @override
  String get remainingBirds => 'الطيور المتبقية';

  @override
  String get overview => 'نظرة عامة';

  @override
  String get dashboard => 'لوحة التحكم';

  @override
  String get fuel => 'الوقود';

  @override
  String get trips => 'الرحلات';

  @override
  String get service => 'الصيانة';

  @override
  String get repairs => 'الإصلاحات';

  @override
  String get vehicles => 'المركبات';

  @override
  String get expenses => 'المصاريف';

  @override
  String get drivers => 'السائقون';

  @override
  String get settings => 'الإعدادات';

  @override
  String get theme => 'المظهر';

  @override
  String get language => 'اللغة';

  @override
  String get themeSystem => 'النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get english => 'اللإنقليزيّة';

  @override
  String get french => 'الفرنسيّة';

  @override
  String get arabic => 'العربيّة';

  @override
  String get add => 'إضافة';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get edit => 'تعديل';

  @override
  String get undo => 'تراجع';

  @override
  String get tryAgain => 'إعادة المحاولة';

  @override
  String get deleted => 'تم الحذف';

  @override
  String get addedSuccessfully => 'تمت الإضافة بنجاح';

  @override
  String get changesSaved => 'تم حفظ التغييرات';

  @override
  String get deleteEntryTitle => 'حذف هذا السجل؟';

  @override
  String get deleteEntryMessage => 'يمكن التراجع عن هذا الإجراء مباشرة بعد الحذف.';

  @override
  String get requiredField => 'مطلوب';

  @override
  String get invalidNumber => 'رقم غير صالح';

  @override
  String optionalField(Object field) {
    return '$field (اختياري)';
  }

  @override
  String get loadingRecords => 'جارٍ تحميل البيانات';

  @override
  String get addRecordAction => 'إضافة سجل';

  @override
  String get addRecordMessage => 'أضف سجلاً لبدء تعبئة هذا القسم.';

  @override
  String get somethingWentWrong => 'حدث خطأ';

  @override
  String get errorMessage => 'يرجى التحقق من البيانات ثم إعادة المحاولة.';

  @override
  String get clients => 'العملاء';

  @override
  String get customers => 'العملاء';

  @override
  String get allClients => 'كل العملاء';

  @override
  String get filterByClient => 'تصفية الرحلات حسب العميل';

  @override
  String get noTripsForSelectedClient => 'لا توجد رحلات لهذا العميل.';

  @override
  String get noClients => 'لا يوجد عملاء';

  @override
  String get newClient => 'عميل جديد';

  @override
  String get editClient => 'تعديل العميل';

  @override
  String get clientName => 'اسم العميل';

  @override
  String get phone => 'الهاتف';

  @override
  String unpaidAmount(Object amount) {
    return '$amount غير مدفوع';
  }

  @override
  String get notes => 'ملاحظات';

  @override
  String get clientNotFound => 'العميل غير موجود';

  @override
  String get noTripsForClient => 'لا توجد رحلات لهذا العميل.';

  @override
  String get tripsByMonth => 'الرحلات حسب الشهر';

  @override
  String get recentTrips => 'الرحلات الأخيرة';

  @override
  String get revenueByMonth => 'الإيرادات حسب الشهر';

  @override
  String get distanceByMonth => 'المسافة حسب الشهر';

  @override
  String kilometers(Object value) {
    return '$value كم';
  }

  @override
  String tripCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count رحلة',
      many: '$count رحلة',
      few: '$count رحلات',
      two: 'رحلتان',
      one: 'رحلة واحدة',
      zero: 'لا رحلات',
    );
    return '$_temp0';
  }

  @override
  String get noDrivers => 'لم تتم إضافة سائقين';

  @override
  String get newDriver => 'سائق جديد';

  @override
  String get editDriver => 'تعديل السائق';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get licenseNumber => 'رقم رخصة القيادة';

  @override
  String get licenseExpiry => 'انتهاء صلاحية الرخصة';

  @override
  String get license => 'الرخصة';

  @override
  String get expires => 'تنتهي';

  @override
  String get noFillUps => 'لا توجد سجلات للوقود';

  @override
  String get newFillUp => 'تعبئة وقود جديدة';

  @override
  String get editFillUp => 'تعديل تعبئة الوقود';

  @override
  String get date => 'التاريخ';

  @override
  String get liters => 'لترات';

  @override
  String get pricePerLiter => 'السعر لكل لتر';

  @override
  String get odometerKm => 'عداد المسافة (كم)';

  @override
  String get station => 'محطة الوقود';

  @override
  String get fillUp => 'تعبئة الوقود';

  @override
  String get noServiceRecords => 'لا توجد سجلات صيانة';

  @override
  String get newService => 'صيانة جديدة';

  @override
  String get editService => 'تعديل الصيانة';

  @override
  String get serviceTitle => 'الصيانة (تغيير الزيت، الإطارات…) ';

  @override
  String get cost => 'التكلفة';

  @override
  String get nextDueDate => 'موعد الصيانة القادم';

  @override
  String get next => 'الموعد القادم';

  @override
  String get noTrips => 'لا توجد رحلات مسجلة';

  @override
  String get newTrip => 'رحلة جديدة';

  @override
  String get editTrip => 'تعديل الرحلة';

  @override
  String get from => 'من';

  @override
  String get to => 'إلى';

  @override
  String get distanceKm => 'المسافة (كم)';

  @override
  String get calculateDistanceOnMap => 'حساب مسافة الطريق على الخريطة';

  @override
  String get startingPoint => 'نقطة الانطلاق';

  @override
  String get destinationPoint => 'الوجهة';

  @override
  String get searchPlace => 'ابحث عن مكان أو عنوان';

  @override
  String get search => 'بحث';

  @override
  String get mapPickerHint => 'ابحث عن مكان أو اضغط على الخريطة لتحديد النقطة المختارة.';

  @override
  String get noPlacesFound => 'لم يتم العثور على أماكن. جرّب بحثاً آخر.';

  @override
  String get selectBothPoints => 'اختر نقطة الانطلاق والوجهة أولاً.';

  @override
  String get calculateRoadDistance => 'حساب مسافة الطريق';

  @override
  String get calculatingRoute => 'جارٍ حساب المسار…';

  @override
  String get useRouteDistance => 'استخدام هذه المسافة';

  @override
  String calculatedRoadDistance(Object distance) {
    return '$distance كم عبر الطريق';
  }

  @override
  String get mapServiceUnavailable => 'خدمات الخرائط غير متاحة. تحقق من اتصال الإنترنت وحاول مجدداً.';

  @override
  String get feeBilled => 'المبلغ المفوتر';

  @override
  String get payment => 'الدفع';

  @override
  String get driver => 'السائق';

  @override
  String get noClient => 'لا عميل';

  @override
  String get unpaid => 'غير مدفوع';

  @override
  String get paid => 'مدفوع';

  @override
  String get markedPaid => 'تمت الإشارة إلى أنه مدفوع';

  @override
  String get markedUnpaid => 'تمت الإشارة إلى أنه غير مدفوع';

  @override
  String get myCar => 'مركبتي';

  @override
  String get whatNeedsAttention => 'الأمور التي تحتاج انتباهك';

  @override
  String get keyNumbers => 'المؤشرات الرئيسية';

  @override
  String get spendingLastSixMonths => 'المصاريف خلال الأشهر الستة الماضية';

  @override
  String get tripsByClient => 'الرحلات حسب العميل';

  @override
  String get distanceByDriver => 'المسافة حسب السائق';

  @override
  String currentMonthSpending(Object month) {
    return 'مصاريف $month';
  }

  @override
  String vsLastMonth(Object percent) {
    return '$percent% مقارنة بالشهر الماضي';
  }

  @override
  String dieselAndService(Object diesel, Object service) {
    return 'الوقود $diesel · الصيانة $service';
  }

  @override
  String revenueAndNet(Object net, Object revenue) {
    return 'الإيرادات $revenue · الصافي $net';
  }

  @override
  String toCollect(Object amount, Object count) {
    return 'المبلغ المطلوب تحصيله $amount · $count رحلة غير مدفوعة';
  }

  @override
  String get costPerKm => 'التكلفة لكل كم';

  @override
  String get consumption => 'الاستهلاك';

  @override
  String get averageDieselPrice => 'متوسط سعر الوقود';

  @override
  String get distance => 'المسافة';

  @override
  String get tracked => 'المسجلة';

  @override
  String get perLiter => 'لكل لتر';

  @override
  String get per100Km => 'لكل 100 كم';

  @override
  String lastTank(Object value) {
    return 'آخر تعبئة $value';
  }

  @override
  String get recentClient => 'عميل حديث';

  @override
  String get noClientLabel => 'لا عميل';

  @override
  String get estProfit => 'الربح التقديري';

  @override
  String get needsFeeFuelData => 'يتطلب الرسوم وبيانات الوقود';

  @override
  String get addFeesOnTrips => 'أضف رسوم الرحلات';

  @override
  String get allCollected => 'تم التحصيل بالكامل';

  @override
  String profitMargin(Object percent) {
    return 'هامش الربح $percent%';
  }

  @override
  String get revenue => 'الإيرادات';

  @override
  String get tripLabel => 'الرحلات';

  @override
  String average(Object value) {
    return 'المتوسط $value كم';
  }

  @override
  String get month => 'الشهر';

  @override
  String get spending => 'المصاريف';

  @override
  String get unpaidTripsToCollect => 'رحلات غير مدفوعة للتحصيل';

  @override
  String unpaidTripsBody(Object amount, Object count) {
    return '$count رحلة غير مدفوعة، المجموع $amount';
  }

  @override
  String get serviceDueSoon => 'صيانة مستحقة قريباً';

  @override
  String serviceDueBody(Object date, Object service) {
    return 'مستحق $service في $date';
  }

  @override
  String get licenseExpiring => 'رخصة القيادة قاربت على الانتهاء';

  @override
  String licenseExpiringBody(Object date, Object driver) {
    return 'رخصة $driver تنتهي في $date';
  }
}
