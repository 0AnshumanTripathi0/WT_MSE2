class Collaborator {
  final String name;
  final String email;
  final String role;

  const Collaborator({required this.name, required this.email, required this.role});

  Collaborator copyWith({String? name, String? email, String? role}) {
    return Collaborator(
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
    );
  }

  Map<String, dynamic> toJson() => {'name': name, 'email': email, 'role': role};

  factory Collaborator.fromJson(Map<String, dynamic> json) => Collaborator(
        name: json['name'] as String,
        email: json['email'] as String,
        role: json['role'] as String? ?? 'Traveler',
      );
}
