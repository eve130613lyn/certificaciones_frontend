class Profesor {
  final int id;
  final String nombre;
  final String apellidoPaterno;
  final String? apellidoMaterno;
  final String email;

  Profesor({
    required this.id,
    required this.nombre,
    required this.apellidoPaterno,
    this.apellidoMaterno,
    required this.email,
  });

  factory Profesor.fromJson(Map<String, dynamic> json) {
    return Profesor(
      id: json['id'],
      nombre: json['nombre'],
      apellidoPaterno: json['apellido_paterno'],
      apellidoMaterno: json['apellido_materno'],
      email: json['email'],
    );
  }

  String get nombreCompleto {
    return '$nombre $apellidoPaterno ${apellidoMaterno ?? ''}'.trim();
  }
}
