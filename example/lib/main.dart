import 'dart:async';

import 'package:flutter/material.dart';
import 'package:secure_screen_guard/secure_screen_guard.dart';

void main() {
  runApp(const SecureScreenGuardExampleApp());
}

class SecureScreenGuardExampleApp extends StatelessWidget {
  const SecureScreenGuardExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Secure Screen Guard Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1F4E79)),
        useMaterial3: true,
      ),
      home: const DemoHomePage(),
    );
  }
}

class DemoHomePage extends StatefulWidget {
  const DemoHomePage({super.key});

  @override
  State<DemoHomePage> createState() => _DemoHomePageState();
}

class _DemoHomePageState extends State<DemoHomePage> {
  bool _protectionEnabled = false;
  bool _shieldEnabled = false;
  bool _isRecording = false;
  final List<String> _eventLog = <String>[];
  StreamSubscription<ScreenCaptureEvent>? _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = SecureScreenGuard.onCaptureEvent.listen((event) {
      if (!mounted) return;
      setState(() {
        _eventLog.insert(
          0,
          '${event.type.name} at '
          '${event.timestamp.hour.toString().padLeft(2, '0')}:'
          '${event.timestamp.minute.toString().padLeft(2, '0')}:'
          '${event.timestamp.second.toString().padLeft(2, '0')}',
        );
      });
    });
    _refreshStatus();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> _refreshStatus() async {
    final enabled = await SecureScreenGuard.isEnabled();
    final recording = await SecureScreenGuard.isScreenBeingRecorded();
    if (!mounted) return;
    setState(() {
      _protectionEnabled = enabled;
      _isRecording = recording;
    });
  }

  Future<void> _toggleProtection(bool value) async {
    await SecureScreenGuard.setEnabled(value);
    if (!mounted) return;
    setState(() => _protectionEnabled = value);
  }

  Future<void> _toggleShield(bool value) async {
    await SecureScreenGuard.setAppSwitcherShield(value);
    if (!mounted) return;
    setState(() => _shieldEnabled = value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Secure Screen Guard'),
        actions: [
          IconButton(
            onPressed: _refreshStatus,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh status',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Block screenshots & recording'),
            subtitle:
                const Text('FLAG_SECURE on Android / secure layer on iOS'),
            value: _protectionEnabled,
            onChanged: _toggleProtection,
          ),
          SwitchListTile(
            title: const Text('App-switcher privacy shield'),
            subtitle: const Text('Blur or hide app preview when backgrounded'),
            value: _shieldEnabled,
            onChanged: _toggleShield,
          ),
          ListTile(
            leading: Icon(
              _isRecording ? Icons.videocam : Icons.videocam_off,
            ),
            title: const Text('Screen recording status'),
            trailing: Text(_isRecording ? 'Recording' : 'Idle'),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ProtectedAccountPage(),
                ),
              );
            },
            icon: const Icon(Icons.lock),
            label: const Text('Open Protected Screen (SecureScreenScope)'),
          ),
          const SizedBox(height: 24),
          Text(
            'Recent Capture Events',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (_eventLog.isEmpty)
            const Text('No capture events detected yet.')
          else
            ..._eventLog.map(
              (entry) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(entry),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ProtectedAccountPage extends StatelessWidget {
  const ProtectedAccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SecureScreenScope(
      child: Scaffold(
        appBar: AppBar(title: const Text('Protected Screen')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.verified_user, size: 56),
                SizedBox(height: 16),
                Text(
                  'This screen is wrapped in SecureScreenScope.'
                  'Try taking a screenshot or switching apps.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
