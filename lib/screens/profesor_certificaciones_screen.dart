import 'package:certificaciones_frontend/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../models/certificacion.dart';
import '../services/certificacion_service.dart';

class ProfesorCertificacionesScreen extends StatefulWidget {
  const ProfesorCertificacionesScreen({super.key});

  @override
  State<ProfesorCertificacionesScreen> createState() =>
      _ProfesorCertificacionesScreenState();
}

class _ProfesorCertificacionesScreenState
    extends State<ProfesorCertificacionesScreen> {
  final CertificacionService _certificacionService = CertificacionService();
  late Future<List<Certificacion>> _certificacionesFuture;
  bool _enviando = false;

  // VARIABLES PARA BÚSQUEDA
  List<Certificacion> _todasCertificaciones = [];
  List<Certificacion> _certificacionesFiltradas = [];
  final TextEditingController _searchController = TextEditingController();
  String _filtroSeleccionado = 'Todos';
  final List<String> _opcionesFiltro = [
    'Todos',
    'Por código',
    'Por curso',
    'Realizadas',
    'Pendientes',
  ];

  @override
  void initState() {
    super.initState();
    _cargarCertificaciones();
    _searchController.addListener(_filtrarCertificaciones);
  }

  void _cargarCertificaciones() {
    setState(() {
      _certificacionesFuture = _certificacionService.getCertificaciones().then((
        certificaciones,
      ) {
        _todasCertificaciones = certificaciones;
        _certificacionesFiltradas = certificaciones;
        return certificaciones;
      });
    });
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

          case 'Realizadas':
            return cert.realizada &&
                (cert.codigo.toLowerCase().contains(query) ||
                    cert.nombreCurso.toLowerCase().contains(query));

          case 'Pendientes':
            return !cert.realizada &&
                (cert.codigo.toLowerCase().contains(query) ||
                    cert.nombreCurso.toLowerCase().contains(query));

          case 'Todos':
          default:
            return cert.codigo.toLowerCase().contains(query) ||
                cert.nombreCurso.toLowerCase().contains(query);
        }
      }).toList();
    });
  }

  Future<void> _marcarRealizada(int id, bool realizada) async {
    try {
      await _certificacionService.marcarRealizada(id, realizada);
      _cargarCertificaciones();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Estado actualizado'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _enviarActualizaciones() async {
    setState(() {
      _enviando = true;
    });

    try {
      final result = await _certificacionService.enviarActualizaciones();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message']),
            backgroundColor: Colors.green,
          ),
        );
        _cargarCertificaciones();
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (context.mounted) {
        setState(() {
          _enviando = false;
        });
      }
    }
  }

  bool _hayActualizacionesPendientes(List<Certificacion> certificaciones) {
    return certificaciones.any((cert) => cert.realizada);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream, // 👈 FONDO CREMITA GENERAL
      body: Column(
        children: [
          // BARRA DE BÚSQUEDA - FONDO CREMITA (mismo que fondo)
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.cream, // 👈 MISMO COLOR CREMITA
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
                          selectedColor: AppColors.secondary.withOpacity(0.2),
                          checkmarkColor: AppColors.secondary,
                          backgroundColor:
                              Colors.white, // 👈 CHIP CON FONDO BLANCO
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 10),
                // Campo de búsqueda - FONDO BLANCO
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Buscar en mis certificaciones...',
                    prefixIcon: Icon(Icons.search, color: AppColors.secondary),
                    fillColor: Colors.white,
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: AppColors.secondary,
                        width: 1,
                      ),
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
                        const Icon(Icons.error, color: Colors.red, size: 50),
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
                              ? 'No tienes certificaciones asignadas'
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
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    cert.codigo,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: cert.realizada
                                        ? Colors.green
                                        : AppColors.pending,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    cert.realizada ? 'Realizada' : 'Pendiente',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              cert.nombreCurso,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            if (cert.descripcion != null &&
                                cert.descripcion!.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                cert.descripcion!,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                            if (cert.fechaExpiracion != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Expira: ${cert.fechaExpiracion}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.red[300],
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: CheckboxListTile(
                                    title: const Text('Marcar como realizada'),
                                    value: cert.realizada,
                                    onChanged: (value) {
                                      if (value != null) {
                                        _marcarRealizada(cert.id, value);
                                      }
                                    },
                                    contentPadding: EdgeInsets.zero,
                                    controlAffinity:
                                        ListTileControlAffinity.leading,
                                    activeColor: AppColors.success,
                                  ),
                                ),
                              ],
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
          // BOTÓN DE ENVIAR - FONDO CREMITA
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.cream, // 👈 MISMO COLOR CREMITA
            ),
            child: FutureBuilder<List<Certificacion>>(
              future: _certificacionesFuture,
              builder: (context, snapshot) {
                final certificaciones = snapshot.data ?? [];
                final hayPendientes =
                    snapshot.hasData && certificaciones.any((c) => c.realizada);

                return ElevatedButton(
                  onPressed: _enviando ? null : _enviarActualizaciones,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 52),
                    backgroundColor: hayPendientes
                        ? AppColors.success
                        : Colors.grey[400],
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: hayPendientes ? 2 : 0,
                  ),
                  child: _enviando
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          hayPendientes
                              ? 'Enviar Actualizaciones al Administrador'
                              : 'No hay actualizaciones pendientes',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                );
              },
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
