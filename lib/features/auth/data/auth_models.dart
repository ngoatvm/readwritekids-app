/// The signed-in grown-up.
class Caregiver {
  final String id;
  final String email;
  final String? displayName;
  final String role;

  /// Whether the caregiver has confirmed the email address from the emailed link.
  final bool emailVerified;

  const Caregiver({
    required this.id,
    required this.email,
    this.displayName,
    required this.role,
    this.emailVerified = true,
  });

  factory Caregiver.fromJson(Map<String, dynamic> j) => Caregiver(
        id: j['id'] as String,
        email: j['email'] as String,
        displayName: j['displayName'] as String?,
        role: (j['role'] ?? 'CAREGIVER') as String,
        emailVerified: j['emailVerified'] != false,
      );
}
