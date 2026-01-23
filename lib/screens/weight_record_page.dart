import 'package:flutter/material.dart';

class WeightRecordPage extends StatelessWidget {
  const WeightRecordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('体重记录'),
      ),
      body: const Center(
        child: Text('体重记录功能开发中...'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // 添加体重记录
        },
        tooltip: '添加体重',
        child: const Icon(Icons.add),
      ),
    );
  }
}