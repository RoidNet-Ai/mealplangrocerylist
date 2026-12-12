/// App identity, links and support details. One place, used everywhere.
class AppConfig {
  const AppConfig._();

  static const String appNameEn = 'Meal Planner & Grocery List';
  static const String appNameAr = 'خطة الوجبات وقائمة التسوق';
  static const String packageName = 'com.roidnet.mealplan.grocerylist';

  static String get packageSuffix =>
      packageName.replaceFirst('com.roidnet.', '');

  static String get privacyPolicyUrl =>
      'https://roidnet.com/links/app-privacy.html?utm_source=$packageSuffix';
  static String get termsOfUseUrl =>
      'https://roidnet.com/links/app-terms.html?utm_source=$packageSuffix';
  static String get ourAppsUrl =>
      'https://roidnet.com/links/apps.html?utm_source=$packageSuffix';
  static String get whatsappChannelUrl =>
      'https://roidnet.com/l/wa-channel/?utm_source=$packageSuffix';

  static const String roidnetUrl = 'https://roidnet.com/';
  static const String supportEmail = 'info@roidnet.com';
  static const String developerName = 'RoidNet';
  static const String whatsappNumber = '+963933025098';
  static const String contactPhone = '+963 933 025 098';

  static String whatsappUrl(String languageCode) {
    final isArabic = languageCode == 'ar';
    final appName = isArabic ? appNameAr : appNameEn;
    final message = isArabic
        ? 'السلام عليكم، أنا قادم من تطبيق ($appName) ولدي سؤال.'
        : 'Hello, I am coming from the ($appName) app and I have a question.';
    return 'https://wa.me/${whatsappNumber.replaceAll('+', '')}'
        '?text=${Uri.encodeComponent(message)}';
  }
}
