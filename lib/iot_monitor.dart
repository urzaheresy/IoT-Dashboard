import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class IotMonitorPage extends StatefulWidget {
  const IotMonitorPage({super.key});

  @override
  State<IotMonitorPage> createState() => _IotMonitorPageState();
}

class _IotMonitorPageState extends State<IotMonitorPage> {
  final DatabaseReference _db = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL:
    'https://iot-dashboard-8ca88-default-rtdb.asia-southeast1.firebasedatabase.app',
  ).ref();

  StreamSubscription? _tempSub, _humiSub, _distSub, _gasSub;

  String temperature = '--';
  String humidity = '--';
  String distance = '--';
  String gas = '--';

  static const int maxPoints = 30;
  final List<FlSpot> _tempSpots = [];
  final List<FlSpot> _gasSpots = [];
  double _x = 0;

  void _listenSensors() {
    _tempSub = _db.child('sensors/temperature').onValue.listen((event) {
      final v = double.tryParse(event.snapshot.value.toString());
      if (v == null) return;
      setState(() {
        temperature = v.toStringAsFixed(1);
        _x += 1;
        _tempSpots.add(FlSpot(_x, v));
        if (_tempSpots.length > maxPoints) _tempSpots.removeAt(0);
      });
    });

    _humiSub = _db.child('sensors/humidity').onValue.listen((event) {
      final v = double.tryParse(event.snapshot.value.toString());
      if (v == null) return;
      setState(() => humidity = v.toStringAsFixed(1));
    });

    _distSub = _db.child('sensors/distance').onValue.listen((event) {
      final v = double.tryParse(event.snapshot.value.toString());
      if (v == null) return;
      setState(() => distance = v.toStringAsFixed(1));
    });

    _gasSub = _db.child('sensors/gasLevel').onValue.listen((event) {
      final v = double.tryParse(event.snapshot.value.toString());
      if (v == null) return;
      setState(() {
        gas = v.toStringAsFixed(1);
        _gasSpots.add(FlSpot(_x, v));
        if (_gasSpots.length > maxPoints) _gasSpots.removeAt(0);
      });
    });
  }

  @override
  void initState() {
    super.initState();
    _listenSensors();
  }

  @override
  void dispose() {
    _tempSub?.cancel();
    _humiSub?.cancel();
    _distSub?.cancel();
    _gasSub?.cancel();
    super.dispose();
  }

  Widget _sensorCard(String label, String value, String unit, IconData icon, Color color) {
    return Card(
      color: const Color(0xFF1E293B),
      elevation: 4,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12)
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 13, color: Colors.white54)),
                Text(
                  '$value $unit',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  LineChartData _buildChart(List<FlSpot> spots, double minY, double maxY, Color color) {
    final data = spots.isEmpty ? [FlSpot(0, minY)] : spots;
    return LineChartData(
      minY: minY,
      maxY: maxY,
      minX: data.first.x,
      maxX: data.last.x,
      gridData: FlGridData(
        show: true,
        getDrawingHorizontalLine: (_) =>
        const FlLine(color: Colors.white12, strokeWidth: 1),
        getDrawingVerticalLine: (_) =>
        const FlLine(color: Colors.white12, strokeWidth: 1),
      ),
      titlesData: FlTitlesData(
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 24,
            getTitlesWidget: (v, m) => Text(v.toInt().toString(),
                style: const TextStyle(fontSize: 10, color: Colors.white38)),
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 36,
            getTitlesWidget: (v, m) => Text(v.toInt().toString(),
                style: const TextStyle(fontSize: 10, color: Colors.white38)),
          ),
        ),
      ),
      borderData: FlBorderData(
        show: true,
        border: Border.all(color: Colors.white12),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: data,
          isCurved: true,
          color: color,
          barWidth: 2,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(show: true, color: color.withOpacity(0.15)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text('Sensor Monitor', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sensorCard('Temperature', temperature, '°C', Icons.thermostat, Colors.redAccent),
            const SizedBox(height: 10),
            _sensorCard('Humidity', humidity, '%', Icons.water_drop, const Color(0xFF38BDF8)),
            const SizedBox(height: 10),
            _sensorCard('Distance', distance, 'cm', Icons.straighten, Colors.greenAccent),
            const SizedBox(height: 10),
            _sensorCard('Gas Level', gas, '%', Icons.air, Colors.orangeAccent),
            const SizedBox(height: 24),
            const Text('Temperature Chart',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 10),
            SizedBox(
              height: 180,
              child: LineChart(_buildChart(_tempSpots, 0, 60, Colors.redAccent)),
            ),
            const SizedBox(height: 24),
            const Text('Gas Level Chart',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 10),
            SizedBox(
              height: 180,
              child: LineChart(_buildChart(_gasSpots, 0, 100, Colors.orangeAccent)),
            ),
          ],
        ),
      ),
    );
  }
}