import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/dish.dart';
import '../models/category.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/api_service.dart';

class DishFormScreen extends StatefulWidget {
  final Dish? dish;

  DishFormScreen({this.dish});

  @override
  _DishFormScreenState createState() => _DishFormScreenState();
}

class _DishFormScreenState extends State<DishFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  Category? _selectedCategory;
  File? _image;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.dish?.name ?? '');
    _descriptionController = TextEditingController(text: widget.dish?.description ?? '');
    _priceController = TextEditingController(text: widget.dish?.price.toString() ?? '');
    _selectedCategory = widget.dish?.category;
  }

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  Future<void> _saveDish() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final dish = Dish(
          id: widget.dish?.id,
          name: _nameController.text,
          description: _descriptionController.text,
          price: double.parse(_priceController.text),
          category: _selectedCategory,
        );

        if (widget.dish == null) {
          await _apiService.createDish(dish, _image);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Tạo món ăn thành công')),
          );
        } else {
          await _apiService.updateDish(widget.dish!.id!, dish, _image);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Cập nhật món ăn thành công')),
          );
        }

        Navigator.pop(context);
      } catch (e) {
        print('❌ Error saving dish: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi khi lưu món ăn: $e')),
        );
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.dish == null ? 'Tạo món ăn' : 'Sửa món ăn'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(labelText: 'Tên món'),
                  validator: (value) => value!.isEmpty ? 'Bắt buộc' : null,
                ),
                TextFormField(
                  controller: _descriptionController,
                  decoration: InputDecoration(labelText: 'Mô tả'),
                  maxLines: 3,
                ),
                TextFormField(
                  controller: _priceController,
                  decoration: InputDecoration(labelText: 'Giá'),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value!.isEmpty) return 'Bắt buộc';
                    if (double.tryParse(value) == null) return 'Số không hợp lệ';
                    return null;
                  },
                ),
                SizedBox(height: 16),
                FutureBuilder<List<Category>>(
                  future: _apiService.getCategories(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return CircularProgressIndicator();
                    return DropdownButtonFormField<Category>(
                      value: _selectedCategory,
                      decoration: InputDecoration(labelText: 'Danh mục'),
                      items: snapshot.data!.map((category) => DropdownMenuItem<Category>(
                        value: category,
                        child: Text(category.name),
                      )).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedCategory = value;
                        });
                      },
                      validator: (value) => value == null ? 'Bắt buộc chọn danh mục' : null,
                    );
                  },
                ),
                SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _pickImage,
                  child: Text('Chọn ảnh'),
                ),
                if (_image != null)
                  Image.file(_image!, height: 100, fit: BoxFit.cover),
                if (widget.dish?.imageUrl != null && _image == null)
                  CachedNetworkImage(
                    imageUrl: widget.dish!.displayImageUrl ?? '',
                    height: 100,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => CircularProgressIndicator(),
                    errorWidget: (context, url, error) => Icon(Icons.error),
                  ),
                SizedBox(height: 16),
                _isLoading
                    ? CircularProgressIndicator()
                    : ElevatedButton(
                  onPressed: _saveDish,
                  child: Text('Lưu'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}