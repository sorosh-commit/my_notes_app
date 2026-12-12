String? validateTitle(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Please enter a note title.';
  }
  if (value.trim().length > 160) {
    return 'The title must be at most 160 characters.';
  }
  return null;
}