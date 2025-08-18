/// Pure domain entity for customer without framework dependencies
class CustomerEntity {
  final String? uid;
  final String name;
  final String phone;
  final String email;
  final DateTime? birthDate;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const CustomerEntity({
    this.uid,
    required this.name,
    required this.phone,
    required this.email,
    this.birthDate,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  CustomerEntity copyWith({
    String? uid,
    String? name,
    String? phone,
    String? email,
    DateTime? birthDate,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CustomerEntity(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      birthDate: birthDate ?? this.birthDate,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CustomerEntity &&
        other.uid == uid &&
        other.name == name &&
        other.phone == phone &&
        other.email == email &&
        other.birthDate == birthDate &&
        other.notes == notes;
  }

  @override
  int get hashCode {
    return uid.hashCode ^
        name.hashCode ^
        phone.hashCode ^
        email.hashCode ^
        birthDate.hashCode ^
        notes.hashCode;
  }
}