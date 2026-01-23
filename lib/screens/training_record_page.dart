import 'package:flutter/material.dart';

class TrainingRecordPage extends StatelessWidget {
  const TrainingRecordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('训练记录'),
      ),
      body: const Center(
        child: Text('训练记录功能开发中...'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // 添加训练项目
        },
        tooltip: '添加训练',
        child: const Icon(Icons.add),
      ),
    );
  }
}