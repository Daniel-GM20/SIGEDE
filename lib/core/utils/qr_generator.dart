import 'package:uuid/uuid.dart';

class QRGenerator {
  static const Uuid _uuid = Uuid();

  /// Generates a unique QR code for a tool
  static String generateToolQR(String identifier) {
    return 'SIME_TOOL_$identifier';
  }

  /// Generates a unique identifier for a tool based on category prefix
  static String generateToolIdentifier(String categoryPrefix, int nextNumber) {
    return '$categoryPrefix-${nextNumber.toString().padLeft(3, '0')}';
  }

  /// Generates a unique UUID
  static String generateUUID() {
    return _uuid.v4();
  }

  /// Validates if a string is a valid tool QR code
  static bool isValidToolQR(String code) {
    return code.startsWith('SIME_TOOL_');
  }

  /// Extracts tool identifier from QR code
  static String? extractIdentifierFromQR(String qrCode) {
    if (isValidToolQR(qrCode)) {
      return qrCode.replaceFirst('SIME_TOOL_', '');
    }
    return null;
  }
}
