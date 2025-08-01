class Category {
  final int id;
  final String name;

  Category({required this.id, required this.name});

  factory Category.fromJson(Map<String, dynamic> json) {
    try {
      print('🔍 Parsing Category JSON: $json');

      final id = json['id'];
      final name = json['name'];

      if (id == null) {
        print('⚠️ Missing id in Category JSON: $json');
        return Category(
            id: DateTime.now().millisecondsSinceEpoch,
            name: 'Unknown Category ${DateTime.now().millisecondsSinceEpoch}');
      }

      if (name == null || name.toString().isEmpty) {
        print('⚠️ Missing or empty name in Category: $json');
        return Category(id: id, name: 'Category $id');
      }

      final category = Category(
        id: id,
        name: name.toString().trim(),
      );

      print('✅ Successfully parsed category: ${category.name}');
      return category;
    } catch (e) {
      print('❌ Error parsing Category JSON: $e');
      print('📄 JSON data: $json');
      final uniqueId = DateTime.now().millisecondsSinceEpoch;
      return Category(id: uniqueId, name: 'Error Category $uniqueId');
    }
  }

  Map<String, dynamic> toJson() {
    return {'name': name};
  }

  @override
  String toString() => name;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Category && other.id == id && other.name == name;
  }

  @override
  int get hashCode => id.hashCode ^ name.hashCode;
}