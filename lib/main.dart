import 'package:flutter/material.dart';
import 'motion_tracker.dart';
import 'explorer_tool.dart';
import 'light_meter.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sensors Lab',
      theme: ThemeData.dark().copyWith(
        colorScheme: ThemeData.dark().colorScheme.copyWith(
          primary: Colors.tealAccent,
          secondary: Colors.orangeAccent,
        ),
      ),
      home: const _HomeMenu(),
      routes: {
        '/motion': (_) => const MotionTracker(),
        '/explorer': (_) => const ExplorerTool(),
        '/light': (_) => const LightMeter(),
      },
    );
  }
}

class _HomeMenu extends StatelessWidget {
  const _HomeMenu();

  @override
  Widget build(BuildContext context) {
    final tiles = [
      (
        title: 'Motion Tracker',
        subtitle: 'Đếm lắc/nhảy bằng gia tốc kế',
        icon: Icons.vibration,
        route: '/motion',
        color: Colors.tealAccent,
      ),
      (
        title: 'Explorer Tool',
        subtitle: 'GPS + La bàn số (magnetometer)',
        icon: Icons.explore,
        route: '/explorer',
        color: Colors.orangeAccent,
      ),
      (
        title: 'Light Meter',
        subtitle: 'Đo cường độ sáng (lux)',
        icon: Icons.light_mode,
        route: '/light',
        color: Colors.yellowAccent,
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Chương 20: Sensors Lab')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: tiles.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final tile = tiles[index];
          return Card(
            elevation: 4,
            child: ListTile(
              leading: Icon(tile.icon, color: tile.color, size: 36),
              title: Text(
                tile.title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(tile.subtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pushNamed(context, tile.route),
            ),
          );
        },
      ),
    );
  }
}
