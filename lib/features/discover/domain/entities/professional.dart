class Professional {
  const Professional({
    required this.id,
    required this.name,
    required this.role,
    required this.specializations,
    this.isSaved = false,
  });

  final int id;
  final String name;
  final String role;
  final List<String> specializations;
  final bool isSaved;

  Professional copyWith({
    int? id,
    String? name,
    String? role,
    List<String>? specializations,
    bool? isSaved,
  }) {
    return Professional(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      specializations: specializations ?? this.specializations,
      isSaved: isSaved ?? this.isSaved,
    );
  }
}
