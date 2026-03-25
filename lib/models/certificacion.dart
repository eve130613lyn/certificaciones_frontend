class Certificacion {
  final int id;
  final String codigo;
  final String nombreCurso;
  final String? descripcion;
  final String? fechaExpiracion;
  final int? profesorId;
  final bool realizada;
  final bool activo;
  final bool enviado;
  final bool actualizacionEnviada;
  final Map<String, dynamic>? profesor;

  Certificacion({
    required this.id,
    required this.codigo,
    required this.nombreCurso,
    this.descripcion,
    this.fechaExpiracion,
    this.profesorId,
    required this.realizada,
    required this.activo,
    required this.enviado,
    required this.actualizacionEnviada,
    this.profesor,
  });

  factory Certificacion.fromJson(Map<String, dynamic> json) {
    return Certificacion(
      id: json['id'],
      codigo: json['codigo'],
      nombreCurso: json['nombre_curso'],
      descripcion: json['descripcion'],
      fechaExpiracion: json['fecha_expiracion'],
      profesorId: json['profesor_id'],
      realizada: json['realizada'] ?? false,
      activo: json['activo'] ?? true,
      enviado: json['enviado'] ?? false,
      actualizacionEnviada: json['actualizacion_enviada'] ?? false,
      profesor: json['profesor'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codigo': codigo,
      'nombre_curso': nombreCurso,
      'descripcion': descripcion,
      'fecha_expiracion': fechaExpiracion,
      'profesor_id': profesorId,
      'realizada': realizada,
    };
  }
}
