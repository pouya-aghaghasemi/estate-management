import 'package:estate_management/constants/constant.dart';
import 'package:estate_management/service/license_service.dart';
import 'package:estate_management/service/license_storage.dart';
import 'package:material_ui/material_ui.dart';

class ActivationPage extends StatefulWidget {
  final VoidCallback onActivated;

  const ActivationPage({super.key, required this.onActivated});

  @override
  State<ActivationPage> createState() => _ActivationPageState();
}

class _ActivationPageState extends State<ActivationPage> {
  final TextEditingController _codeController = TextEditingController();

  final LicenseService _licenseService = LicenseService();
  final LicenseStorage _licenseStorage = LicenseStorage();

  bool _loading = false;
  String? _message;

  Future<void> _activate() async {
    final code = _codeController.text.trim();

    if (code.isEmpty) {
      setState(() {
        _message = 'لطفاً کد فعال‌سازی را وارد کنید.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _message = null;
    });

    try {
      final result = await _licenseService.validateLicense(code);

      if (!mounted) return;

      if (!result.isValid) {
        setState(() {
          _message = result.message;
        });
        return;
      }

      await _licenseStorage.saveLicense(code);

      if (!mounted) return;

      widget.onActivated();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _message = 'خطا در فعال‌سازی. دوباره تلاش کنید.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 430),
                child: Container(
                  padding: const EdgeInsets.all(26),
                  decoration: BoxDecoration(
                    color: AppColors.appBar,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: AppColors.files.withValues(alpha: 0.22),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.18),
                        blurRadius: 25,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 76,
                          height: 76,
                          decoration: BoxDecoration(
                            color: AppColors.files.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: const Icon(
                            Icons.home_rounded,
                            color: AppColors.files,
                            size: 43,
                          ),
                        ),
                      ),

                      const SizedBox(height: 22),

                      const Text(
                        'املاک من',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 9),

                      const Text(
                        'مدیریت هوشمند فایل‌ها و مشتری‌های ملکی',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),

                      const SizedBox(height: 15),
                      Divider(),
                      const SizedBox(height: 15),

                      const Text(
                        'فعال‌سازی نرم‌افزار',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 9),

                      const Text(
                        'برای استفاده از امکانات برنامه، کد مجوز خود را وارد کنید.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          height: 1.8,
                        ),
                      ),

                      const SizedBox(height: 22),

                      TextField(
                        controller: _codeController,
                        minLines: 2,
                        maxLines: 4,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                        ),
                        decoration: InputDecoration(
                          labelText: 'کد فعال‌سازی',
                          labelStyle: const TextStyle(
                            color: AppColors.textSecondary,
                          ),
                          hintText: 'کد دریافتی از فروشنده را وارد کنید',
                          hintStyle: TextStyle(
                            color: AppColors.textSecondary.withValues(
                              alpha: 0.65,
                            ),
                            fontSize: 12,
                          ),
                          prefixIcon: const Icon(
                            Icons.vpn_key_rounded,
                            color: AppColors.files,
                          ),
                          filled: true,
                          fillColor: AppColors.background,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(13),
                            borderSide: BorderSide(
                              color: AppColors.textSecondary.withValues(
                                alpha: 0.2,
                              ),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(13),
                            borderSide: BorderSide(
                              color: AppColors.textSecondary.withValues(
                                alpha: 0.2,
                              ),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(13),
                            borderSide: const BorderSide(
                              color: AppColors.files,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),

                      if (_message != null) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.09),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.red.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.error_outline,
                                color: Colors.redAccent,
                                size: 20,
                              ),
                              const SizedBox(width: 9),
                              Expanded(
                                child: Text(
                                  _message!,
                                  style: const TextStyle(
                                    color: Colors.redAccent,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 22),

                      SizedBox(
                        height: 50,
                        child: FilledButton(
                          onPressed: _loading ? null : _activate,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.files,
                            disabledBackgroundColor: AppColors.files.withValues(
                              alpha: 0.4,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                          child: _loading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'فعال‌سازی و ورود به برنامه',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 22),

                      const Divider(color: Color(0xFF29364A)),

                      const SizedBox(height: 10),

                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.lock_outline,
                            size: 15,
                            color: AppColors.textSecondary,
                          ),
                          SizedBox(width: 7),
                          Text(
                            'فعال‌سازی امن با کد اختصاصی',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
