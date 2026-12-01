// Aik emergency contact ki information store karne ke liye
class EmergencyContactDraft {
  final String contactName;
  final String phoneNumber;
  final String relationship;

  const EmergencyContactDraft({
    required this.contactName,
    required this.phoneNumber,
    required this.relationship,
  });
  // Emergency contact ko backend ke required format mein convert karo
  Map<String, String> toJson() {
    return {
      'contactName': contactName,
      'phoneNumber': phoneNumber,
      'relationship': relationship,
    };
  }
}

// Registration ki tamam information temporarily store karo
class RegistrationDraft {
  // Email ya phone registration method
  final bool useEmail;

  // Registration ke waqt entered email ya phone
  final String identifier;

  // User ke passwords
  final String? password;
  final String? confirmPassword;

  // User ki personal information
  final String? fullName;
  final String? gender;

  // Email signup par phone, phone signup par email
  final String? otherContact;

  // Emergency contacts ki list
  final List<EmergencyContactDraft> emergencyContacts;

  const RegistrationDraft({
    required this.useEmail,
    required this.identifier,
    this.password,
    this.confirmPassword,
    this.fullName,
    this.gender,
    this.otherContact,
    this.emergencyContacts = const [],
  });

  // User ka email address hasil karo
  String? get emailAddress {
    return useEmail ? identifier : otherContact;
  }

  // User ka phone number hasil karo
  String? get phoneNumber {
    return useEmail ? otherContact : identifier;
  }

  // Registration ki tamam information API format mein convert karo
  Map<String, dynamic> toJson() {
    // Emergency contacts ke JSON maps ki khali list banao
    final List<Map<String, String>> contacts = [];

    // Har emergency contact ko Map mein convert karo
    for (final contact in emergencyContacts) {
      contacts.add(contact.toJson());
    }

    // Backend ko required registration information return karo
    return {
      'emailAddress': emailAddress,
      'phoneNumber': phoneNumber,
      'password': password,
      'confirmPassword': confirmPassword,
      'fullName': fullName,
      'gender': gender,
      'emergencyContacts': contacts,
    };
  }
}
