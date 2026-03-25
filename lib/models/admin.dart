class Admin {
  final int id;
  final String nombre;
  final String apellidoPaterno;
  final String? apellidoMaterno;
  final String email;
  final bool emailVerificado;

  Admin({
    required this.id,
    required this.nombre,
    required this.apellidoPaterno,
    this.apellidoMaterno,
    required this.email,
    required this.emailVerificado,
  });

  factory Admin.fromJson(Map<String, dynamic> json) {
    return Admin(
      id: json['id'],
      nombre: json['nombre'],
      apellidoPaterno: json['apellido_paterno'],
      apellidoMaterno: json['apellido_materno'],
      email: json['email'],
      emailVerificado: json['email_verificado'] ?? false,
    );
  }

  String get nombreCompleto {
    return '$nombre $apellidoPaterno ${apellidoMaterno ?? ''}'.trim();
  }
}