// Backend se profile completion ki information
class ProfileCompletion {
  final int percentage;
  final List<String> missingFields;

  ProfileCompletion({required this.percentage, required this.missingFields});

  // JSON data ko Dart object mein convert karo
  factory ProfileCompletion.fromJson(Map<String, dynamic> json) {
    return ProfileCompletion(
      percentage: json['percentage'] as int,

      missingFields: List<String>.from(json['missingFields']),
    );
  }
}

// Driver ride publish kar sakta hai ya nahi
class DriverEligibility {
  final bool driverVerified;
  final bool hasVerifiedVehicle;
  final bool canPublishRide;

  final String status;
  final List<String> missingRequirements;

  DriverEligibility({
    required this.driverVerified,
    required this.hasVerifiedVehicle,
    required this.canPublishRide,
    required this.status,
    required this.missingRequirements,
  });

  // Backend JSON se eligibility object banao
  factory DriverEligibility.fromJson(Map<String, dynamic> json) {
    return DriverEligibility(
      driverVerified: json['driverVerified'] as bool,

      hasVerifiedVehicle: json['hasVerifiedVehicle'] as bool,

      canPublishRide: json['canPublishRide'] as bool,

      status: json['status'] as String,

      missingRequirements: List<String>.from(json['missingRequirements']),
    );
  }
}

// Logged-in user ki complete profile information
class UserProfile {
  final int userId;

  final String? fullName;
  final String? email;
  final String? phoneNumber;
  final String? gender;
  final String? currentMode;

  final DateTime? createdAt;
  final String? profileImageUrl;

  final bool driverVerified;
  final bool emailVerified;
  final bool phoneVerified;

  final int emergencyContactCount;

  final ProfileCompletion profileCompletion;

  // Rider mode mein eligibility null ho sakti hai
  final DriverEligibility? driverEligibility;

  UserProfile({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.gender,
    required this.currentMode,
    required this.createdAt,
    required this.profileImageUrl,
    required this.driverVerified,
    required this.emailVerified,
    required this.phoneVerified,
    required this.emergencyContactCount,
    required this.profileCompletion,
    required this.driverEligibility,
  });

  // Backend JSON ko UserProfile object mein convert karo
  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      userId: json['userId'] as int,

      fullName: json['fullName'] as String?,
      email: json['email'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
      gender: json['gender'] as String?,
      currentMode: json['currentMode'] as String?,

      // Account creation date ko DateTime mein convert karo
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),

      profileImageUrl: json['profileImageUrl'] as String?,

      driverVerified: json['driverVerified'] as bool,
      emailVerified: json['emailVerified'] as bool,
      phoneVerified: json['phoneVerified'] as bool,

      emergencyContactCount: json['emergencyContactCount'] as int,

      // Nested profile completion object banao
      profileCompletion: ProfileCompletion.fromJson(
        json['profileCompletion'] as Map<String, dynamic>,
      ),

      // Driver mode mein eligibility object receive hoga
      driverEligibility: json['driverEligibility'] == null
          ? null
          : DriverEligibility.fromJson(
              json['driverEligibility'] as Map<String, dynamic>,
            ),
    );
  }
}
