class Validators {
  static String? validateTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Title is required';
    }
    if (value.trim().length > 200) {
      return 'Title must be less than 200 characters';
    }
    return null;
  }

  static String? validateDescription(String? value, {bool isRequired = false}) {
    if (isRequired && (value == null || value.trim().isEmpty)) {
      return 'Description is required';
    }
    if (value != null && value.length > 1000) {
      return 'Description must be less than 1000 characters';
    }
    return null;
  }

  static String? validateDueDate(DateTime? value, {bool isRequired = false}) {
    if (isRequired && value == null) {
      return 'Due date is required';
    }
    return null;
  }
}
