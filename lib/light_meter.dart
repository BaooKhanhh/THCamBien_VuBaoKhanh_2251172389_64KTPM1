import 'dart:async';
import 'package:flutter/material.dart';
import 'package:light_sensor/light_sensor.dart';

class LightMeter extends StatefulWidget {
  const LightMeter({super.key});

  @override
  State<LightMeter> createState() => _LightMeterState();
}

class _LightMeterState extends State<LightMeter> {
  StreamSubscription<int>? _subscription;
  int _luxValue = 0;
  String? _status;

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  Future<void> _startListening() async {
    try {
      final hasSensor = await LightSensor.hasSensor();
      if (!hasSensor) {
        setState(() => _status = 'Thiết bị không có cảm biến ánh sáng.');
        return;
      }

      _subscription?.cancel();
      _subscription = LightSensor.luxStream().listen(
        (lux) {
          setState(() {
            _luxValue = lux;
            _status = null;
          });
        },
        onError: (e) {
          setState(() => _status = 'Lỗi đọc cảm biến: $e');
        },
      );
    } catch (e) {
      setState(() => _status = 'Không thể khởi tạo cảm biến: $e');
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  String _labelForLux(int lux) {
    if (lux < 10) return 'TỐI OM (phòng kín)';
    if (lux < 500) return 'SÁNG VỪA (trong nhà)';
    return 'RẤT SÁNG (ngoài trời)';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _luxValue < 50;

    return Scaffold(
      backgroundColor: isDark ? Colors.black87 : Colors.white,
      appBar: AppBar(
        title: const Text('Light Meter'),
        backgroundColor: isDark ? Colors.black : Colors.blueGrey,
        actions: [
          IconButton(
            tooltip: 'Khởi động lại cảm biến',
            icon: const Icon(Icons.refresh),
            onPressed: _startListening,
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.lightbulb,
                size: 110,
                color: isDark ? Colors.grey : Colors.orangeAccent,
              ),
              const SizedBox(height: 20),
              Text(
                _status ?? '$_luxValue LUX',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 46,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              if (_status == null) ...[
                const SizedBox(height: 8),
                Text(
                  _labelForLux(_luxValue),
                  style: TextStyle(
                    fontSize: 22,
                    color: isDark ? Colors.white70 : Colors.black54,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Text(
                'Hành động thử: che cảm biến để LUX giảm, ra ngoài trời để LUX tăng.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isDark ? Colors.white70 : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
