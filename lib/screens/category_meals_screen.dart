import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/meal_summary.dart';
import '../widgets/meal_card.dart';
import '../widgets/search_bar.dart';
import 'meal_detail_screen.dart';

class CategoryMealsScreen extends StatefulWidget {
  static const routeName = '/category-meals';

  @override
  _CategoryMealsScreenState createState() => _CategoryMealsScreenState();
}

class _CategoryMealsScreenState extends State<CategoryMealsScreen> {
  final ApiService api = ApiService();
  List<MealSummary> meals = [];
  List<MealSummary> filtered = [];
  bool loading = true;
  String category = '';
  String query = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final arg = ModalRoute.of(context)!.settings.arguments;
    if (arg is String) {
      category = arg;
      _loadMeals();
    }
  }

  Future<void> _loadMeals() async {
    setState(() => loading = true);
    try {
      final m = await api.fetchMealsByCategory(category);
      setState(() {
        meals = m;
        filtered = m;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error loading meals')),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> _onSearch(String q) async {
    setState(() => query = q);
    if (q.trim().isEmpty) {
      setState(() => filtered = meals);
      return;
    }
    final results = await api.searchMeals(q);
    final ids = meals.map((e) => e.id).toSet();
    setState(() {
      filtered = results.where((r) => ids.contains(r.id)).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('$category Meals'),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          SimpleSearchBar(onChanged: _onSearch, hint: 'Search in $category'),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: GridView.builder(
                itemCount: filtered.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 1.0,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemBuilder: (ctx, i) {
                  final meal = filtered[i];
                  return MealCard(
                    meal: meal,
                    onTap: () async {
                      final detail = await api.fetchMealDetail(meal.id);
                      if (detail != null) {
                        Navigator.pushNamed(
                          context,
                          MealDetailScreen.routeName,
                          arguments: detail,
                        );
                      }
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}