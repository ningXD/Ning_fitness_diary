import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/account.dart';
import '../screens/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  final Account user;
  const ProfileScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('个人主页'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Center(
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).colorScheme.primary,
                ),
                child: Center(
                  child: Text(
                    user.username?.isNotEmpty == true ? user.username![0] : '用',
                    style: const TextStyle(
                      fontSize: 40,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                user.username ?? '用户',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              '个人信息',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            _buildInfoRow('手机号', user.phoneNumber),
            _buildInfoRow('用户名', user.username ?? '未设置'),
            _buildInfoRow('邮箱', user.email ?? '未设置'),
            const SizedBox(height: 20),
            // 管理员专属功能：删除数据库数据
            if (user.isAdmin == true)
              ElevatedButton(
                onPressed: () {
                  _showDeleteDatabaseDialog(context);
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: Colors.orange,
                ),
                child: const Text('删除数据库所有数据'),
              ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // 退出登录，返回登录页面
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: Colors.red,
              ),
              child: const Text('退出登录'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16, color: Colors.grey)),
          Text(value, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }

  void _showDeleteDatabaseDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('警告'),
          content: const Text('确定要删除数据库中的所有数据吗？此操作不可恢复！'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                _deleteAllDatabaseData(context);
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('确定'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteAllDatabaseData(BuildContext context) async {
    try {
      final dbHelper = DatabaseHelper.instance;
      await dbHelper.clearAllAccounts();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('数据库数据已全部删除')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('删除失败：$e')));
    }
  }
}
