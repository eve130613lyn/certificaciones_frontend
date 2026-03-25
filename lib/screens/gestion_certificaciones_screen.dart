import 'package:flutter/material.dart';
import '../models/certificacion.dart';
import '../models/profesor.dart';
import '../services/certificacion_service.dart';
import '../services/profesor_service.dart';
import '../theme/app_colors.dart';

class GestionCertificacionesScreen extends StatefulWidget {
  const GestionCertificacionesScreen({super.key});

  @override
  State<GestionCertificacionesScreen> createState() =>
      _GestionCertificacionesScreenState();
}

class _GestionCertificacionesScreenState
    extends State<GestionCertificacionesScreen> {
  final CertificacionService _certificacionService = CertificacionService();
  final ProfesorService _profesorService = ProfesorService();

  late Future<List<Certificacion>> _certificacionesFuture;
  List<Profesor> _profesores = [];
  bool _profesoresCargados = false;

  // VARIABLES PARA BÚSQUEDA
  List<Certificacion> _todasCertificaciones = [];
  List<Certificacion> _certificacionesFiltradas = [];
  final TextEditingController _searchController = TextEditingController();
  String _filtroSeleccionado = 'Todos';
  final List<String> _opcionesFiltro = [
    'Todos',
    'Por código',
    'Por curso',
    'Por profesor',
    'Realizadas',
    'Pendientes',
  ];

  final GlobalKey<State> _botonesKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _cargarDatos();
    _searchController.addListener(_filtrarCertificaciones);
  }

  Future<void> _cargarDatos() async {
    _cargarCertificaciones();
    if (_profesores.isEmpty && !_profesoresCargados) {
      await _cargarProfesores();
    }
  }

  void _actualizarBotones() {
    setState(() {});
  }

  void _cargarCertificaciones() {
    setState(() {
      _certificacionesFuture = _certificacionService.getCertificaciones().then((
        certificaciones,
      ) {
        _todasCertificaciones = certificaciones.where((cert) {
          if (cert.realizada && !cert.actualizacionEnviada) {
            return false;
          }
          return true;
        }).toList();
        _certificacionesFiltradas = _todasCertificaciones;
        _actualizarBotones();
        return certificaciones;
      });
    });
  }

  Future<void> _cargarProfesores() async {
    try {
      final nuevosProfesores = await _profesorService.getProfesores();
      setState(() {
        _profesores = nuevosProfesores;
        _profesoresCargados = true;
      });
    } catch (e) {
      print('Error cargando profesores: $e');
    }
  }

  void _filtrarCertificaciones() {
    String query = _searchController.text.toLowerCase();

    if (query.isEmpty) {
      setState(() {
        _certificacionesFiltradas = _todasCertificaciones;
      });
      return;
    }

    setState(() {
      _certificacionesFiltradas = _todasCertificaciones.where((cert) {
        switch (_filtroSeleccionado) {
          case 'Por código':
            return cert.codigo.toLowerCase().contains(query);
          case 'Por curso':
            return cert.nombreCurso.toLowerCase().contains(query);
          case 'Por profesor':
            String nombreProfesor = _getNombreProfesor(cert).toLowerCase();
            return nombreProfesor.contains(query);
          case 'Realizadas':
            return cert.realizada &&
                (cert.codigo.toLowerCase().contains(query) ||
                    cert.nombreCurso.toLowerCase().contains(query) ||
                    _getNombreProfesor(cert).toLowerCase().contains(query));
          case 'Pendientes':
            return !cert.realizada &&
                (cert.codigo.toLowerCase().contains(query) ||
                    cert.nombreCurso.toLowerCase().contains(query) ||
                    _getNombreProfesor(cert).toLowerCase().contains(query));
          case 'Todos':
          default:
            return cert.codigo.toLowerCase().contains(query) ||
                cert.nombreCurso.toLowerCase().contains(query) ||
                _getNombreProfesor(cert).toLowerCase().contains(query);
        }
      }).toList();
    });
  }

  String _getNombreProfesor(Certificacion cert) {
    if (cert.profesorId != null) {
      try {
        final profesor = _profesores.firstWhere((p) => p.id == cert.profesorId);
        return profesor.nombreCompleto;
      } catch (e) {
        if (cert.profesor != null && cert.profesor!.isNotEmpty) {
          final prof = cert.profesor!;
          final nombre = prof['nombre'] ?? '';
          final apellido = prof['apellido_paterno'] ?? '';
          if (nombre.isNotEmpty) {
            return '$nombre $apellido';
          }
        }
      }
    }
    return 'Sin asignar';
  }

  void _mostrarDialogoCertificacion({Certificacion? certificacion}) {
    final formKey = GlobalKey<FormState>();
    final codigoController = TextEditingController(text: certificacion?.codigo);
    final nombreCursoController = TextEditingController(
      text: certificacion?.nombreCurso,
    );
    final descripcionController = TextEditingController(
      text: certificacion?.descripcion ?? '',
    );
    DateTime? fechaExpiracion = certificacion?.fechaExpiracion != null
        ? DateTime.tryParse(certificacion!.fechaExpiracion!)
        : null;
    int? profesorIdSeleccionado = certificacion?.profesorId;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          certificacion == null
              ? 'Nueva Certificación'
              : 'Editar Certificación',
          style: const TextStyle(color: AppColors.primary),
        ),
        content: Container(
          width: MediaQuery.of(context).size.width * 0.8,
          constraints: const BoxConstraints(maxWidth: 500),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: codigoController,
                    decoration: const InputDecoration(
                      labelText: 'Código',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Campo requerido';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: nombreCursoController,
                    decoration: const InputDecoration(
                      labelText: 'Nombre del Certificado',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Campo requerido';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: descripcionController,
                    decoration: const InputDecoration(
                      labelText: 'Descripción',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      fechaExpiracion == null
                          ? 'Seleccionar fecha de expiración'
                          : 'Expira: ${fechaExpiracion.toString().split(' ')[0]}',
                    ),
                    trailing: Icon(
                      Icons.calendar_today,
                      color: AppColors.secondary,
                    ),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: fechaExpiracion ?? DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2030),
                      );
                      if (date != null) {
                        fechaExpiracion = date;
                        (context as Element).markNeedsBuild();
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int?>(
                    decoration: const InputDecoration(
                      labelText: 'Asignar a Profesor',
                      border: OutlineInputBorder(),
                    ),
                    value: profesorIdSeleccionado,
                    items: [
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text('-- Sin asignar --'),
                      ),
                      ..._profesores.map(
                        (profesor) => DropdownMenuItem<int?>(
                          value: profesor.id,
                          child: Text(profesor.nombreCompleto),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      profesorIdSeleccionado = value;
                    },
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey.shade200,
                    foregroundColor: AppColors.textSecondary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Cancelar'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      try {
                        final data = {
                          'codigo': codigoController.text,
                          'nombre_curso': nombreCursoController.text,
                          'descripcion': descripcionController.text,
                          'fecha_expiracion': fechaExpiracion
                              ?.toIso8601String(),
                          'profesor_id': profesorIdSeleccionado,
                        };

                        if (certificacion == null) {
                          await _certificacionService.createCertificacion(data);
                        } else {
                          await _certificacionService.updateCertificacion(
                            certificacion.id,
                            data,
                          );
                        }

                        if (context.mounted) {
                          Navigator.pop(context);
                          _cargarCertificaciones();
                          _actualizarBotones();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                certificacion == null
                                    ? 'Certificación creada'
                                    : 'Certificación actualizada',
                              ),
                              backgroundColor: AppColors.success,
                            ),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Error: $e'),
                              backgroundColor: AppColors.error,
                            ),
                          );
                        }
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text(certificacion == null ? 'Crear' : 'Actualizar'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _eliminarCertificacion(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar'),
        content: const Text('¿Eliminar esta certificación?'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context, false),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey.shade200,
                    foregroundColor: AppColors.textSecondary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  child: const Text('Cancelar'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  child: const Text('Eliminar'),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _certificacionService.deleteCertificacion(id);
        _cargarCertificaciones();
        _actualizarBotones();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Certificación eliminada'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $e'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  Future<void> _enviarPorProfesor(int profesorId) async {
    try {
      final result = await _certificacionService.enviarPorProfesor(profesorId);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Certificaciones enviadas'),
            backgroundColor: AppColors.success,
          ),
        );
        _cargarCertificaciones();
        _actualizarBotones();
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al enviar: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _mostrarDialogoCertificacion(),
        backgroundColor: AppColors.accent,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          // BARRA DE BÚSQUEDA
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.cream,
            child: Column(
              children: [
                // Selector de filtro
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _opcionesFiltro.map((opcion) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(opcion),
                          selected: _filtroSeleccionado == opcion,
                          onSelected: (selected) {
                            setState(() {
                              _filtroSeleccionado = opcion;
                              _filtrarCertificaciones();
                            });
                          },
                          selectedColor: AppColors.primary.withOpacity(0.2),
                          checkmarkColor: AppColors.primary,
                          backgroundColor: Colors.white,
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Buscar certificaciones...',
                    prefixIcon: Icon(Icons.search, color: AppColors.secondary),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _filtrarCertificaciones();
                            },
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: FutureBuilder<List<Certificacion>>(
              future: _certificacionesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error, color: AppColors.error, size: 50),
                        const SizedBox(height: 16),
                        Text('Error: ${snapshot.error}'),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _cargarCertificaciones,
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  );
                }

                if (_certificacionesFiltradas.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 80,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _searchController.text.isEmpty
                              ? 'No hay certificaciones registradas'
                              : 'No se encontraron resultados',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _certificacionesFiltradas.length,
                  itemBuilder: (context, index) {
                    final cert = _certificacionesFiltradas[index];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(
                          '${cert.codigo} - ${cert.nombreCurso}',
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Asignado a: ${_getNombreProfesor(cert)}'),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 8,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: cert.realizada
                                        ? AppColors.completed
                                        : AppColors.pending,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    cert.realizada ? 'Realizada' : 'Pendiente',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                if (cert.realizada &&
                                    !cert.actualizacionEnviada)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.warning,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Text(
                                      'Pendiente',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(
                                Icons.edit,
                                color: AppColors.secondary,
                              ),
                              onPressed: () => _mostrarDialogoCertificacion(
                                certificacion: cert,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _eliminarCertificacion(cert.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // BOTONES POR PROFESOR
          Container(
            key: _botonesKey,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 0,
                  blurRadius: 2,
                  offset: const Offset(0, -1),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.send, size: 14, color: AppColors.secondary),
                    const SizedBox(width: 4),
                    Text(
                      'Enviar a:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                if (_profesores.isNotEmpty)
                  SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _profesores.length,
                      itemBuilder: (context, index) {
                        final profesor = _profesores[index];
                        final certificacionesProfesor = _todasCertificaciones
                            .where((c) => c.profesorId == profesor.id)
                            .length;

                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: SizedBox(
                            width: 100,
                            child: ElevatedButton(
                              onPressed:
                                  _todasCertificaciones.any(
                                    (c) => c.profesorId == null,
                                  )
                                  ? null
                                  : () => _enviarPorProfesor(profesor.id),
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    _todasCertificaciones.any(
                                      (c) => c.profesorId == null,
                                    )
                                    ? Colors.grey.shade200
                                    : AppColors.primary,
                                foregroundColor:
                                    _todasCertificaciones.any(
                                      (c) => c.profesorId == null,
                                    )
                                    ? Colors.grey.shade600
                                    : Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 4,
                                ),
                                minimumSize: const Size(100, 36),
                                maximumSize: const Size(100, 36),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation:
                                    _todasCertificaciones.any(
                                      (c) => c.profesorId == null,
                                    )
                                    ? 0
                                    : 1,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    profesor.nombreCompleto,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          _todasCertificaciones.any(
                                            (c) => c.profesorId == null,
                                          )
                                          ? Colors.grey.shade400
                                          : Colors.white.withOpacity(0.3),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '$certificacionesProfesor',
                                      style: TextStyle(
                                        fontSize: 9,
                                        color:
                                            _todasCertificaciones.any(
                                              (c) => c.profesorId == null,
                                            )
                                            ? Colors.grey.shade700
                                            : Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  )
                else if (_profesoresCargados)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text('No hay profesores registrados'),
                    ),
                  )
                else
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text('Cargando profesores...'),
                    ),
                  ),

                if (_todasCertificaciones.any((c) => c.profesorId == null))
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.warning.withOpacity(0.5),
                          width: 0.5,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            color: AppColors.warning,
                            size: 12,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Sin asignar',
                            style: TextStyle(
                              color: AppColors.warning,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.removeListener(_filtrarCertificaciones);
    _searchController.dispose();
    super.dispose();
  }
}
