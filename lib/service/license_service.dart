import 'dart:convert';

import 'package:cryptography/cryptography.dart';

class LicenseService {
  static const String _publicKeyBase64 =
      'Ol/JW0pQtpnB3QIA/r6VVfx+C9PY1nTJPOZbbaTBFhU=';

  final Ed25519 _algorithm = Ed25519();

  Future<LicenseValidationResult> validateLicense(String licenseCode) async {
    try {
      final parts = licenseCode.trim().split('.');

      if (parts.length != 2) {
        return LicenseValidationResult.invalid('ساختار کد مجوز معتبر نیست.');
      }

      final payloadBytes = _decodeBase64Url(parts[0]);
      final signatureBytes = _decodeBase64Url(parts[1]);

      final publicKey = SimplePublicKey(
        base64Decode(_publicKeyBase64),
        type: KeyPairType.ed25519,
      );

      final signature = Signature(signatureBytes, publicKey: publicKey);

      final isValid = await _algorithm.verify(
        payloadBytes,
        signature: signature,
      );

      if (!isValid) {
        return LicenseValidationResult.invalid(
          'امضای دیجیتال مجوز معتبر نیست.',
        );
      }

      final decoded = jsonDecode(utf8.decode(payloadBytes));

      if (decoded is! Map<String, dynamic>) {
        return LicenseValidationResult.invalid('اطلاعات مجوز معتبر نیست.');
      }

      final version = decoded['version'];
      final licenseId = decoded['license_id'];
      final issuedAt = decoded['issued_at'];
      final expiresAt = decoded['expires_at'];

      if (version != 1 ||
          licenseId is! String ||
          licenseId.isEmpty ||
          issuedAt is! String ||
          (expiresAt != null && expiresAt is! String)) {
        return LicenseValidationResult.invalid(
          'ساختار اطلاعات مجوز معتبر نیست.',
        );
      }

      final issueDate = DateTime.tryParse(issuedAt);

      if (issueDate == null) {
        return LicenseValidationResult.invalid('تاریخ صدور مجوز معتبر نیست.');
      }

      final now = DateTime.now();

      if (issueDate.isAfter(DateTime(now.year, now.month, now.day))) {
        return LicenseValidationResult.invalid('تاریخ صدور مجوز در آینده است.');
      }

      if (expiresAt != null) {
        final expiryDate = DateTime.tryParse(expiresAt);

        if (expiryDate == null) {
          return LicenseValidationResult.invalid(
            'تاریخ انقضای مجوز معتبر نیست.',
          );
        }

        final today = DateTime(now.year, now.month, now.day);

        if (today.isAfter(
          DateTime(expiryDate.year, expiryDate.month, expiryDate.day),
        )) {
          return LicenseValidationResult.invalid(
            'اعتبار مجوز به پایان رسیده است.',
          );
        }
      }

      return LicenseValidationResult.valid(licenseId: licenseId);
    } catch (_) {
      return LicenseValidationResult.invalid('بررسی مجوز با خطا مواجه شد.');
    }
  }

  List<int> _decodeBase64Url(String value) {
    final normalized = base64Url.normalize(value);
    return base64Url.decode(normalized);
  }
}

class LicenseValidationResult {
  final bool isValid;
  final String message;
  final String? licenseId;

  const LicenseValidationResult({
    required this.isValid,
    required this.message,
    this.licenseId,
  });

  factory LicenseValidationResult.valid({required String licenseId}) {
    return LicenseValidationResult(
      isValid: true,
      message: 'مجوز معتبر است.',
      licenseId: licenseId,
    );
  }

  factory LicenseValidationResult.invalid(String message) {
    return LicenseValidationResult(isValid: false, message: message);
  }
}
