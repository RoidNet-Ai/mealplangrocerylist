import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import 'models.dart';

/// Loads the bundled recipe library once and exposes lookups by id.
class ContentRepository {
  ContentRepository._({
    required this.recipes,
    required this.ingredients,
    required this.packs,
    required this.substitutions,
  });

  final List<Recipe> recipes;
  final Map<String, IngredientInfo> ingredients;
  final List<PantryPack> packs;
  final List<Substitution> substitutions;

  late final Map<String, Recipe> _byId = {for (final r in recipes) r.id: r};

  Recipe? recipe(String id) => _byId[id];

  IngredientInfo ingredient(String id) =>
      ingredients[id] ??
      IngredientInfo(id: id, en: id, ar: id, aisle: 'other');

  List<Substitution> substitutionsFor(String ingredientId) => substitutions
      .where((s) => s.forIngredientIds.contains(ingredientId))
      .toList();

  static Future<ContentRepository> load() async {
    final recipesJson =
        jsonDecode(await rootBundle.loadString('assets/data/recipes_all.json'))
            as List<dynamic>;
    final ingredientsJson =
        jsonDecode(await rootBundle.loadString('assets/data/ingredients.json'))
            as Map<String, dynamic>;
    final pantryJson =
        jsonDecode(await rootBundle.loadString('assets/data/pantry.json'))
            as Map<String, dynamic>;

    return ContentRepository._(
      recipes: recipesJson
          .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
      ingredients: ingredientsJson.map(
        (id, value) =>
            MapEntry(id, IngredientInfo.fromJson(id, value as Map<String, dynamic>)),
      ),
      packs: (pantryJson['packs'] as List<dynamic>)
          .map((e) => PantryPack.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
      substitutions: (pantryJson['substitutions'] as List<dynamic>)
          .map((e) => Substitution.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }
}
