import 'package:flutter/material.dart';
import 'package:unitrack_students/core/config/developer_profile.dart';
import 'package:unitrack_students/features/students/domain/entities/student.dart';

/// Bilingual localization (Persian RTL & English LTR) for UniTrack.
class AppLocalizations {
  final Locale locale;

  const AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    final result = Localizations.of<AppLocalizations>(context, AppLocalizations);
    assert(result != null, 'No AppLocalizations found in context');
    return result!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  bool get isPersian => locale.languageCode == 'fa';

  String tr(String fa, String en) => isPersian ? fa : en;

  /// Converts ASCII digits to Persian digits when Persian locale is active.
  String formatDigits(String input) {
    if (!isPersian) return input;
    const enDigits = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const faDigits = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
    var result = input;
    for (var i = 0; i < enDigits.length; i++) {
      result = result.replaceAll(enDigits[i], faDigits[i]);
    }
    return result;
  }

  String formatInt(int value) => formatDigits(value.toString());

  String formatGpa(double gpa) => formatDigits(gpa.toStringAsFixed(2));

  // App Identity & Navigation
  String get appName =>
      isPersian ? DeveloperProfile.appNameFa : DeveloperProfile.appNameEn;
  String get appSubtitle => isPersian
      ? DeveloperProfile.appSubtitleFa
      : DeveloperProfile.appSubtitleEn;
  String get developerName => isPersian
      ? DeveloperProfile.developerNameFa
      : DeveloperProfile.developerNameEn;
  String get developerRole => isPersian
      ? DeveloperProfile.developerRoleFa
      : DeveloperProfile.developerRoleEn;

  String get navStudents => tr('دانشجویان', 'Students');
  String get navDashboard => tr('داشبورد', 'Dashboard');
  String get navSettings => tr('تنظیمات و درباره', 'Settings & About');
  String get addStudent => tr('افزودن دانشجو', 'Add Student');
  String get editStudent => tr('ویرایش دانشجو', 'Edit Student');
  String get studentDetails => tr('پرونده دانشجو', 'Student Profile');

  // Toolbar Actions
  String get switchLanguageTooltip =>
      tr('تغییر زبان به انگلیسی', 'Switch language to Persian');
  String get toggleThemeTooltip => tr('تغییر تم روشن / تاریک', 'Toggle Light / Dark theme');

  // Search, Filters & Sort
  String get searchHint => tr(
        'جستجو بر اساس نام، شماره دانشجویی، شهر یا رشته...',
        'Search by name, code, city, or major...',
      );
  String get allStatuses => tr('همه', 'All');
  String get filterByMajor => tr('فیلتر رشته', 'Major Filter');
  String get allMajors => tr('همه رشته‌ها', 'All Majors');
  String get sortBy => tr('مرتب‌سازی', 'Sort');
  String get clearFilters => tr('پاک‌سازی فیلترها', 'Clear filters');
  String showingCount(int shown, int total) => isPersian
      ? 'نمایش ${formatInt(shown)} از ${formatInt(total)} دانشجو'
      : 'Showing $shown of $total students';

  // Empty & Loading states
  String get noStudentsTitle =>
      tr('هنوز هیچ دانشجویی ثبت نشده است', 'No students recorded yet');
  String get noStudentsSubtitle => tr(
        'برای ثبت اولین دانشجو، دکمه «افزودن دانشجو» را بزنید.',
        'Tap "Add Student" below to add your first record.',
      );
  String get noMatchesTitle =>
      tr('دانشجویی با این مشخصات پیدا نشد', 'No matching students');
  String get noMatchesSubtitle => tr(
        'عبارت جستجو یا فیلترهای فعال را تغییر دهید.',
        'Try adjusting your search query or active filters.',
      );

  // Actions & Feedback
  String get view => tr('مشاهده', 'View');
  String get edit => tr('ویرایش', 'Edit');
  String get delete => tr('حذف', 'Delete');
  String get cancel => tr('انصراف', 'Cancel');
  String get save => tr('ذخیره', 'Save');
  String get saveStudent => tr('ثبت دانشجو', 'Save Student');
  String get updateStudent => tr('به‌روزرسانی اطلاعات', 'Update Information');
  String get undo => tr('بازگردانی', 'Undo');
  String get copiedToClipboard => tr('در حافظه کپی شد', 'Copied to clipboard');
  String get confirmDeletionTitle => tr('تایید حذف دانشجو', 'Confirm Deletion');
  String confirmDeletionMessage(String name) => isPersian
      ? 'آیا از حذف «$name» اطمینان دارید؟'
      : 'Are you sure you want to delete $name?';
  String studentDeletedMessage(String name) => isPersian
      ? 'دانشجو «$name» حذف شد'
      : 'Removed $name';
  String get studentAddedMessage =>
      tr('دانشجوی جدید با موفقیت ثبت شد', 'Student added successfully');
  String get studentUpdatedMessage =>
      tr('اطلاعات دانشجو با موفقیت ویرایش شد', 'Student updated successfully');
  String get studentRestoredMessage =>
      tr('اطلاعات دانشجو بازگردانی شد', 'Student restored');

  // Form Fields & Validation
  String get basicInfoSection => tr('اطلاعات پایه', 'Basic Information');
  String get academicInfoSection => tr('اطلاعات تحصیلی', 'Academic Details');
  String get contactNotesSection =>
      tr('تماس و یادداشت‌ها', 'Contact & Notes');

  String get fullNameLabel => tr('نام و نام خانوادگی', 'Full Name');
  String get fullNameHint => tr('مثلاً سارا محمدی', 'e.g. Sara Mohammadi');
  String get studentCodeLabel => tr('شماره دانشجویی', 'Student ID Code');
  String get studentCodeHint => tr('مثلاً 40112045', 'e.g. 40112045');
  String get cityLabel => tr('شهر محل سکونت', 'City');
  String get cityHint => tr('مثلاً تهران', 'e.g. Tehran');
  String get majorLabel => tr('رشته تحصیلی', 'Academic Major');
  String get gpaLabel => tr('معدل کل (از ۲۰)', 'GPA (0 - 20)');
  String get gpaHint => tr('مثلاً 17.85', 'e.g. 17.85');
  String get semesterLabel => tr('ترم تحصیلی', 'Semester');
  String get statusLabel => tr('وضعیت تحصیلی', 'Academic Status');
  String get emailLabel => tr('ایمیل دانشگاهی (اختیاری)', 'Email (Optional)');
  String get emailHint => 'student@university.ac.ir';
  String get phoneLabel => tr('شماره تماس (اختیاری)', 'Phone (Optional)');
  String get phoneHint => tr('09120000000', '+98 912 000 0000');
  String get notesLabel =>
      tr('یادداشت‌های مشاور / استاد (اختیاری)', 'Advisor Notes (Optional)');
  String get notesHint => tr(
        'علاقه‌مندی پژوهشی، افتخارات یا توضیحات...',
        'Research interests, honors, or remarks...',
      );

  String get errNameRequired =>
      tr('لطفاً نام دانشجو را وارد کنید', 'Please enter student name');
  String get errNameTooShort =>
      tr('نام باید حداقل ۲ کاراکتر باشد', 'Name must be at least 2 characters');
  String get errCodeRequired =>
      tr('لطفاً شماره دانشجویی را وارد کنید', 'Please enter student ID code');
  String get errCodeInvalid => tr(
        'شماره دانشجویی باید بین ۵ تا ۱۲ رقم باشد',
        'Student code must be 5 to 12 digits',
      );
  String get errCityRequired =>
      tr('لطفاً نام شهر را وارد کنید', 'Please enter city');
  String get errGpaRequired =>
      tr('لطفاً معدل را وارد کنید', 'Please enter GPA');
  String get errGpaRange => tr(
        'معدل باید عددی بین ۰ تا ۲۰ باشد',
        'GPA must be a number between 0 and 20',
      );
  String get errEmailInvalid =>
      tr('فرمت ایمیل معتبر نیست', 'Please enter a valid email address');
  String get errPhoneInvalid =>
      tr('شماره تماس معتبر نیست', 'Please enter a valid phone number');

  // Detail Screen
  String get copyCode => tr('کپی شماره', 'Copy ID');
  String get copyEmail => tr('کپی ایمیل', 'Copy Email');
  String get copyPhone => tr('کپی تماس', 'Copy Phone');
  String get outOfTwenty => tr('از ۲۰', 'of 20');
  String get standingLabel => tr('رتبه معدل', 'Academic Standing');
  String get syncStatusLabel => tr('وضعیت همگام‌سازی', 'Sync Status');
  String get syncedLabel => tr('همگام با سرور', 'Synced');
  String get localOnlyLabel => tr('ذخیره محلی (آفلاین)', 'Saved Locally');
  String get noNotesPlaceholder =>
      tr('یادداشتی ثبت نشده است.', 'No advisor notes recorded.');
  String get notProvided => tr('ثبت نشده', 'Not provided');
  String semesterValue(int sem) =>
      isPersian ? 'ترم ${formatInt(sem)}' : 'Semester $sem';

  // Dashboard
  String get dashboardSubtitle => tr(
        'نمای کلی وضعیت تحصیلی و توزیع معدل دانشجویان',
        'Academic performance & student distribution overview',
      );
  String get totalStudentsKpi => tr('کل دانشجویان', 'Total Students');
  String get averageGpaKpi => tr('میانگین معدل', 'Average GPA');
  String get honorsCountKpi => tr('دانشجویان ممتاز', 'Honors (17+)');
  String get activeRateKpi => tr('نرخ اشتغال به تحصیل', 'Active Rate');
  String get statusBreakdownTitle =>
      tr('تفکیک وضعیت تحصیلی', 'Enrollment Status Breakdown');
  String get gpaDistributionTitle =>
      tr('توزیع بازه‌های معدل', 'GPA Distribution');
  String get majorDistributionTitle =>
      tr('پراکندگی رشته‌های تحصیلی', 'Students by Major');
  String get topStudentsTitle =>
      tr('برترین دانشجویان (فهرست ممتاز)', "Dean's List (Top GPA)");
  String get noAnalyticsData =>
      tr('برای نمایش نمودارها ابتدا دانشجو اضافه کنید.', 'Add students to view analytics.');

  // Settings & About
  String get appearanceSection => tr('ظاهر و زبان', 'Appearance & Language');
  String get themeModeLabel => tr('حالت نمایش', 'Theme Mode');
  String get themeSystem => tr('سیستم', 'System');
  String get themeLight => tr('روشن', 'Light');
  String get themeDark => tr('تاریک', 'Dark');
  String get languageLabel => tr('زبان رابط کاربری', 'App Language');

  String get dataSyncSection =>
      tr('داده‌ها و همگام‌سازی MockAPI', 'Data & MockAPI Sync');
  String get offlineFirstBadge => tr(
        'معماری Offline-First فعال است: برنامه بدون اینترنت هم بدون خطا کار می‌کند.',
        'Offline-First active: works smoothly with or without internet.',
      );
  String get autoSyncTitle =>
      tr('همگام‌سازی خودکار هنگام تغییر', 'Auto-sync on changes');
  String get autoSyncSubtitle => tr(
        'در صورت اتصال، تغییرات را هم‌زمان به MockAPI ارسال می‌کند',
        'Pushes create/update/delete calls to MockAPI when online',
      );
  String get syncNowButton => tr('همگام‌سازی با MockAPI', 'Sync with MockAPI');
  String get syncingButton => tr('در حال همگام‌سازی...', 'Syncing...');
  String get apiEndpointLabel => tr('آدرس سرویس MockAPI', 'MockAPI Endpoint');
  String get editEndpointTitle =>
      tr('تنظیم آدرس پایه MockAPI', 'Configure MockAPI Base URL');
  String get resetDefault => tr('بازگردانی پیش‌فرض', 'Reset Default');
  String get resetSampleDataButton =>
      tr('بازنشانی داده‌های نمونه', 'Reset Sample Dataset');
  String get resetSampleDataConfirmTitle =>
      tr('بازنشانی داده‌ها', 'Reset Sample Data?');
  String get resetSampleDataConfirmBody => tr(
        'تمام تغییرات محلی با ۱۲ رکورد نمونه استاندارد جایگزین می‌شوند.',
        'All local records will be replaced with the 12 curated sample students.',
      );
  String get resetSampleSuccess =>
      tr('داده‌های نمونه با موفقیت بازنشانی شدند', 'Sample dataset restored');
  String syncSuccessMessage(int pushed, int pulled) => isPersian
      ? 'همگام‌سازی انجام شد ($pushed ارسال، $pulled دریافت)'
      : 'Sync complete ($pushed pushed, $pulled synced)';
  String get neverSynced => tr('هنوز همگام‌سازی دستی انجام نشده', 'Not manually synced yet');
  String lastSyncedAtLabel(DateTime dt) {
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return isPersian
        ? 'آخرین همگام‌سازی: ${formatDigits('$hh:$mm')}'
        : 'Last synced at $hh:$mm';
  }

  String get developerSection =>
      tr('درباره توسعه‌دهنده و پروژه', 'Developer & Portfolio Info');
  // Enum labels
  String majorLabelFor(AcademicMajor major) {
    return switch (major) {
      AcademicMajor.computerScience => tr('علوم کامپیوتر', 'Computer Science'),
      AcademicMajor.softwareEngineering =>
        tr('مهندسی نرم‌افزار', 'Software Engineering'),
      AcademicMajor.dataScience => tr('علوم داده و هوش مصنوعی', 'Data Science & AI'),
      AcademicMajor.electricalEngineering =>
        tr('مهندسی برق', 'Electrical Engineering'),
      AcademicMajor.industrialEngineering =>
        tr('مهندسی صنایع', 'Industrial Engineering'),
      AcademicMajor.architecture => tr('معماری', 'Architecture'),
    };
  }

  String statusLabelFor(AcademicStatus status) {
    return switch (status) {
      AcademicStatus.active => tr('در حال تحصیل', 'Active'),
      AcademicStatus.graduated => tr('فارغ‌التحصیل', 'Graduated'),
      AcademicStatus.onLeave => tr('مرخصی تحصیلی', 'On Leave'),
      AcademicStatus.probation => tr('مشروط', 'Probation'),
    };
  }

  String standingLabelFor(GpaStanding standing) {
    return switch (standing) {
      GpaStanding.honors => tr('ممتاز', 'Honors'),
      GpaStanding.good => tr('خوب', 'Good'),
      GpaStanding.regular => tr('عادی', 'Regular'),
      GpaStanding.probation => tr('نیازمند توجه', 'Probation'),
    };
  }

  String sortLabelFor(StudentSortOption sort) {
    return switch (sort) {
      StudentSortOption.nameAsc => tr('نام (الف تا ی)', 'Name (A-Z)'),
      StudentSortOption.gpaDesc => tr('بالاترین معدل', 'Highest GPA'),
      StudentSortOption.gpaAsc => tr('کمترین معدل', 'Lowest GPA'),
      StudentSortOption.semesterDesc => tr('بالاترین ترم', 'Highest Semester'),
      StudentSortOption.newestFirst => tr('جدیدترین ثبت', 'Newest Added'),
    };
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'fa' || locale.languageCode == 'en';

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
