/// App identity, links and support details. One place, used everywhere.
class AppConfig {
  const AppConfig._();

  static const String appNameEn = 'Meal Plan & Grocery List';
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
  static const String roidnetUrl = 'https://roidnet.com/';
  static const String supportEmail = 'info@roidnet.com';

  /// The one contact number: the Syrian WhatsApp number. It is only ever
  /// used inside the wa.me link behind the WhatsApp button; it is never
  /// shown as text anywhere in the app, screenshots or listings.
  static const String whatsappNumber = '+963933025098';

  /// WhatsApp chat link with the fleet's development-inquiry message.
  static String getWhatsappUrl({required bool ar}) {
    final message = ar
        ? 'السلام عليكم، أنا قادم من تطبيق $appNameAr وأرغب في الاستفسار عن خدمات تطوير التطبيقات مخصصة.'
        : 'Hello, I am coming from $appNameEn app and I want to inquire about custom app development services.';
    final digits = whatsappNumber.replaceAll('+', '');
    return 'https://wa.me/$digits?text=${Uri.encodeComponent(message)}';
  }
  static const String appStoreId = '6847136706';
  static const String developerName = 'RoidNet';
}
