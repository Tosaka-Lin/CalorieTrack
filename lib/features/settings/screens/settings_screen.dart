import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.local_fire_department_outlined),
                    title: const Text('每日目标'),
                    subtitle: const Text('1800 kcal'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {},
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Column(
                children: const [
                  _ReminderTile(title: '早餐提醒', time: '08:30'),
                  Divider(height: 1),
                  _ReminderTile(title: '午餐提醒', time: '12:30'),
                  Divider(height: 1),
                  _ReminderTile(title: '晚餐提醒', time: '18:30'),
                  Divider(height: 1),
                  _ReminderTile(title: '晚间总结', time: '21:30'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.delete_outline_rounded,
                  color: Theme.of(context).colorScheme.error,
                ),
                title: Text(
                  '重置所有数据',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                onTap: () {},
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.info_outline_rounded),
                title: const Text('关于 CalorieTrack'),
                subtitle: const Text('本地优先的饮食记录工具'),
                onTap: () {},
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReminderTile extends StatelessWidget {
  const _ReminderTile({
    required this.title,
    required this.time,
  });

  final String title;
  final String time;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      value: false,
      onChanged: (_) {},
      title: Text(title),
      subtitle: Text(time),
      secondary: const Icon(Icons.notifications_none_rounded),
    );
  }
}
