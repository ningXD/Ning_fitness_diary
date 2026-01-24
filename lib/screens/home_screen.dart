import 'package:flutter/material.dart';
import '../models/account.dart';
import '../screens/calendar_page.dart';
import '../screens/photo_record_page.dart';
import '../screens/weight_record_page.dart';
import '../screens/training_record_page.dart';
import '../screens/profile_screen.dart';
import '../screens/login_screen.dart';

// 首页，包含四个功能按钮
class HomeScreen extends StatelessWidget {
  final Account user;
  const HomeScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('健身日记'),
        foregroundColor: Colors.deepPurple,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'profile') {
                // 进入个人主页
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProfileScreen(user: user),
                  ),
                );
              } else if (value == 'logout') {
                // 退出登录，返回登录页面
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              }
            },
            offset: const Offset(0, 40), // 调整菜单位置，使其在按钮下方弹出
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  Text(
                    user.username ?? '用户',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
            itemBuilder: (BuildContext context) {
              return [
                const PopupMenuItem(value: 'profile', child: Text('个人主页')),
                const PopupMenuItem(value: 'logout', child: Text('退出登录')),
              ];
            },
          ),
        ],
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
          child: GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            children: [
              _buildFeatureCard(
                context,
                title: '日历打卡',
                icon: Icons.calendar_today,
                color: Colors.blue,
                route: const CalendarPage(),
              ),
              _buildFeatureCard(
                context,
                title: '拍照记录',
                icon: Icons.camera_alt,
                color: Colors.green,
                route: const PhotoRecordPage(),
              ),
              _buildFeatureCard(
                context,
                title: '体重记录',
                icon: Icons.monitor_weight,
                color: Colors.orange,
                route: const WeightRecordPage(),
              ),
              _buildFeatureCard(
                context,
                title: '训练记录',
                icon: Icons.fitness_center,
                color: Colors.red,
                route: const TrainingRecordPage(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required Widget route,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => route),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: color),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
