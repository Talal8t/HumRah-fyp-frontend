import 'package:flutter/material.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/api_service.dart';

void main() {
  // Flutter platform plugins initialize karo
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SessionTestScreen(),
    ),
  );
}

class SessionTestScreen extends StatefulWidget {
  const SessionTestScreen({super.key});

  @override
  State<SessionTestScreen> createState() => _SessionTestScreenState();
}

class _SessionTestScreenState extends State<SessionTestScreen> {
  // Test ki separate storage key use karo
  final session = SessionService(tokenKey: 'humrah_lecture18_test');

  // Windows par running local backend
  final api = ApiService(baseUrl: 'http://127.0.0.1:5275');

  String result = 'Ready for testing';
  bool busy = false;

  // Test action run karo aur result screen par dikhao
  Future<void> runTest(Future<String> Function() action) async {
    setState(() => busy = true);

    try {
      final message = await action();

      if (!mounted) return;

      setState(() => result = message);
    } catch (_) {
      if (!mounted) return;

      setState(() => result = 'Test failed');
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('HumRah Session Test')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(result),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: busy
                  ? null
                  : () {
                      runTest(() async {
                        // Sirf dummy token save karo
                        await session.saveToken('lecture18_dummy_token');
                        return 'Token saved';
                      });
                    },
              child: const Text('Save Token'),
            ),

            ElevatedButton(
              onPressed: busy
                  ? null
                  : () {
                      runTest(() async {
                        final token = await session.getToken();

                        // Actual token print nahi karna
                        if (token == null) {
                          return 'No token found';
                        }

                        return token == 'lecture18_dummy_token'
                            ? 'Token retrieved successfully'
                            : 'Unexpected stored value';
                      });
                    },
              child: const Text('Read Token'),
            ),

            ElevatedButton(
              onPressed: busy
                  ? null
                  : () {
                      runTest(() async {
                        await session.clearSession();
                        return 'Token deleted';
                      });
                    },
              child: const Text('Delete Token'),
            ),

            ElevatedButton(
              onPressed: busy
                  ? null
                  : () {
                      runTest(() async {
                        final status = await session.checkSession(api);

                        return 'Session: ${status.name}';
                      });
                    },
              child: const Text('Validate Session'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    // HTTP client ke resources release karo
    api.close();
    super.dispose();
  }
}
