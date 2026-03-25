class User {
  final int id;
  final String nombre;
  final String apellidoPaterno;
  final String? apellidoMaterno;
  final String email;
  final int rolId;

  User({
    required this.id,
    required this.nombre,
    required this.apellidoPaterno,
    this.apellidoMaterno,
    required this.email,
    required this.rolId,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      nombre: json['nombre'],
      apellidoPaterno: json['apellido_paterno'],
      apellidoMaterno: json['apellido_materno'],
      email: json['email'],
      rolId: json['rol_id'],
    );
  }

  String get nombreCompleto {
    return '$nombre $apellidoPaterno ${apellidoMaterno ?? ''}'.trim();
  }
}
