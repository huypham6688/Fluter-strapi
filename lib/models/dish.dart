import 'category.dart';

class Dish {
  final int? id;
  final String name;
  final String? description;
  final double price;
  final String? imageUrl;
  final Category? category;

  Dish({
    this.id,
    required this.name,
    this.description,
    required this.price,
    this.imageUrl,
    this.category,
  });

  factory Dish.fromJson(Map<String, dynamic> json) {
    try {
      print('🔍 Parsing Dish JSON: $json');

      final id = json['id'];
      final name = json['name'];
      final description = json['description'];
      final price = json['price'];

      if (name == null || price == null) {
        throw Exception('Missing required fields (name, price) in Dish JSON');
      }

      String? imageUrl;
      final imageData = json['image'];
      if (imageData != null) {
        print('🖼️ Processing image data: $imageData');
        if (imageData is String) {
          imageUrl = imageData;
        } else if (imageData is List && imageData.isNotEmpty) {
          final firstImage = imageData[0];
          if (firstImage is Map && firstImage['url'] != null) {
            imageUrl = firstImage['url'];
            print('✅ Found image URL from array: $imageUrl');
          }
        } else if (imageData is Map) {
          if (imageData['url'] != null) {
            imageUrl = imageData['url'];
            print('✅ Found image URL from object: $imageUrl');
          }
        }
      }

      Category? category;
      final categoryData = json['category'];
      if (categoryData != null) {
        try {
          if (categoryData is Map) {
            final categoryMap = Map<String, dynamic>.from(categoryData);
            category = Category.fromJson(categoryMap);
            print('✅ Parsed category in dish: ${category.name}');
          } else if (categoryData is int) {
            category = Category(id: categoryData, name: 'Unknown');
          }
        } catch (e) {
          print('❌ Error parsing category in dish: $e');
          category = null;
        }
      }

      final dish = Dish(
        id: id is int ? id : int.tryParse(id.toString()),
        name: name.toString().trim(),
        description: description?.toString().trim(),
        price: (price as num).toDouble(),
        imageUrl: imageUrl,
        category: category,
      );

      print('✅ Successfully parsed dish: ${dish.name} - ${dish.price} VNĐ - Image: ${dish.imageUrl}');
      return dish;
    } catch (e) {
      print('❌ Error parsing Dish JSON: $e');
      print('📄 JSON data: $json');
      return Dish(
        id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0'),
        name: json['name']?.toString() ?? 'Parse Error Dish',
        description: 'Error parsing dish data: $e',
        price: (json['price'] as num?)?.toDouble() ?? 0.0,
      );
    }
  }

  factory Dish.fromDynamicJson(dynamic json) {
    if (json is Map) {
      final convertedJson = Map<String, dynamic>.from(json);
      return Dish.fromJson(convertedJson);
    }
    throw ArgumentError('Invalid JSON format for Dish');
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'name': name.trim(),
      'price': price,
    };

    if (description != null && description!.trim().isNotEmpty) {
      data['description'] = description!.trim();
    }

    if (category?.id != null) {
      data['category'] = category!.id;
    }

    return data;
  }

  Map<String, dynamic> toCreateJson() {
    return {'data': toJson()};
  }

  Map<String, dynamic> toUpdateJson() {
    final data = toJson();
    data.remove('id');
    return {'data': data};
  }

  static Dish empty() {
    return Dish(name: '', price: 0.0);
  }

  Dish copyWith({
    int? id,
    String? name,
    String? description,
    double? price,
    String? imageUrl,
    Category? category,
    bool clearCategory = false,
    bool clearDescription = false,
    bool clearImageUrl = false,
  }) {
    return Dish(
      id: id ?? this.id,
      name: name ?? this.name,
      description: clearDescription ? null : (description ?? this.description),
      price: price ?? this.price,
      imageUrl: clearImageUrl ? null : (imageUrl ?? this.imageUrl),
      category: clearCategory ? null : (category ?? this.category),
    );
  }

  List<String> validate() {
    final errors = <String>[];

    if (name.trim().isEmpty) {
      errors.add('Tên món không được để trống');
    }

    if (name.trim().length < 2) {
      errors.add('Tên món phải có ít nhất 2 ký tự');
    }

    if (price <= 0) {
      errors.add('Giá phải lớn hơn 0');
    }

    if (price > 10000000) {
      errors.add('Giá không được vượt quá 10,000,000 VNĐ');
    }

    if (category?.id == null) {
      errors.add('Phải chọn danh mục');
    }

    if (description != null && description!.length > 500) {
      errors.add('Mô tả không được vượt quá 500 ký tự');
    }

    return errors;
  }

  bool get isValid => validate().isEmpty;

  @override
  String toString() {
    return 'Dish{id: $id, name: $name, price: $price, category: ${category?.name}, imageUrl: $imageUrl}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Dish &&
              runtimeType == other.runtimeType &&
              id == other.id &&
              name == other.name &&
              price == other.price;

  @override
  int get hashCode => id.hashCode ^ name.hashCode ^ price.hashCode;

  String get formattedPrice {
    return '${price.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
    )} VNĐ';
  }

  String? get displayImageUrl {
    if (imageUrl == null || imageUrl!.isEmpty) return null;
    if (imageUrl!.startsWith('http')) return imageUrl;
    return 'http://10.0.2.2:1337$imageUrl';
  }

  static Dish fromFormData({
    int? id,
    required String name,
    String? description,
    required double price,
    String? imageUrl,
    Category? category,
  }) {
    return Dish(
      id: id,
      name: name.trim(),
      description: description?.trim().isEmpty == true ? null : description?.trim(),
      price: price,
      imageUrl: imageUrl?.trim().isEmpty == true ? null : imageUrl?.trim(),
      category: category,
    );
  }
}