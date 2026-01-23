import 'package:flutter/material.dart';
import '../screens/calendar_page.dart';
import '../screens/photo_record_page.dart';
import '../screens/weight_record_page.dart';
import '../screens/training_record_page.dart';

// 首页，包含四个功能按钮
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('健身日记'),
      ),
      body: Padding(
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
    );
  }

  Widget _buildFeatureCard(
    BuildContext context,
    {required String title, required IconData icon, required Color color, required Widget route}
  ) {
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
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}