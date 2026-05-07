import 'package:flutter/material.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Column(
        children: [
          ListTile(
            leading: Icon(Icons.info_outline_rounded),
            title: Text('CalorieTrack'),
            subtitle: Text('版本 0.1.0'),
          ),
          Divider(height: 1),
          ListTile(title: Text('简介'), subtitle: Text('本地优先的饮食记录和热量管理工具。')),
          Divider(height: 1),
          ListTile(
            title: Text('数据存储'),
            subtitle: Text('所有饮食、食物库和设置数据仅保存在本机，不需要登录或云同步。'),
          ),
        ],
      ),
    );
  }
}
