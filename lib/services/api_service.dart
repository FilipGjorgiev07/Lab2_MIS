import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category.dart';
import '../models/meal_summary.dart';
import '../models/meal_detail.dart';

class ApiService {
  static const String base = 'https://www.themealdb.com/api/json/v1/1';

  Future<List<Category>> fetchCategories() async {
    final url = Uri.parse('$base/categories.php');
    final resp = await http.get(url);
    if (resp.statusCode == 200) {
      final js = json.decode(resp.body) as Map<String, dynamic>;
      final list = (js['categories'] as List<dynamic>);
      return list.map((e) => Category.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load categories');
    }
  }

  Future<List<MealSummary>> fetchMealsByCategory(String category) async {
    final url = Uri.parse('$base/filter.php?c=${Uri.encodeComponent(category)}');
    final resp = await http.get(url);
    if (resp.statusCode == 200) {
      final js = json.decode(resp.body) as Map<String, dynamic>;
      final list = js['meals'] as List<dynamic>?;
      if (list == null) return [];
      return list.map((e) => MealSummary.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load meals for $category');
    }
  }

  Future<List<MealSummary>> searchMeals(String query) async {
    final url = Uri.parse('$base/search.php?s=${Uri.encodeComponent(query)}');
    final resp = await http.get(url);
    if (resp.statusCode == 200) {
      final js = json.decode(resp.body) as Map<String, dynamic>;
      final list = js['meals'] as List<dynamic>?;
      if (list == null) return [];
      return list.map((e) => MealSummary.fromJson(e)).toList();
    } else {
      throw Exception('Failed to search meals');
    }
  }

  Future<MealDetail?> fetchMealDetail(String id) async {
    final url = Uri.parse('$base/lookup.php?i=${Uri.encodeComponent(id)}');
    final resp = await http.get(url);
    if (resp.statusCode == 200) {
      final js = json.decode(resp.body) as Map<String, dynamic>;
      final list = js['meals'] as List<dynamic>?;
      if (list == null || list.isEmpty) return null;
      return MealDetail.fromJson(list[0] as Map<String, dynamic>);
    } else {
      throw Exception('Failed to get meal detail');
    }
  }

  Future<MealDetail?> fetchRandomMeal() async {
    final url = Uri.parse('$base/random.php');
    final resp = await http.get(url);
    if (resp.statusCode == 200) {
      final js = json.decode(resp.body) as Map<String, dynamic>;
      final list = js['meals'] as List<dynamic>?;
      if (list == null || list.isEmpty) return null;
      return MealDetail.fromJson(list[0] as Map<String, dynamic>);
    } else {
      throw Exception('Failed to fetch random meal');
    }
  }
}