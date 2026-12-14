/// App identity, links and support details. One place, used everywhere.
class AppConfig {
  const AppConfig._();

  static const String appNameEn = 'Meal Planner & Grocery List';
  static const String appNameAr = 'خطة الوجبات وقائمة التسوق';
  static const String packageName = 'com.roidnet.mealplan.grocerylist';

  static String get packageSuffix =>
      packageName.replaceFirst('com.roidnet.', '');

  static String get privacyPolicyUrl =>
      'https://roidnet-ai.github.io/roidnet-dashboard/legal/app-privacy.html?utm_source=$packageSuffix';
  static String get termsOfUseUrl =>
      'https://roidnet-ai.github.io/roidnet-dashboard/legal/app-terms.html?utm_source=$packageSuffix';
  static String get ourAppsUrl =>
      'https://roidnet.com/links/apps.html?utm_source=$packageSuffix';
  static String get whatsappChannelUrl =>
      'https://roidnet.com/l/wa-channel/?utm_source=$packageSuffix';

  static const String roidnetUrl = 'https://roidnet.com/';
  static const String supportEmail = 'info@roidnet.com';
  static const String developerName = 'RoidNet';
}
