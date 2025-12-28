import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:geolocator/geolocator.dart';

class ExplorerTool extends StatefulWidget {
  const ExplorerTool({super.key});

  @override
  State<ExplorerTool> createState() => _ExplorerToolState();
}

class _ExplorerToolState extends State<ExplorerTool> {
  StreamSubscription<MagnetometerEvent>? _magSubscription;
  StreamSubscription<Position>? _positionSubscription;

  double? _headingDegrees;
  Position? _position;
  String? _errorText;
  bool _loadingPosition = false;

  @override
  void initState() {
    super.initState();
    _startCompass();
    _startPositionStream();
  }

  Future<void> _startCompass() async {
    _magSubscription?.cancel();
    _magSubscription = magnetometerEventStream().listen((event) {
      final heading = atan2(event.y, event.x); // radians
      var degrees = heading * 180 / pi;
      if (degrees < 0) degrees += 360;
      setState(() => _headingDegrees = degrees);
    });
  }

  Future<void> _startPositionStream() async {
    setState(() {
      _loadingPosition = true;
      _errorText = null;
    });

    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _errorText = 'Hãy bật GPS (Location Service)!';
        _loadingPosition = false;
      });
      return;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      setState(() {
        _errorText = 'Quyền vị trí bị từ chối.';
        _loadingPosition = false;
      });
      return;
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() {
        _errorText =
            'Quyền vị trí bị từ chối vĩnh viễn. Mở Settings để cấp quyền.';
        _loadingPosition = false;
      });
      return;
    }

    _positionSubscription?.cancel();
    _positionSubscription =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.best,
            distanceFilter: 1,
          ),
        ).listen(
          (position) {
            setState(() {
              _position = position;
              _loadingPosition = false;
            });
          },
          onError: (e) {
            setState(() {
              _errorText = e.toString();
              _loadingPosition = false;
            });
          },
        );
  }

  @override
  void dispose() {
    _magSubscription?.cancel();
    _positionSubscription?.cancel();
    super.dispose();
  }

  String _formatPosition(Position? position) {
    if (position == null) {
      return _errorText ?? 'Đang lấy vị trí...';
    }
    return 'Vĩ độ (Lat): ${position.latitude.toStringAsFixed(6)}\n'
        'Kinh độ (Long): ${position.longitude.toStringAsFixed(6)}\n'
        'Độ cao (Alt): ${position.altitude.toStringAsFixed(1)} m\n'
        'Sai số ±${position.accuracy.toStringAsFixed(1)} m';
  }

  @override
  Widget build(BuildContext context) {
    final heading = _headingDegrees;
    final isHeadingReady = heading != null;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Explorer Tool'),
        backgroundColor: Colors.grey[900],
        actions: [
          IconButton(
            tooltip: 'Làm mới GPS',
            icon: const Icon(Icons.gps_fixed),
            onPressed: _startPositionStream,
          ),
          IconButton(
            tooltip: 'Mở Location Settings',
            icon: const Icon(Icons.settings),
            onPressed: Geolocator.openLocationSettings,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blueGrey.shade900, Colors.blueGrey.shade800],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _formatPosition(_position),
                  style: const TextStyle(
                    color: Colors.greenAccent,
                    fontSize: 16,
                    height: 1.4,
                    fontFamily: 'monospace',
                  ),
                ),
                if (_loadingPosition)
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: LinearProgressIndicator(minHeight: 4),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: isHeadingReady
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${heading!.toStringAsFixed(0)}°',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 54,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          'HƯỚNG BẮC',
                          style: TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 32),
                        Transform.rotate(
                          angle: -heading * pi / 180,
                          child: const Icon(
                            Icons.navigation,
                            size: 180,
                            color: Colors.redAccent,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Ra ngoài trời để GPS/La bàn chính xác hơn.',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    )
                  : const CircularProgressIndicator(),
            ),
          ),
        ],
      ),
    );
  }
}
