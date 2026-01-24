import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/account.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  final bool isRegister;
  const LoginScreen({super.key, this.isRegister = false});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  bool _isLogin = true;
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _isLogin = !widget.isRegister;
    _createAdminAccount();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _createAdminAccount() async {
    try {
      final dbHelper = DatabaseHelper.instance;
      final now = DateTime.now().toIso8601String();

      // 检查管理员账号是否已存在
      final existingAdmin = await dbHelper.getAccountByPhoneNumber('123456');

      // 无论管理员账号是否存在，都确保其ID为1且密码正确
      final adminAccount = Account(
        id: 1,
        phoneNumber: '123456',
        password: '123456', // 原始密码，会在insertAccount中加密
        username: '管理员',
        isAdmin: true,
        createdAt: existingAdmin?.createdAt ?? now,
        updatedAt: now,
      );

      // 使用replace模式插入，确保ID为1且密码正确
      await dbHelper.insertAccount(adminAccount);
      print('管理员账号已创建/更新，ID: 1');
    } catch (e) {
      print('创建管理员账号失败: $e');
    }
  }

  void _toggleFormMode() {
    setState(() {
      _isLogin = !_isLogin;
      // 从登录切换到注册时，清空所有输入字段
      if (!_isLogin) {
        _phoneController.clear();
        _passwordController.clear();
        _usernameController.clear();
        _emailController.clear();
      }
      // 确保密码始终隐藏
      _obscurePassword = true;
    });
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final dbHelper = DatabaseHelper.instance;
      final now = DateTime.now().toIso8601String();

      if (_isLogin) {
        // 登录逻辑
        final account = await dbHelper.getAccountByPhoneNumberAndPassword(
          _phoneController.text,
          _passwordController.text,
        );
        if (account != null) {
          // 登录成功
          // 打印所有账号数据到控制台
          final allAccounts = await dbHelper.getAllAccounts();
          print('=== 数据库中所有账号信息 ===');
          for (var acc in allAccounts) {
            print('ID: ${acc.id}');
            print('手机号: ${acc.phoneNumber}');
            print('用户名: ${acc.username}');
            print('邮箱: ${acc.email}');
            print('创建时间: ${acc.createdAt}');
            print('更新时间: ${acc.updatedAt}');
            print('---------------------');
          }
          _navigateToHome(account);
        } else {
          // 登录失败，尝试升级密码
          print('登录失败，尝试升级密码...');
          await dbHelper.upgradePasswords();

          // 重新尝试登录
          final upgradedAccount = await dbHelper
              .getAccountByPhoneNumberAndPassword(
                _phoneController.text,
                _passwordController.text,
              );

          if (upgradedAccount != null) {
            // 登录成功
            _navigateToHome(upgradedAccount);
          } else {
            _showError('手机号或密码错误');
          }
        }
      } else {
        // 注册逻辑
        final existingAccount = await dbHelper.getAccountByPhoneNumber(
          _phoneController.text,
        );
        if (existingAccount != null) {
          _showError('手机号已存在');
        } else {
          final newAccount = Account(
            phoneNumber: _phoneController.text,
            password: _passwordController.text,
            username: _usernameController.text,
            email: _emailController.text,
            createdAt: now,
            updatedAt: now,
          );
          await dbHelper.insertAccount(newAccount);
          _showSuccess('注册成功');
          // 注册成功后打印所有账号数据
          final allAccounts = await dbHelper.getAllAccounts();
          print('=== 注册成功！数据库中所有账号信息 ===');
          for (var acc in allAccounts) {
            print('ID: ${acc.id}');
            print('手机号: ${acc.phoneNumber}');
            print('用户名: ${acc.username}');
            print('邮箱: ${acc.email}');
            print('创建时间: ${acc.createdAt}');
            print('更新时间: ${acc.updatedAt}');
            print('---------------------');
          }
          _toggleFormMode(); // 切换到登录模式
        }
      }
    } catch (e) {
      _showError('操作失败：$e');
      print('错误详情：$e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _navigateToHome(Account account) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => HomeScreen(user: account)),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(_isLogin ? '登录' : '注册'),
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
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(
                    labelText: '手机号',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '请输入手机号';
                    }
                    // 登录时允许管理员账号123456，注册时仍需11位手机号
                    if ((!_isLogin && value.length != 11) ||
                        (_isLogin && value != '123456' && value.length != 11)) {
                      return '请输入有效的11位手机号';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  decoration: InputDecoration(
                    labelText: '密码',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                      tooltip: _obscurePassword ? '显示密码' : '隐藏密码',
                    ),
                  ),
                  obscureText: _obscurePassword,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '请输入密码';
                    }
                    if (value.length < 6) {
                      return '密码长度不能少于6位';
                    }
                    return null;
                  },
                ),
                if (!_isLogin) ...[
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _usernameController,
                    decoration: const InputDecoration(
                      labelText: '用户名',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return '请输入用户名';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: '邮箱 (可选)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value != null &&
                          value.isNotEmpty &&
                          !value.contains('@')) {
                        return '请输入有效的邮箱地址';
                      }
                      return null;
                    },
                  ),
                ],
                const SizedBox(height: 24),
                _isLoading
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: _submitForm,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                        ),
                        child: Text(_isLogin ? '登录' : '注册'),
                      ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: _toggleFormMode,
                  child: Text(_isLogin ? '没有账号？立即注册' : '已有账号？立即登录'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
