import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/dish.dart';
import '../models/category.dart';

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:1337/api'; // Android Emulator

  Future<List<Dish>> getDishes({String? search, int? categoryId}) async {
    try {
      String url = '$baseUrl/dishes?populate=image'; // Chỉ populate image
      if (search != null) {
        url += '&filters[name][\$containsi]=$search';
      }
      if (categoryId != null) {
        url += '&filters[category][id][\$eq]=$categoryId';
      }
      print('Making request to: $url');
      final response = await http
          .get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      )
          .timeout(Duration(seconds: 10));
      print('Response status: ${response.statusCode}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body)['data'] as List;
        return data.map((json) => Dish.fromJson(json)).toList();
      }
      throw Exception('Failed to load dishes: ${response.statusCode}');
    } on SocketException {
      throw Exception('Không thể kết nối đến server. Kiểm tra kết nối mạng.');
    } catch (e) {
      print('Error details: $e');
      throw Exception('Lỗi: $e');
    }
  }

  Future<List<Category>> getCategories() async {
    try {
      print('Getting categories from: $baseUrl/categories');
      final response = await http
          .get(
        Uri.parse('$baseUrl/categories'),
        headers: {'Content-Type': 'application/json'},
      )
          .timeout(Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body)['data'] as List;
        return data.map((json) => Category.fromJson(json)).toList();
      }
      throw Exception('Failed to load categories: ${response.statusCode}');
    } on SocketException {
      throw Exception('Không thể kết nối đến server. Kiểm tra kết nối mạng.');
    } catch (e) {
      print('Error details: $e');
      throw Exception('Lỗi: $e');
    }
  }

  Future<Dish> createDish(Dish dish, File? image) async {
    try {
      print('🚀 Creating dish: ${dish.name}');
      print('📝 Dish data: ${dish.toJson()}');
      if (image != null) {
        return await _createDishWithImageMethod3(dish, image);
      } else {
        return await _createDishWithoutImage(dish);
      }
    } catch (e) {
      print('❌ Error creating dish: $e');
      rethrow;
    }
  }

  Future<Dish> _createDishWithoutImage(Dish dish) async {
    try {
      final requestData = {
        'data': {
          'name': dish.name.trim(),
          'price': dish.price,
          'description': dish.description?.trim(),
          'category': dish.category?.id,
        }
      };
      (requestData['data'] as Map).removeWhere((key, value) => value == null);
      print('📤 Sending JSON data: ${jsonEncode(requestData)}');
      final response = await http
          .post(
        Uri.parse('$baseUrl/dishes?populate=image'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestData),
      )
          .timeout(Duration(seconds: 30));
      print('📥 Response status: ${response.statusCode}');
      print('📥 Response body: ${response.body}');
      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        return Dish.fromJson(responseData['data']);
      } else {
        final errorBody = response.body;
        print('❌ Error response: $errorBody');
        throw Exception(
            'Failed to create dish: ${response.statusCode} - $errorBody');
      }
    } catch (e) {
      print('❌ Error in _createDishWithoutImage: $e');
      rethrow;
    }
  }

  Future<Dish> _createDishWithImageMethod3(Dish dish, File image) async {
    try {
      print('🔄 Method 3: Create dish first, then upload and link image');
      // Step 1: Create dish without image
      final createdDish = await _createDishWithoutImage(dish);
      print('✅ Dish created with ID: ${createdDish.id}');

      // Step 2: Upload image
      print('📸 Uploading image...');
      var uploadRequest = http.MultipartRequest('POST', Uri.parse('$baseUrl/upload'));
      String fileName = image.path.split('/').last;
      uploadRequest.files.add(http.MultipartFile(
        'files',
        image.readAsBytes().asStream(),
        await image.length(),
        filename: fileName,
      ));
      uploadRequest.fields['ref'] = 'api::dish.dish';
      uploadRequest.fields['refId'] = createdDish.id.toString();
      uploadRequest.fields['field'] = 'image';

      final uploadStreamedResponse = await uploadRequest.send().timeout(Duration(seconds: 30));
      final uploadResponse = await http.Response.fromStream(uploadStreamedResponse);
      print('📸 Upload response status: ${uploadResponse.statusCode}');
      print('📸 Upload response body: ${uploadResponse.body}');

      if (uploadResponse.statusCode != 200) {
        print('❌ Image upload failed');
        return createdDish;
      }

      // Step 3: Fetch the updated dish to confirm the image is linked
      final fetchResponse = await http.get(
        Uri.parse('$baseUrl/dishes/${createdDish.id}?populate=image'),
        headers: {'Content-Type': 'application/json'},
      );
      print('📥 Fetch response status: ${fetchResponse.statusCode}');
      print('📥 Fetch response body: ${fetchResponse.body}');

      if (fetchResponse.statusCode == 200) {
        final responseData = jsonDecode(fetchResponse.body);
        return Dish.fromJson(responseData['data']);
      }

      return createdDish;
    } catch (e) {
      print('❌ Method 3 failed: $e');
      rethrow;
    }
  }

  Future<Dish> updateDish(int id, Dish dish, File? image) async {
    try {
      print('🔄 Updating dish ID: $id');
      print('📝 Dish data: ${dish.toJson()}');
      if (image != null) {
        return await _updateDishWithImageMethod2(id, dish, image);
      } else {
        return await _updateDishWithoutImage(id, dish);
      }
    } catch (e) {
      print('❌ Error updating dish: $e');
      rethrow;
    }
  }

  Future<Dish> _updateDishWithoutImage(int id, Dish dish) async {
    try {
      final requestData = {
        'data': {
          'name': dish.name.trim(),
          'price': dish.price,
          'description': dish.description?.trim(),
          'category': dish.category?.id,
        }
      };
      (requestData['data'] as Map).removeWhere((key, value) => value == null);
      print('📤 Updating with JSON data: ${jsonEncode(requestData)}');
      final response = await http
          .put(
        Uri.parse('$baseUrl/dishes/$id?populate=image'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestData),
      )
          .timeout(Duration(seconds: 30));
      print('📥 Update response status: ${response.statusCode}');
      print('📥 Update response body: ${response.body}');
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return Dish.fromJson(responseData['data']);
      } else {
        final errorBody = response.body;
        print('❌ Update error response: $errorBody');
        throw Exception(
            'Failed to update dish: ${response.statusCode} - $errorBody');
      }
    } catch (e) {
      print('❌ Error in _updateDishWithoutImage: $e');
      rethrow;
    }
  }

  Future<Dish> _updateDishWithImageMethod2(int id, Dish dish, File image) async {
    try {
      print('🔄 Update method 2: Update dish first, then upload new image');
      // Step 1: Update dish without image
      final updatedDish = await _updateDishWithoutImage(id, dish);
      // Step 2: Upload image and link to dish
      await _uploadImageToDish(id, image);
      // Step 3: Fetch the updated dish
      final response = await http.get(
        Uri.parse('$baseUrl/dishes/$id?populate=image'),
        headers: {'Content-Type': 'application/json'},
      );
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return Dish.fromJson(responseData['data']);
      }
      return updatedDish;
    } catch (e) {
      print('❌ Update method 2 also failed: $e');
      rethrow;
    }
  }

  Future<void> _uploadImageToDish(int dishId, File image) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/upload'));
      request.fields['ref'] = 'api::dish.dish';
      request.fields['refId'] = dishId.toString();
      request.fields['field'] = 'image';
      request.files.add(await http.MultipartFile.fromPath('files', image.path));

      // Thêm JWT token vào headers
      String? jwtToken = await _getJwtToken(); // Triển khai hàm này để lấy token
      if (jwtToken != null) {
        request.headers['Authorization'] = 'Bearer $jwtToken';
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      print('📸 Upload response status: ${response.statusCode}');
      print('📸 Upload response body: ${response.body}');
      if (response.statusCode != 200) {
        throw Exception('Failed to upload image: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('❌ Error uploading image: $e');
      throw e;
    }
  }

// Ví dụ phương thức lấy JWT token (triển khai theo luồng xác thực của bạn)
  Future<String?> _getJwtToken() async {
    // Thay bằng logic lấy JWT token (ví dụ: từ secure storage hoặc auth service)
    return 'your-jwt-token-here';
  }

  Future<void> deleteDish(int id) async {
    try {
      print('🗑️ Deleting dish ID: $id');
      final response = await http
          .delete(
        Uri.parse('$baseUrl/dishes/$id'),
        headers: {'Content-Type': 'application/json'},
      )
          .timeout(Duration(seconds: 10));
      print('📥 Delete response status: ${response.statusCode}');
      if (response.statusCode != 200) {
        final errorBody = response.body;
        print('❌ Delete error response: $errorBody');
        throw Exception(
            'Failed to delete dish: ${response.statusCode} - $errorBody');
      }
    } on SocketException {
      throw Exception('Không thể kết nối đến server. Kiểm tra kết nối mạng.');
    } catch (e) {
      print('❌ Error deleting dish: $e');
      throw Exception('Lỗi: $e');
    }
  }
}