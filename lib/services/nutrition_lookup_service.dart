import 'package:dio/dio.dart';

class NutritionLookupService {
  final Dio _dio = Dio();
  Future<List<Map<String, dynamic>>> searchFood(String query) async {
    if (query.trim().isEmpty) return [];
    try {
      final response = await _dio.get(
        'https://world.openfoodfacts.org/cgi/search.pl',
        queryParameters: {
          'search_terms': query.trim(),
          'search_simple': 1,
          'action': 'process',
          'json': 1,
          'page_size': 10,
          'fields': 'product_name,brands,nutriments',
        },
      );
      final data = response.data;
      if (data is! Map) return [];
      final products = data['products'];
      print(
        'Products received: ${products is List ? products.length : 'Not a list'}',
      );
      if (products is! List) return [];
      for (final product in products.take(3)) {
        print('Product name: ${product['product_name']}');
        print('Nutriments: ${product['nutriments']}');
      }
      final validProducts = products.whereType<Map>().where((product) {
        final name = product['product_name'];
        final nutriments = product['nutriments'];

        print('Checking name: $name');
        print('Name type: ${name.runtimeType}');
        print('Nutriments type: ${nutriments.runtimeType}');

        if (name == null || name.toString().trim().isEmpty) {
          print('Rejected: empty name');
          return false;
        }

        if (nutriments is! Map) {
          print('Rejected: nutriments is not a Map');
          return false;
        }

        final hasNutrition =
            nutriments['energy-kcal_100g'] != null ||
            nutriments['proteins_100g'] != null ||
            nutriments['carbohydrates_100g'] != null ||
            nutriments['fat_100g'] != null;

        print('Has nutrition: $hasNutrition');
        return hasNutrition;
      }).toList();

      return validProducts.map((product) {
        final nutriments = product['nutriments'];
        final nutrition = nutriments is Map ? nutriments : {};
        double getValue(String key) {
          final value = nutrition[key];

          if (value is num) return value.toDouble();

          return double.tryParse(value?.toString() ?? '') ?? 0;
        }

        final calories = getValue('energy-kcal_100g');
        final energyKj = getValue('energy-kj_100g');

        final correctedCalories = calories > 900 && energyKj > 0
            ? energyKj / 4.184
            : calories;
        return {
          'name': product['product_name'] ?? 'Unknown',
          'brand': product['brands'] ?? '',
          'calories': correctedCalories,
          'protein': getValue('proteins_100g'),
          'carbs': getValue('carbohydrates_100g'),
          'fat': getValue('fat_100g'),
        };
      }).toList();
    } catch (e) {
      print('Food search error: $e');
      throw Exception('Food search failed: $e');
    }
  }
}
