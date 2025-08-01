import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Cài đặt')),
      body: Center(
        child: Text('Màn hình cài đặt', style: Theme.of(context).textTheme.headlineSmall),
      ),
    );
  }
}