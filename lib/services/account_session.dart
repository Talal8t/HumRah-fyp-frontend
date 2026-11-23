import 'package:flutter/foundation.dart';

// Dono modes ek account ki temporary frontend values share karte hain.
class AccountSession extends ChangeNotifier {
  static final AccountSession instance = AccountSession();
  String fullName = '';
  String email = '';
  String? gender;
  String? phoneNumber;
  bool isEmailVerified = false;
  bool isPhoneVerified = false;
  List<Map<String, dynamic>> emergencyContacts = [];
  void loadProfile(Map<String, dynamic> profile) {
    fullName = profile['fullName'] as String? ?? '';
    email = profile['email'] as String? ?? '';
    gender = profile['gender'] as String?;
    phoneNumber = profile['phoneNumber'] as String?;
    isEmailVerified = profile['emailVerified'] == true;
    isPhoneVerified = profile['phoneVerified'] == true;
    notifyListeners();
  }

  void clear() {
    emergencyContacts = [];
    loadProfile({});
  }

  void initialize(String name, String initialEmail) {
    if (fullName.isEmpty) {
      fullName = name;
      email = initialEmail;
    }
  }

  void updatePersonal(Map<String, String?> values) {
    fullName = values['fullName'] ?? fullName;
    gender = values['gender'];
    notifyListeners();
  }

  void updateContact(Map<String, dynamic> values) {
    email = values['email'] as String? ?? email;
    phoneNumber = values['phoneNumber'] as String?;
    isEmailVerified = values['isEmailVerified'] == true;
    isPhoneVerified = values['isPhoneVerified'] == true;
    emergencyContacts = (values['emergencyContacts'] as List)
        .map((c) => Map<String, dynamic>.from(c as Map))
        .toList();
    notifyListeners();
  }

  void updateEmergencyContacts(List<Map<String, dynamic>> contacts) {
    emergencyContacts = contacts
        .map((c) => Map<String, dynamic>.from(c))
        .toList();
    notifyListeners();
  }
}
