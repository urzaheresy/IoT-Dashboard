import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class IotControlPage extends StatefulWidget {
  const IotControlPage({super.key});

  @override
  State<IotControlPage> createState() => _IotControlPageState();
}

class _IotControlPageState extends State<IotControlPage> {
  final DatabaseReference _db = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL:
    'https://iot-dashboard-8ca88-default-rtdb.asia-southeast1.firebasedatabase.app',
  ).ref();

  bool ledSwitch = false;
  bool buzzerSwitch = false;

  void _listenActuators() {
    _db.child('actuators/led').onValue.listen((event) {
      setState(() => ledSwitch = event.snapshot.value as bool? ?? false);
    });
    _db.child('actuators/buzzer').onValue.listen((event) {
      setState(() => buzzerSwitch = event.snapshot.value as bool? ?? false);
    });
  }

  void _updateLed(bool value) {
    _db.child('actuators/led').set(value);
    setState(() => ledSwitch = value);
  }

  void _updateBuzzer(bool value) {
    _db.child('actuators/buzzer').set(value);
    setState(() => buzzerSwitch = value);
  }

  @override
  void initState() {
    super.initState();
    _listenActuators();
  }

  Widget _actuatorCard(String label, String subtitle, IconData icon,
      Color color, bool value, Function(bool) onChanged) {
    return Card(
      color: const Color(0xFF1E293B),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: value ? color.withOpacity(0.2) : Colors.white10,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: value ? color : Colors.white38, size: 28),
        ),
        title: Text(label, style: const TextStyle(color: Colors.white, fontSize: 16)),
        subtitle: Text(
          value ? 'ON' : 'OFF',
          style: TextStyle(color: value ? color : Colors.white38),
        ),
        trailing: Switch(
          value: value,
          onChanged: onChanged,
          activeColor: color,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text('Actuator Control', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _actuatorCard('LED', 'Light control', Icons.lightbulb,
                Colors.yellowAccent, ledSwitch, _updateLed),
            const SizedBox(height: 12),
            _actuatorCard('Buzzer', 'Sound alert', Icons.notifications_active,
                Colors.redAccent, buzzerSwitch, _updateBuzzer),
          ],
        ),
      ),
    );
  }
}