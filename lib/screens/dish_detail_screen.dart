import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/dish.dart';
import '../services/api_service.dart';
import 'dish_form_screen.dart';

class DishDetailScreen extends StatelessWidget {
  final Dish dish;

  DishDetailScreen({required this.dish});

  @override
  Widget build(BuildContext context) {
    final ApiService _apiService = ApiService();

    return Scaffold(
      appBar: AppBar(
        title: Text(dish.name),
        actions: [
          IconButton(
            icon: Icon(Icons.edit),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DishFormScreen(dish: dish),
              ),
            ),
          ),
          IconButton(
            icon: Icon(Icons.delete),
            onPressed: () async {
              try {
                await _apiService.deleteDish(dish.id!);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Xóa món ăn thành công')),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Lỗi: $e')),
                );
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (dish.imageUrl != null)
              CachedNetworkImage(
                imageUrl: dish.displayImageUrl ?? '',
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (context, url) => CircularProgressIndicator(),
                errorWidget: (context, url, error) => Icon(Icons.error),
              ),
            SizedBox(height: 16),
            Text(
              dish.name,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            SizedBox(height: 8),
            Text(
              '${dish.price.toStringAsFixed(2)} VNĐ',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: 8),
            if (dish.description != null)
              Text(
                dish.description!,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            SizedBox(height: 8),
            if (dish.category != null)
              Text(
                'Danh mục: ${dish.category!.name}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
          ],
        ),
      ),
    );
  }
}