abstract final class Validators {
  static const otpLength = 6;
  static const maxUploadBytes = 5 * 1024 * 1024;
  static const allowedUploadExtensions = {'jpg', 'jpeg', 'png', 'pdf'};

  static final _digits = RegExp(r'^\d+$');

  static String? otp(String? value) {
    if (value == null || value.isEmpty) return 'Enter the 6-digit code';
    if (value.length != otpLength || !_digits.hasMatch(value)) {
      return 'The code must be 6 digits';
    }
    return null;
  }

  static String? upload({required String fileName, required int sizeBytes}) {
    final dot = fileName.lastIndexOf('.');
    final ext = dot == -1 ? '' : fileName.substring(dot + 1).toLowerCase();

    if (!allowedUploadExtensions.contains(ext)) {
      return 'Use a JPG, PNG or PDF file';
    }
    if (sizeBytes <= 0) return 'This file is empty. Choose another one';
    if (sizeBytes > maxUploadBytes) return 'This file is over 5 MB';
    return null;
  }

  static bool isPdf(String fileName) => fileName.toLowerCase().endsWith('.pdf');
}
