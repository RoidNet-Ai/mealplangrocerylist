/// App identity, links and support details. One place, used everywhere.
class AppConfig {
  const AppConfig._();

  static const String appNameEn = 'Meal Planner & Grocery List';
  static const String appNameAr = 'خطة الوجبات وقائمة التسوق';
  static const String packageName = 'com.roidnet.mealplan.grocerylist';

  static String get packageSuffix =>
      packageName.replaceFirst('com.roidnet.', '');

  static String get privacyPolicyUrl =>
      'https://roidnet.com/links/app-privacy.html';
  static String get termsOfUseUrl =>
      'https://roidnet.com/links/app-terms.html';
  static String get ourAppsUrl =>
      'https://roidnet.com/links/apps.html?utm_source=$packageSuffix';
  static String get whatsappChannelUrl =>
      'https://roidnet.com/l/wa-channel/?utm_source=$packageSuffix';

  static const String roidnetUrl = 'https://roidnet.com/';
  static const String supportEmail = 'info@roidnet.com';
  static const String supportPhone = '+905510185488';
  static const String appStoreId = '6847136706';
  static const String developerName = 'RoidNet';
}
