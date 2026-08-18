import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const SmartParkingApp());
}

class SmartParkingApp extends StatelessWidget {
  const SmartParkingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Parking',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}

// ---------------- LOGIN ----------------

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final usernameController = TextEditingController();

  @override
  void dispose() {
    usernameController.dispose();
    super.dispose();
  }

  void login() {
    final username = usernameController.text.trim();

    if (username.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your username'),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Dashboard(username: username),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SizedBox(
            width: 350,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.local_parking,
                  size: 70,
                ),
                const SizedBox(height: 20),
                const Text(
                  'Smart Parking',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text('Demo Login'),
                const SizedBox(height: 25),
                TextField(
                  controller: usernameController,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: login,
                    child: const Text('Login'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------- DASHBOARD ----------------

class Dashboard extends StatefulWidget {
  final String username;

  const Dashboard({
    super.key,
    required this.username,
  });

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  static const String esp32Url = 'http://192.168.4.1/status';

  Map<String, dynamic>? parkingData;
  String? error;
  Timer? refreshTimer;

  @override
  void initState() {
    super.initState();

    fetchStatus();

    refreshTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => fetchStatus(),
    );
  }

  Future<void> fetchStatus() async {
    try {
      final response = await http
          .get(Uri.parse(esp32Url))
          .timeout(const Duration(seconds: 3));

      if (response.statusCode != 200) {
        throw Exception('Server returned ${response.statusCode}');
      }

      final data = jsonDecode(response.body);

      if (!mounted) return;

      setState(() {
        parkingData = data;
        error = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = 'Unable to connect to ESP32';
      });
    }
  }

  @override
  void dispose() {
    refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final status = parkingData?['status'];
    final isEmpty = status == 'empty';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Parking Dashboard'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: error != null
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.wifi_off,
                      size: 60,
                    ),
                    const SizedBox(height: 15),
                    Text(
                      error!,
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 15),
                    ElevatedButton(
                      onPressed: fetchStatus,
                      child: const Text('Retry'),
                    ),
                  ],
                )
              : parkingData == null
                  ? const CircularProgressIndicator()
                  : Card(
                      child: Padding(
                        padding: const EdgeInsets.all(30),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Hello, ${widget.username}',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Icon(
                              isEmpty
                                  ? Icons.check_circle
                                  : Icons.directions_car,
                              size: 70,
                            ),
                            const SizedBox(height: 15),
                            Text(
                              'Floor ${parkingData!['floor']}',
                              style: const TextStyle(fontSize: 20),
                            ),
                            Text(
                              'Slot ${parkingData!['slot']}',
                              style: const TextStyle(fontSize: 20),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              status.toString().toUpperCase(),
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color:
                                    isEmpty ? Colors.green : Colors.red,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Distance: ${parkingData!['distance_cm']} cm',
                            ),
                          ],
                        ),
                      ),
                    ),
        ),
      ),
    );
  }
}
