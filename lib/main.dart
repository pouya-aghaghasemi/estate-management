import 'package:estate_management/service/license_service.dart';
import 'package:estate_management/service/license_storage.dart';
import 'package:material_ui/material_ui.dart';

import 'ui/home/home_page.dart';
import 'ui/license/activation_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const LicenseGate(),
    );
  }
}

class LicenseGate extends StatefulWidget {
  const LicenseGate({super.key});

  @override
  State<LicenseGate> createState() => _LicenseGateState();
}

class _LicenseGateState extends State<LicenseGate> {
  final LicenseStorage _storage = LicenseStorage();
  final LicenseService _licenseService = LicenseService();

  bool _loading = true;
  bool _activated = false;

  @override
  void initState() {
    super.initState();
    _checkLicense();
  }

  Future<void> _checkLicense() async {
    try {
      final savedCode = await _storage.getLicense();

      if (savedCode != null) {
        final result = await _licenseService.validateLicense(savedCode);

        if (result.isValid) {
          if (!mounted) return;

          setState(() {
            _activated = true;
            _loading = false;
          });
          return;
        }

        await _storage.removeLicense();
      }
    } catch (_) {
      // در صورت خطا، صفحه فعال‌سازی نمایش داده می‌شود.
    }

    if (!mounted) return;

    setState(() {
      _activated = false;
      _loading = false;
    });
  }

  void _onActivated() {
    setState(() {
      _activated = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_activated) {
      return HomePage();
    }

    return ActivationPage(onActivated: _onActivated);
  }
}
