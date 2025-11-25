import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/meal_detail.dart';
import 'package:cached_network_image/cached_network_image.dart';

class MealDetailScreen extends StatelessWidget {
  static const routeName = '/meal-detail';

  @override
  Widget build(BuildContext context) {
    final arg = ModalRoute.of(context)!.settings.arguments;
    if (arg == null) {
      return Scaffold(body: Center(child: Text('No meal provided')));
    }
    final meal = arg as MealDetail;

    return Scaffold(
      appBar: AppBar(title: Text(meal.name)),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CachedNetworkImage(imageUrl: meal.thumbnail, height: 220, fit: BoxFit.cover),
            SizedBox(height: 12),
            Text(meal.name, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            SizedBox(height: 6),
            Text('${meal.category} • ${meal.area}', style: TextStyle(color: Colors.grey[700])),
            SizedBox(height: 12),
            Text('Ingredients', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            SizedBox(height: 6),
            ...meal.ingredients.map((map) {
              final ing = map.keys.first;
              final measure = map.values.first;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2.0),
                child: Text('• $ing — $measure'),
              );
            }),
            SizedBox(height: 12),
            Text('Instructions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            SizedBox(height: 6),
            Text(meal.instructions),
            SizedBox(height: 12),
            if (meal.youtube.isNotEmpty)
              ElevatedButton.icon(
                onPressed: () async {
                  final uri = Uri.parse(meal.youtube);
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                },
                icon: Icon(Icons.video_library),
                label: Text('Watch on YouTube'),
              ),
          ],
        ),
      ),
    );
  }
}