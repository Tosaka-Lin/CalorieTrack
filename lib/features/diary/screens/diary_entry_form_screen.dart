import 'package:flutter/material.dart';

class DiaryEntryFormScreen extends StatelessWidget {
  const DiaryEntryFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('添加记录')),
      body: const SafeArea(
        child: Center(
          child: Text('饮食记录表单将在下一步实现'),
        ),
      ),
    );
  }
}
