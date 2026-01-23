import 'package:flutter/material.dart';

class PhotoRecordPage extends StatelessWidget {
  const PhotoRecordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('拍照记录'),
      ),
      body: const Center(
        child: Text('拍照记录功能开发中...'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // 拍照功能
        },
        tooltip: '拍照',
        child: const Icon(Icons.camera_alt),
      ),
    );
  }
}