import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/category.dart';
import '../widgets/category_card.dart';
import '../widgets/search_bar.dart';
import 'category_meals_screen.dart';
import 'meal_detail_screen.dart';

class CategoriesScreen extends StatefulWidget {
  @override
  _CategoriesScreenState createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final ApiService api = ApiService();
  List<Category> all = [];
  List<Category> filtered = [];
  bool loading = true;
  String query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    try {
      final cats = await api.fetchCategories();
      setState(() {
        all = cats;
        filtered = cats;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error loading categories')),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  void _onSearch(String q) {
    setState(() {
      query = q;
      filtered = all
          .where((c) => c.name.toLowerCase().contains(q.toLowerCase()))
          .toList();
    });
  }

  Future<void> _openRandom() async {
    final meal = await api.fetchRandomMeal();
    if (meal != null) {
      Navigator.pushNamed(
        context,
        MealDetailScreen.routeName,
        arguments: meal,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        actions: [
          IconButton(
            icon: const Icon(Icons.casino),
            tooltip: 'Random recipe',
            onPressed: _openRandom,
          )
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          SimpleSearchBar(
            onChanged: _onSearch,
            hint: 'Search categories',
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: GridView.builder(
                itemCount: filtered.length,
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 1.0,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemBuilder: (ctx, i) {
                  final c = filtered[i];
                  return CategoryCard(
                    category: c,
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        CategoryMealsScreen.routeName,
                        arguments: c.name,
                      );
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