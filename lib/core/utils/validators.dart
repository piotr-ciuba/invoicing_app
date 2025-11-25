/// Form validators for invoice fields
class Validators {
  Validators._();

  /// Validates that a field is not empty
  static String? required(String? value, {String fieldName = 'To pole'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName jest wymagane';
    }
    return null;
  }

  /// Validates that a value is a positive number
  static String? positiveNumber(String? value, {String fieldName = 'Kwota'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName jest wymagana';
    }

    final number = double.tryParse(value.replaceAll(',', '.'));
    if (number == null) {
      return '$fieldName musi być liczbą';
    }

    if (number <= 0) {
      return '$fieldName musi być większa od 0';
    }

    return null;
  }

  /// Validates invoice number format (optional, can be any string for now)
  static String? invoiceNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Numer faktury jest wymagany';
    }

    // Basic validation - at least 1 character
    if (value.trim().isEmpty) {
      return 'Numer faktury jest za krótki';
    }

    return null;
  }

  /// Validates contractor name
  static String? contractorName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nazwa kontrahenta jest wymagana';
    }

    if (value.trim().length < 2) {
      return 'Nazwa kontrahenta jest za krótka';
    }

    return null;
  }

  /// Combines multiple validators
  static String? Function(String?) combine(List<String? Function(String?)> validators) {
    return (String? value) {
      for (final validator in validators) {
        final error = validator(value);
        if (error != null) {
          return error;
        }
      }
      return null;
    };
  }
}
