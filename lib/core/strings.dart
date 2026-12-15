import 'arabic_plural.dart';

/// The languages this app ships a string table for. The app declares exactly
/// these to the framework, so a language cannot be offered without a table.
const kLocales = ['en', 'ar'];

/// All UI text in English and Arabic. Recipe content lives in assets/data.
class S {
  const S(this.code);

  final String code;
  bool get rtl => code == 'ar';

  static const Map<String, String> _en = {
    'app_name': 'Meal Planner',
    'tagline': 'Dinners for the week, one basket, no thinking at 6pm.',
    'plan_my_week': 'Plan my week',
    'open_last_plan': 'Open last plan',
    'recipes': 'Recipes',
    'pantry': 'Pantry packs',
    'saved_plans': 'Saved plans',
    'no_saved': 'No saved plans yet. Build one and it stays here.',
    'saved_footer': 'The last 10 weeks stay on this device.',
    'plan_options': 'Plan options',
    'delete_plan_ask': 'This plan and its ticks will be deleted.',
    'settings': 'Settings',
    'step_people': 'How many people?',
    'step_people_hint': 'Every quantity in the plan scales to this number.',
    'step_dinners': 'How many dinners?',
    'step_dinners_hint':
        'Three to seven nights. Leftover nights count as dinners.',
    'step_kitchen': 'Which kitchen?',
    'step_kitchen_hint': 'Pick the pantry you actually cook from. It only decides which recipes come first.',
    'step_diet': 'What should the dinners be?',
    'step_diet_hint': 'This keeps the main ingredient you pick, it does not remove it: choosing fish gives you fish dinners, not fish-free ones.',
    'pack_levantine': 'Levantine',
    'pack_gulf': 'Gulf',
    'pack_egyptian': 'Egyptian',
    'pack_turkish': 'Turkish',
    'pack_maghrebi': 'North African',
    'pack_iraqi': 'Iraqi',
    'pack_yemeni': 'Yemeni',
    'pack_none': 'Mixed',
    'pack_levantine_eg': 'Musakhan and fattoush',
    'pack_gulf_eg': 'Kabsa and luqaimat',
    'pack_egyptian_eg': 'Koshari and basbousa',
    'pack_turkish_eg': 'Menemen and kisir',
    'pack_maghrebi_eg': 'Chicken tagine and harira',
    'pack_iraqi_eg': 'Masgouf and dolma',
    'pack_yemeni_eg': 'Saltah and bint al-sahn',
    'pack_none_eg': 'A bit of every kitchen',
    'diet_any': 'No preference',
    'diet_vegetarian': 'Vegetarian',
    'diet_chicken': 'Chicken',
    'diet_fish': 'Fish',
    'leftovers': 'Cook once, eat twice',
    'leftovers_hint': 'Bigger pots cover two nights. Turn it off for a different dinner every night.',
    'next': 'Next',
    'back': 'Back',
    'build': 'Build my week',
    'step_counter': 'Step %1 of %2',
    'your_week': 'Your week',
    'kitchen_short': '%1 of %2 pots come from the %3 kitchen. The rest are from other kitchens, because it has no more dishes that fit a week.',
    'week_summary': '%1 dinners for %2 people',
    'week_summary_skipped': '%1 dinners for %2 people, and no cooking on %3',
    'cook_night': 'Cook',
    'leftover_night': 'Leftovers',
    'serves': 'Serves %1 people',
    'shuffle': 'Shuffle',
    'shuffled': 'New dinners picked for your week.',
    'shuffle_same': 'No other combination fits this plan yet.',
    'ad_label': 'Ad',
    'rewarded_entry': 'Watch a video to open a locked recipe',
    'swap_recipe': 'Swap recipe',
    'skip_night': 'No cooking this night',
    'restore_night': 'Cook it after all',
    'choose_recipe': 'Pick another dinner',
    'no_other_recipe': 'No other recipe fits this plan.',
    'no_cook': 'No cooking',
    'grocery': 'Grocery list',
    'start_over': 'Start over',
    'view_recipe': 'Open recipe',
    'plan_saved': 'Plan saved',
    'grocery_title': 'One basket',
    'grocery_sub': 'Everything for this week, grouped by aisle.',
    'picked': '%1 of %2 picked',
    'add_own': 'Anything else you need?',
    'only_left': 'Only what is left',
    'add_item_hint': 'For example: coffee, kitchen paper',
    'add': 'Add',
    'cancel': 'Cancel',
    'my_extras': 'My own items',
    'recent_items': 'You added before',
    'remove': 'Remove',
    'rename': 'Rename',
    'save': 'Save',
    'rename_hint': 'Long-press an item of your own to rename it',
    'clear': 'Clear ticks',
    'share': 'Share list',
    'copy': 'Copy list',
    'copied': 'List copied',
    'staple_title': 'Check your pantry first',
    'staple_hint': 'Pantry staples in your pack. Tick what you already have so you do not buy it again.',
    'aisle_produce': 'Produce',
    'aisle_meat': 'Meat and fish',
    'aisle_dairy': 'Dairy and eggs',
    'aisle_pantry': 'Pantry',
    'aisle_spices': 'Spices',
    'aisle_bakery': 'Bread',
    'aisle_frozen': 'Frozen',
    'aisle_other': 'Other',
    'recipes_title': 'Recipes',
    'search': 'Search recipes',
    'all': 'All',
    'filter_fav': 'Favorites',
    'filter_quick': 'Fast',
    'filter_veg': 'Veggie',
    'filter_batch': 'Leftovers',
    'no_results': 'No recipe matches that.',
    'no_fav':
        'No favorites yet. Open a recipe and tap the heart to keep it here.',
    'in_plan': 'In this week\'s plan',
    'ingredients': 'Ingredients',
    'steps': 'Method',
    'cook_now': 'Start cooking',
    'done': 'Done',
    'tips': 'Tip',
    'leftover_note': 'Leftovers',
    'subs': 'If you are missing something',
    'allergens': 'Contains',
    'prep': 'Prep %1 min',
    'cook': 'Cook %1 min',
    'prep_label': 'Prep',
    'cook_label': 'Cook',
    'easy': 'Easy',
    'medium': 'Medium',
    'hard': 'Needs patience',
    'scaled': 'Scaled for %1',
    'servings_label': 'Servings',
    'step_uses': 'This step uses',
    'next_up': 'Next up',
    'last_step': 'Last step',
    'timer_start': 'Start timer',
    'timer_stop': 'Stop timer',
    'timer_done': "Time's up",
    'pantry_title': 'Pantry packs',
    'pantry_sub':
        'What a working kitchen keeps, and what to use when you run out.',
    'missing': 'If you have no %1',
    'for_recipes': 'Used in %1 recipes',
    'settings_title': 'Settings',
    'language': 'Language',
    'lang_en': 'English',
    'lang_ar': 'Arabic',
    'open_failed': 'Nothing opened. You can copy this instead:',
    'disclaimer_title': 'Before you cook',
    'disclaimer': 'This app is a cooking planner. It is not medical, nutritional or dietary advice, and it does not check allergies for you. Recipes are original to this app. Always cook meat, poultry, eggs and fish to safe internal temperatures, and read ingredient labels if anyone at the table has an allergy.',
    'about': 'About',
    'version': 'Version',
    'rate': 'Rate the app',
    'share_app': 'Share the app',
    'share_text': 'Meal planning made simple:',
    'more_apps': 'More apps from RoidNet',
    'channel': 'Our apps channel (WhatsApp)',
    'privacy': 'Privacy policy',
    'terms': 'Terms of use',
    'contact': 'Contact us',
    'developed': 'Developed by RoidNet',
    'press_back': 'Press back again to exit',
    'delete_plan': 'Delete',
    'week_of': 'Week of %1',
    'qty_title': 'Quantity',
    'qty_hint': 'What you actually need, in the same unit',
    'qty_reset': 'Back to the calculated amount',
    'remove_from_list': 'Remove from this list',
    'removed_items': 'Removed',
    'fewer': 'Fewer',
    'more': 'More',
  };

  static const Map<String, String> _ar = {
    'app_name': 'خطة الوجبات',
    'tagline':
        'عشاء الأسبوع كله، سلة تسوق واحدة، وبلا تفكير عند السادسة مساءً.',
    'plan_my_week': 'خطّط وجبات الأسبوع',
    'open_last_plan': 'افتح آخر خطة',
    'recipes': 'الوصفات',
    'pantry': 'مؤونة المطبخ',
    'saved_plans': 'خطط محفوظة',
    'no_saved': 'لم تحفظ أي خطة بعد. ستظهر خطتك هنا بعد إعدادها.',
    'saved_footer': 'تبقى آخر 10 أسابيع على هذا الجهاز.',
    'plan_options': 'خيارات الخطة',
    'delete_plan_ask': 'ستُحذف هذه الخطة وعلاماتها.',
    'settings': 'الإعدادات',
    'step_people': 'كم شخصًا؟',
    'step_people_hint': 'كل كمية في الخطة تتغير حسب هذا العدد.',
    'step_dinners': 'كم ليلة تريد أن تخطّط لها؟',
    'step_dinners_hint': 'اختر من ثلاث إلى سبع ليالٍ. يشمل العدد الليالي التي ستقدّم فيها بواقي العشاء.',
    'step_kitchen': 'أي مطبخ تفضّل؟',
    'step_kitchen_hint': 'سنقترح أولًا وصفات من المطبخ الذي تختاره.',
    'step_diet': 'على أي شيء تُبنى الوجبات؟',
    'step_diet_hint': 'الخيار يُبقي المكوّن الأساسي الذي تختاره ولا يستبعده: اختيار السمك يعطيك عشاء سمك لا عشاءً بلا سمك.',
    'pack_levantine': 'شامي',
    'pack_gulf': 'خليجي',
    'pack_egyptian': 'مصري',
    'pack_turkish': 'تركي',
    'pack_maghrebi': 'مغاربي',
    'pack_iraqi': 'عراقي',
    'pack_yemeni': 'يمني',
    'pack_none': 'متنوّع',
    'pack_levantine_eg': 'مسخّن وفتوش',
    'pack_gulf_eg': 'كبسة ولقيمات',
    'pack_egyptian_eg': 'كشري وبسبوسة',
    'pack_turkish_eg': 'منمن وكسير',
    'pack_maghrebi_eg': 'طاجين الدجاج وحريرة',
    'pack_iraqi_eg': 'مسگوف ودولمة',
    'pack_yemeni_eg': 'سلتة وبنت الصحن',
    'pack_none_eg': 'من كل مطبخ',
    'diet_any': 'بلا تفضيل',
    'diet_vegetarian': 'نباتي',
    'diet_chicken': 'دجاج',
    'diet_fish': 'سمك',
    'leftovers': 'اطبخ مرة وكُل مرتين',
    'leftovers_hint': 'حضّر كمية تكفي ليلتين. أوقف هذا الخيار إذا أردت طبقًا مختلفًا كل ليلة.',
    'next': 'التالي',
    'back': 'رجوع',
    'build': 'جهّز خطة الأسبوع',
    'step_counter': 'الخطوة %1 من %2',
    'your_week': 'أسبوعك',
    'kitchen_short': '%1 من %2 أطباق من مطبخ «%3»، والباقي من مطابخ أخرى لأن هذا المطبخ لا يحمل أطباقًا تكفي أسبوعًا.',
    'week_summary': 'الوجبات: %1، عدد الأشخاص: %2',
    'week_summary_skipped': '%1 وجبات لـ %2 أشخاص، وبلا طبخ في %3',
    'night_one': 'ليلة واحدة',
    'night_two': 'ليلتين',
    'cook_night': 'اطبخ',
    'leftover_night': 'بواقي',
    'serves': 'يكفي %1 أشخاص',
    'shuffle': 'بدّل',
    'shuffled': 'اخترنا وجبات جديدة لأسبوعك.',
    'shuffle_same': 'لا توجد تركيبة أخرى مناسبة لهذه الخطة بعد.',
    'ad_label': 'إعلان',
    'rewarded_entry': 'شاهد فيديو لفتح وصفة مقفلة',
    'swap_recipe': 'استبدال الوصفة',
    'skip_night': 'لا طبخ هذه الليلة',
    'restore_night': 'أعدها إلى الخطة',
    'choose_recipe': 'اختر عشاءً آخر',
    'no_other_recipe': 'لا توجد وصفة أخرى مناسبة لهذه الخطة.',
    'no_cook': 'لا طبخ',
    'grocery': 'قائمة التسوق',
    'start_over': 'من جديد',
    'view_recipe': 'افتح الوصفة',
    'plan_saved': 'حُفظت الخطة',
    'grocery_title': 'سلة واحدة',
    'grocery_sub': 'كل ما يحتاجه هذا الأسبوع، مرتبًا حسب القسم.',
    'picked': 'تم تجهيز %1 من أصل %2',
    'add_own': 'هل تحتاج شيئًا آخر؟',
    'only_left': 'المتبقي فقط',
    'add_item_hint': 'مثل: قهوة، ورق مطبخ',
    'add': 'أضف',
    'cancel': 'إلغاء',
    'my_extras': 'إضافاتي',
    'recent_items': 'أضفتها سابقًا',
    'remove': 'حذف',
    'rename': 'أعد التسمية',
    'save': 'احفظ',
    'rename_hint': 'اضغط مطوّلًا على إضافة من إضافاتك لتغيير اسمها',
    'clear': 'امسح العلامات',
    'share': 'شارك القائمة',
    'copy': 'انسخ القائمة',
    'copied': 'نُسخت القائمة',
    'staple_title': 'افحص مؤونتك أولًا',
    'staple_hint': 'ضع علامة على ما لديك في البيت حتى لا تشتريه مرة أخرى.',
    'aisle_produce': 'خضار وفواكه',
    'aisle_meat': 'لحوم وسمك',
    'aisle_dairy': 'ألبان وبيض',
    'aisle_pantry': 'مؤونة',
    'aisle_spices': 'بهارات',
    'aisle_bakery': 'خبز',
    'aisle_frozen': 'مجمّدات',
    'aisle_other': 'أخرى',
    'recipes_title': 'الوصفات',
    'search': 'ابحث في الوصفات',
    'all': 'الكل',
    'filter_fav': 'المفضلة',
    'filter_quick': 'سريعة',
    'filter_veg': 'نباتي',
    'filter_batch': 'يكفي ليلتين',
    'no_results': 'لا وصفة تطابق ذلك.',
    'no_fav': 'لا مفضلة بعد. افتح وصفة واضغط القلب لتبقى هنا.',
    'in_plan': 'في خطة هذا الأسبوع',
    'ingredients': 'المقادير',
    'steps': 'الطريقة',
    'cook_now': 'ابدأ الطهي',
    'done': 'تم',
    'tips': 'نصيحة',
    'leftover_note': 'البواقي',
    'subs': 'إذا نقصك شيء',
    'allergens': 'يحتوي',
    'prep': 'التحضير %1 د',
    'cook': 'الطهي %1 د',
    'prep_label': 'التحضير',
    'cook_label': 'الطهي',
    'easy': 'سهل',
    'medium': 'متوسط',
    'hard': 'يحتاج صبرًا',
    'scaled': 'عدد الحصص: %1',
    'servings_label': 'عدد الحصص',
    'step_uses': 'هذه الخطوة تستخدم',
    'next_up': 'بعدها',
    'last_step': 'آخر خطوة',
    'timer_start': 'ابدأ المؤقّت',
    'timer_stop': 'أوقف المؤقّت',
    'timer_done': 'انتهى الوقت',
    'pantry_title': 'مؤونة المطبخ',
    'pantry_sub':
        'مكوّنات أساسية للمطبخ الشامي والخليجي، وبدائل لما لا يتوفّر منها.',
    'missing': 'إذا لم يتوفر %1',
    'for_recipes': 'عدد الوصفات التي تستخدمه: %1',
    'settings_title': 'الإعدادات',
    'language': 'اللغة',
    'lang_en': 'الإنجليزية',
    'lang_ar': 'العربية',
    'open_failed': 'لم يُفتح شيء. يمكنك نسخ هذا بدلًا من ذلك:',
    'disclaimer_title': 'قبل أن تطبخ',
    'disclaimer': 'هذا التطبيق منظّم طبخ. ليس نصيحة طبية أو غذائية، ولا يفحص الحساسية عنك. الوصفات أصلية لهذا التطبيق. اطبخ اللحم والدجاج والبيض والسمك دائمًا حتى حرارة آمنة، واقرأ مكونات العلب إذا كان لدى أحد على الطاولة حساسية.',
    'about': 'حول',
    'version': 'الإصدار',
    'rate': 'قيّم التطبيق',
    'share_app': 'شارك التطبيق',
    'share_text': 'تخطيط الوجبات ببساطة:',
    'more_apps': 'المزيد من تطبيقات رويد نت',
    'channel': 'قناة تطبيقاتنا (واتساب)',
    'privacy': 'سياسة الخصوصية',
    'terms': 'شروط الاستخدام',
    'contact': 'تواصل معنا',
    'developed': 'تطوير رويد نت',
    'press_back': 'اضغط رجوع مرة أخرى للخروج',
    'delete_plan': 'حذف',
    'week_of': 'أسبوع %1',
    'qty_title': 'الكمية',
    'qty_hint': 'ما تحتاجه فعلًا، بالوحدة نفسها',
    'qty_reset': 'ارجع للكمية المحسوبة',
    'remove_from_list': 'أزل من هذه القائمة',
    'removed_items': 'أزلت',
    'fewer': 'أقل',
    'more': 'أكثر',
  };

  /// Latin digits (0-9) in every language, Arabic included (Muhammad's
  /// rule, 2026-12-15). Any Arabic-Indic digit arriving inside content is
  /// converted, so no screen can show the two systems side by side.
  String digits(Object value) => value.toString().split('').map((c) {
    final unit = c.codeUnitAt(0);
    return (unit >= 0x660 && unit <= 0x669)
        ? '${unit - 0x660}'
        : (unit >= 0x6F0 && unit <= 0x6F9 ? '${unit - 0x6F0}' : c);
  }).join();

  /// Minutes as a phrase, with the noun agreeing with the number: دقيقة واحدة,
  /// دقيقتان, 4 دقائق, 11 دقيقة.
  String minutes(int n) => rtl
      ? arCount(
          n,
          one: 'دقيقة واحدة',
          two: 'دقيقتان',
          few: 'دقائق',
          many: 'دقيقة',
        )
      : '$n min';

  /// How many recipes the list is showing. The noun agrees with the number,
  /// so 53 takes the singular and 5 would take the plural.
  String recipeCount(int n) => rtl
      ? arCount(n, one: 'وصفة واحدة', two: 'وصفتان', few: 'وصفات', many: 'وصفة')
      : '$n ${n == 1 ? 'recipe' : 'recipes'}';

  /// What a saved plan asks of you, in one line: how much shopping it is.
  String basketLine(int n) => rtl
      ? '${arCount(n, one: 'صنف واحد', two: 'صنفان', few: 'أصناف', many: 'صنفًا')} للتسوق'
      : '$n ${n == 1 ? 'item' : 'items'} to buy';

  /// The summary above the week. It counts dinners that are actually cooked:
  /// a night the person skipped says so, instead of the line claiming five
  /// dinners while one card says there is no cooking.
  String weekSummaryLine(int planned, int people, int skipped) {
    if (skipped <= 0) return weekSummary(planned, people);
    final cooked = planned - skipped;
    final nights = rtl
        ? arCount(
            skipped,
            one: t('night_one'),
            two: t('night_two'),
            few: 'ليالٍ',
            many: 'ليلة',
          )
        : skipped == 1
        ? 'one night'
        : '$skipped nights';
    return f('week_summary_skipped', [digits(cooked), digits(people), nights]);
  }

  String weekSummary(int meals, int people) {
    if (!rtl) return f('week_summary', ['$meals', '$people']);
    if (meals >= 3 && meals <= 10 && people >= 3 && people <= 10) {
      return '${digits(meals)} وجبات لـ ${digits(people)} أشخاص';
    }
    return rtl
        ? f('week_summary', [digits(meals), digits(people)])
        : f('week_summary', ['$meals', '$people']);
  }

  /// Every Arabic string, for the spelling guard in the tests.
  static Map<String, String> get bank => _ar;

  /// The tables, keyed by the code the app declares. One map, so the list of
  /// languages and the strings behind them cannot drift apart: a test checks
  /// kTables.keys against kLocales.
  static const Map<String, Map<String, String>> tables = {'en': _en, 'ar': _ar};

  /// Every string in one language. Used by the punctuation sweep, which has
  /// to read the real table rather than guess at the source text.
  static Map<String, String> all(String code) => tables[code] ?? _en;

  String t(String key) => tables[code]?[key] ?? _en[key] ?? key;

  /// Replaces %1, %2, %3 placeholders in order.
  String f(String key, List<String> values) {
    var text = t(key);
    for (var i = 0; i < values.length; i++) {
      text = text.replaceAll('%${i + 1}', digits(values[i]));
    }
    return text;
  }

  String aisle(String id) => t('aisle_$id');

  String difficulty(String id) => t(id);
}
