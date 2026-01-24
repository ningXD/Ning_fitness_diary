import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/account.dart';

class AdminUserManagementScreen extends StatefulWidget {
  const AdminUserManagementScreen({super.key});

  @override
  State<AdminUserManagementScreen> createState() =>
      _AdminUserManagementScreenState();
}

class _AdminUserManagementScreenState extends State<AdminUserManagementScreen> {
  List<Account> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    try {
      final dbHelper = DatabaseHelper.instance;
      final users = await dbHelper.getAllAccounts();
      setState(() {
        _users = users;
        _isLoading = false;
      });
    } catch (e) {
      print('加载用户数据失败: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteUser(int id) async {
    try {
      final dbHelper = DatabaseHelper.instance;
      await dbHelper.deleteAccount(id);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('用户已删除')));
      // 重新加载用户列表
      await _loadUsers();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('删除失败：$e')));
    }
  }

  void _showDeleteConfirmDialog(int id, String username) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('警告'),
          content: Text('确定要删除用户 $username 吗？此操作不可恢复！'),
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
                await _deleteUser(id);
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('确定'),
            ),
          ],
        );
      },
    );
  }

  void _showEditUserDialog(Account user) {
    final _usernameController = TextEditingController(
      text: user.username ?? '',
    );
    final _emailController = TextEditingController(text: user.email ?? '');

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('编辑用户 ${user.username ?? user.phoneNumber}'),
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
                await _updateUser(
                  user.id!,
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

  Future<void> _updateUser(int id, String username, String email) async {
    try {
      final dbHelper = DatabaseHelper.instance;
      // 获取原用户信息
      final user = await dbHelper.getAccountById(id);
      if (user != null) {
        // 更新用户信息
        final updatedUser = Account(
          id: id,
          phoneNumber: user.phoneNumber,
          password: user.password, // 保持原有密码
          username: username.isEmpty ? null : username,
          email: email.isEmpty ? null : email,
          isAdmin: user.isAdmin,
          createdAt: user.createdAt,
          updatedAt: DateTime.now().toIso8601String(),
        );
        await dbHelper.updateAccount(updatedUser);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('用户信息已更新')));
        // 重新加载用户列表
        await _loadUsers();
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('更新失败：$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('用户管理'),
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
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _users.isEmpty
                ? const Center(child: Text('没有用户数据'))
                : Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        // 冻结的手机号列
                        SizedBox(
                          width: 150,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.vertical,
                            child: DataTable(
                              headingRowHeight: 56.0,
                              dataRowHeight: 70.0,
                              columnSpacing: 20.0,
                              horizontalMargin: 10.0,
                              columns: const [
                                DataColumn(
                                  label: Text('手机号', textAlign: TextAlign.center),
                                ),
                              ],
                              rows: _users.map((user) {
                                return DataRow(
                                  cells: [
                                    DataCell(
                                      Text(user.phoneNumber, textAlign: TextAlign.center),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                        // 可水平滚动的其他列
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: SizedBox(
                              width: 650, // 调整宽度以容纳所有列
                              child: SingleChildScrollView(
                                scrollDirection: Axis.vertical,
                                child: DataTable(
                                  headingRowHeight: 56.0,
                                  dataRowHeight: 70.0,
                                  columnSpacing: 20.0,
                                  horizontalMargin: 10.0,
                                  columns: const [
                                    DataColumn(
                                      label: Text('用户名', textAlign: TextAlign.center),
                                    ),
                                    DataColumn(
                                      label: Text('邮箱', textAlign: TextAlign.center),
                                    ),
                                    DataColumn(
                                      label: Text('创建时间', textAlign: TextAlign.center),
                                    ),
                                    DataColumn(
                                      label: Text('编辑', textAlign: TextAlign.center),
                                    ),
                                    DataColumn(
                                      label: Text('删除', textAlign: TextAlign.center),
                                    ),
                                  ],
                                  rows: _users.map((user) {
                                    return DataRow(
                                      cells: [
                                        DataCell(
                                          Text(
                                            user.username ?? '未设置',
                                            textAlign: TextAlign.center,
                                          ),
                                          onTap: () => _showEditUserDialog(user),
                                        ),
                                        DataCell(
                                          Text(
                                            user.email ?? '未设置',
                                            textAlign: TextAlign.center,
                                          ),
                                          onTap: () => _showEditUserDialog(user),
                                        ),
                                        DataCell(
                                          Text(
                                            user.createdAt
                                                .substring(0, 19)
                                                .replaceAll('T', ' '),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                        DataCell(
                                          Center(
                                            child: ElevatedButton.icon(
                                              icon: const Icon(Icons.edit, size: 18),
                                              label: const Text('编辑'),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.blue,
                                                foregroundColor: Colors.white,
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 16,
                                                  vertical: 8,
                                                ),
                                                minimumSize: const Size(80, 36),
                                              ),
                                              onPressed: () {
                                                _showEditUserDialog(user);
                                              },
                                            ),
                                          ),
                                        ),
                                        DataCell(
                                          Center(
                                            child: user.id == 1
                                                ? const Text(
                                                    '不可删除',
                                                    textAlign: TextAlign.center,
                                                  )
                                                : ElevatedButton.icon(
                                                    icon: const Icon(Icons.delete, size: 18),
                                                    label: const Text('删除'),
                                                    style: ElevatedButton.styleFrom(
                                                      backgroundColor: Colors.red,
                                                      foregroundColor: Colors.white,
                                                      padding: const EdgeInsets.symmetric(
                                                        horizontal: 16,
                                                        vertical: 8,
                                                      ),
                                                      minimumSize: const Size(80, 36),
                                                    ),
                                                    onPressed: () {
                                                      _showDeleteConfirmDialog(
                                                        user.id!,
                                                        user.username ?? '用户',
                                                      );
                                                    },
                                                  ),
                                          ),
                                        ),
                                      ],
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }
}
