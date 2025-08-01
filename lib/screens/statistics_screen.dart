import 'package:flutter/material.dart';
import '../services/api_service.dart';

class StatisticsScreen extends StatelessWidget {
  final ApiService _apiService = ApiService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Thống kê')),
      body: FutureBuilder<List<dynamic>>(
        future: Future.wait([
          _apiService.getDishes(),
          _apiService.getCategories(),
        ]),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }

          final dishes = snapshot.data![0] as List<dynamic>;
          final categories = snapshot.data![1] as List<dynamic>;

          return Padding(
            padding: EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tổng số món ăn: ${dishes.length}', style: Theme.of(context).textTheme.titleLarge),
                SizedBox(height: 8),
                Text('Tổng số danh mục: ${categories.length}', style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
          );
        },
      ),
    );
  }
}