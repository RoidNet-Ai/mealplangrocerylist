/// Data model for the meal planner content: ingredients, recipes, pantry packs
/// and substitution cards. Content is original to this app and ships as JSON
/// in assets/data so the library can grow without touching widget code.
library;

class IngredientInfo {
  const IngredientInfo({
    required this.id,
    required this.en,
    required this.ar,
    required this.aisle,
  });

  final String id;
  final String en;
  final String ar;
  final String aisle;

  String name(String lang) => lang == 'ar' ? ar : en;

  factory IngredientInfo.fromJson(String id, Map<String, dynamic> json) {
    return IngredientInfo(
      id: id,
      en: json['en'] as String,
      ar: json['ar'] as String,
      aisle: json['aisle'] as String,
    );
  }
}

class RecipeIngredient {
  const RecipeIngredient({
    required this.ingredientId,
    required this.qty,
    required this.unit,
  });

  final String ingredientId;
  final double qty;
  final String unit;

  factory RecipeIngredient.fromJson(Map<String, dynamic> json) {
    return RecipeIngredient(
      ingredientId: json['id'] as String,
      qty: (json['qty'] as num).toDouble(),
      unit: json['unit'] as String,
    );
  }
}

class Recipe {
  const Recipe({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.descEn,
    required this.descAr,
    required this.cuisine,
    required this.tags,
    required this.baseServings,
    required this.covers,
    required this.prepMin,
    required this.cookMin,
    required this.difficulty,
    required this.ingredients,
    required this.stepsEn,
    required this.stepsAr,
    required this.tipsEn,
    required this.tipsAr,
    required this.leftoverEn,
    required this.leftoverAr,
    required this.allergens,
    this.safetyEn = '',
    this.safetyAr = '',
  });

  final String id;
  final String nameEn;
  final String nameAr;
  final String descEn;
  final String descAr;
  final String cuisine;
  final List<String> tags;
  final int baseServings;

  /// 1 when the pot is one dinner, 2 when the same pot also covers tomorrow.
  final int covers;
  final int prepMin;
  final int cookMin;
  final String difficulty;
  final List<RecipeIngredient> ingredients;
  final List<String> stepsEn;
  final List<String> stepsAr;
  final String tipsEn;
  final String tipsAr;
  final String leftoverEn;
  final String leftoverAr;
  final List<String> allergens;
  final String safetyEn;
  final String safetyAr;

  String cookSafety(String lang) => lang == 'ar' ? safetyAr : safetyEn;

  String name(String lang) => lang == 'ar' ? nameAr : nameEn;
  String description(String lang) => lang == 'ar' ? descAr : descEn;
  String tips(String lang) => lang == 'ar' ? tipsAr : tipsEn;
  String leftover(String lang) => lang == 'ar' ? leftoverAr : leftoverEn;
  List<String> steps(String lang) => lang == 'ar' ? stepsAr : stepsEn;
  bool hasTag(String tag) => tags.contains(tag);
  int get totalMin => prepMin + cookMin;

  factory Recipe.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> localized(String key) =>
        json[key] as Map<String, dynamic>;
    return Recipe(
      id: json['id'] as String,
      nameEn: localized('name')['en'] as String,
      nameAr: localized('name')['ar'] as String,
      descEn: localized('desc')['en'] as String,
      descAr: localized('desc')['ar'] as String,
      cuisine: json['cuisine'] as String,
      tags: (json['tags'] as List<dynamic>).cast<String>(),
      baseServings: json['baseServings'] as int,
      covers: json['covers'] as int,
      prepMin: json['prepMin'] as int,
      cookMin: json['cookMin'] as int,
      difficulty: json['difficulty'] as String,
      ingredients: (json['ingredients'] as List<dynamic>)
          .map((e) => RecipeIngredient.fromJson(e as Map<String, dynamic>))
          .toList(),
      stepsEn: (localized('steps')['en'] as List<dynamic>).cast<String>(),
      stepsAr: (localized('steps')['ar'] as List<dynamic>).cast<String>(),
      tipsEn: localized('tips')['en'] as String,
      tipsAr: localized('tips')['ar'] as String,
      leftoverEn: localized('leftover')['en'] as String,
      leftoverAr: localized('leftover')['ar'] as String,
      safetyEn:
          (json['cookSafety'] as Map<String, dynamic>?)?['en'] as String? ?? '',
      safetyAr:
          (json['cookSafety'] as Map<String, dynamic>?)?['ar'] as String? ?? '',
      allergens: (json['allergens'] as List<dynamic>).cast<String>(),
    );
  }
}

class PantryItem {
  const PantryItem({
    required this.ingredientId,
    required this.noteEn,
    required this.noteAr,
  });

  final String ingredientId;
  final String noteEn;
  final String noteAr;

  String note(String lang) => lang == 'ar' ? noteAr : noteEn;
}

class PantryPack {
  const PantryPack({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.introEn,
    required this.introAr,
    required this.items,
  });

  final String id;
  final String nameEn;
  final String nameAr;
  final String introEn;
  final String introAr;
  final List<PantryItem> items;

  String name(String lang) => lang == 'ar' ? nameAr : nameEn;
  String intro(String lang) => lang == 'ar' ? introAr : introEn;

  factory PantryPack.fromJson(Map<String, dynamic> json) {
    final name = json['name'] as Map<String, dynamic>;
    final intro = json['intro'] as Map<String, dynamic>;
    return PantryPack(
      id: json['id'] as String,
      nameEn: name['en'] as String,
      nameAr: name['ar'] as String,
      introEn: intro['en'] as String,
      introAr: intro['ar'] as String,
      items: (json['items'] as List<dynamic>).map((e) {
        final item = e as Map<String, dynamic>;
        final note = item['note'] as Map<String, dynamic>;
        return PantryItem(
          ingredientId: item['id'] as String,
          noteEn: note['en'] as String,
          noteAr: note['ar'] as String,
        );
      }).toList(),
    );
  }
}

class Substitution {
  const Substitution({
    required this.missingEn,
    required this.missingAr,
    required this.useEn,
    required this.useAr,
    required this.forIngredientIds,
  });

  final String missingEn;
  final String missingAr;
  final String useEn;
  final String useAr;
  final List<String> forIngredientIds;

  String missing(String lang) => lang == 'ar' ? missingAr : missingEn;
  String use(String lang) => lang == 'ar' ? useAr : useEn;

  factory Substitution.fromJson(Map<String, dynamic> json) {
    final missing = json['missing'] as Map<String, dynamic>;
    final use = json['use'] as Map<String, dynamic>;
    return Substitution(
      missingEn: missing['en'] as String,
      missingAr: missing['ar'] as String,
      useEn: use['en'] as String,
      useAr: use['ar'] as String,
      forIngredientIds: (json['for'] as List<dynamic>).cast<String>(),
    );
  }
}
