// Khali secondary contact allowed hai; login wala contact zaroori hai.
String? validateSignupContact(
  String? value, {
  required bool isEmail,
  bool optional = false,
}) {
  final contact = (value ?? '').trim();
  if (contact.isEmpty) {
    if (optional) return null;
    return isEmail ? 'Enter your email address' : 'Enter your phone number';
  }

  if (isEmail) {
    final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+$');
    return contact.length <= 256 && emailPattern.hasMatch(contact)
        ? null
        : 'Enter a valid email address';
  }

  final phone = contact.replaceAll(RegExp(r'[ -]'), '');
  return RegExp(r'^(03[0-9]{9}|\+923[0-9]{9})$').hasMatch(phone)
      ? null
      : 'Enter a valid Pakistani mobile number';
}
