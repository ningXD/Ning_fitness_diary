import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/account.dart';
import '../screens/admin_user_management_screen.dart';
import '../screens/home_screen.dart';
import '../screens/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  final Account user;
  const ProfileScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('个人主页'),
        foregroundColor: Colors.deepPurple,
      ),
      backgroundColor: Colors.white,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blueGrey, Colors.white],
          ),
        ),
        child: Padding(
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
                      user.username?.isNotEmpty == true
                          ? user.username![0]
                          : '用',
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
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 15),
              _buildInfoRow('手机号', user.phoneNumber),
              InkWell(
                onTap: () => _showEditInfoDialog(context, user),
                child: _buildInfoRow(
                  '用户名',
                  user.username ?? '未设置',
                  isEditable: true,
                ),
              ),
              InkWell(
                onTap: () => _showEditInfoDialog(context, user),
                child: _buildInfoRow(
                  '邮箱',
                  user.email ?? '未设置',
                  isEditable: true,
                ),
              ),
              const SizedBox(height: 20),
              // 管理员专属功能：用户管理
              if (user.isAdmin == true)
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AdminUserManagementScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor: Colors.orange,
                  ),
                  child: const Text('用户管理'),
                ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  // 退出登录，返回登录页面
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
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
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isEditable = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
          Row(
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  color: isEditable ? Colors.blue.shade700 : Colors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (isEditable)
                Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: Icon(
                    Icons.edit,
                    size: 16,
                    color: Colors.blue.shade700,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _showEditInfoDialog(BuildContext context, Account user) {
    final _usernameController = TextEditingController(
      text: user.username ?? '',
    );
    final _emailController = TextEditingController(text: user.email ?? '');

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('编辑个人信息'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _usernameController,
                  decoration: const InputDecoration(labelText: '用户名'),
                ),
                TextField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: '邮箱'),
                  keyboardType: TextInputType.emailAddress,
                ),
              ],
            ),
          ),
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
                await _updateUserInfo(
                  context,
                  user,
                  _usernameController.text,
                  _emailController.text,
                );
              },
              child: const Text('保存'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _updateUserInfo(
    BuildContext context,
    Account user,
    String username,
    String email,
  ) async {
    try {
      final dbHelper = DatabaseHelper.instance;
      final now = DateTime.now().toIso8601String();

      // 更新用户信息
      final updatedUser = Account(
        id: user.id,
        phoneNumber: user.phoneNumber,
        password: user.password, // 保留原有密码
        username: username.isEmpty ? null : username,
        email: email.isEmpty ? null : email,
        isAdmin: user.isAdmin,
        createdAt: user.createdAt,
        updatedAt: now,
      );

      await dbHelper.updateAccount(updatedUser);

      // 刷新页面
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HomeScreen(user: updatedUser)),
      );

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('个人信息已更新')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('更新失败：$e')));
    }
  }
}
