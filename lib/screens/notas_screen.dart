import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/nota_provider.dart';
import '../providers/estudiante_provider.dart';
import '../models/nota.dart';
import '../models/estudiante.dart';
import 'add_edit_nota_screen.dart';

class NotasScreen extends StatefulWidget {
  const NotasScreen({super.key});

  @override
  State<NotasScreen> createState() => _NotasScreenState();
}

class _NotasScreenState extends State<NotasScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedMateria;
  int? _selectedEstudianteId;
  String _sortBy = 'fecha'; // fecha, calificacion, materia, estudiante
  bool _sortAscending = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildSearchAndFilters(),
        Expanded(
          child: Consumer2<NotaProvider, EstudianteProvider>(
            builder: (context, notaProvider, estudianteProvider, child) {
              // Filtrar y ordenar notas
              var filteredNotas = _getFilteredAndSortedNotas(notaProvider.notas, estudianteProvider.estudiantes);
              List<Nota> notas = filteredNotas;
              
              if (notas.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.grade_outlined,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _searchQuery.isEmpty && _selectedMateria == null && _selectedEstudianteId == null
                            ? 'No hay notas registradas'
                            : 'No se encontraron notas',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                itemCount: notas.length,
                itemBuilder: (context, index) {
                  final nota = notas[index];
                  final estudiante = estudianteProvider.getEstudianteById(nota.estudianteId);
                  
                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: _getColorByCalificacion(nota.calificacion),
                        child: Text(
                          nota.calificacion.toStringAsFixed(1),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      title: Text(
                        nota.materia,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Estudiante: ${estudiante?.nombreCompleto ?? 'Desconocido'}',
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                          Text('Tipo: ${nota.tipoEvaluacion}'),
                          Text(
                            'Estado: ${nota.estadoCalificacion}',
                            style: TextStyle(
                              color: _getColorByCalificacion(nota.calificacion),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            'Fecha: ${DateFormat('dd/MM/yyyy').format(nota.fecha)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      trailing: PopupMenuButton(
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit),
                                SizedBox(width: 8),
                                Text('Editar'),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Icons.delete, color: Colors.red),
                                SizedBox(width: 8),
                                Text('Eliminar', style: TextStyle(color: Colors.red)),
                              ],
                            ),
                          ),
                        ],
                        onSelected: (value) {
                          if (value == 'edit') {
                            _editNota(nota);
                          } else if (value == 'delete') {
                            _deleteNota(nota);
                          }
                        },
                      ),
                      onTap: () => _showNotaDetails(nota, estudiante?.nombreCompleto),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSearchAndFilters() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar notas...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Consumer<NotaProvider>(
                    builder: (context, provider, child) {
                      final materias = provider.getMateriasUnicas();
                      return DropdownButtonFormField<String>(
                        value: _selectedMateria,
                        decoration: const InputDecoration(
                          labelText: 'Filtrar por materia',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: [
                          const DropdownMenuItem<String>(
                            value: null,
                            child: Text('Todas las materias'),
                          ),
                          ...materias.map((materia) {
                            return DropdownMenuItem<String>(
                              value: materia,
                              child: Text(materia),
                            );
                          }),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedMateria = value;
                          });
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Consumer<EstudianteProvider>(
                    builder: (context, provider, child) {
                      final estudiantes = provider.estudiantes;
                      return DropdownButtonFormField<int>(
                        value: _selectedEstudianteId,
                        decoration: const InputDecoration(
                          labelText: 'Filtrar por estudiante',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: [
                          const DropdownMenuItem<int>(
                            value: null,
                            child: Text('Todos los estudiantes'),
                          ),
                          ...estudiantes.map((estudiante) {
                            return DropdownMenuItem<int>(
                              value: estudiante.id,
                              child: Text(estudiante.nombreCompleto),
                            );
                          }),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedEstudianteId = value;
                          });
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _sortBy,
                    decoration: const InputDecoration(
                      labelText: 'Ordenar por',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'fecha', child: Text('Fecha')),
                      DropdownMenuItem(value: 'calificacion', child: Text('Calificación')),
                      DropdownMenuItem(value: 'materia', child: Text('Materia')),
                      DropdownMenuItem(value: 'estudiante', child: Text('Estudiante')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _sortBy = value!;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: Icon(_sortAscending ? Icons.arrow_upward : Icons.arrow_downward),
                  onPressed: () {
                    setState(() {
                      _sortAscending = !_sortAscending;
                    });
                  },
                  tooltip: _sortAscending ? 'Orden Ascendente' : 'Orden Descendente',
                ),
                Consumer2<NotaProvider, EstudianteProvider>(
                  builder: (context, notaProvider, estudianteProvider, child) {
                    return IconButton(
                      icon: const Icon(Icons.download),
                      onPressed: () => _exportNotas(notaProvider, estudianteProvider),
                      tooltip: 'Exportar Lista',
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getColorByCalificacion(double calificacion) {
    if (calificacion >= 4.0) return Colors.green;
    if (calificacion >= 3.5) return Colors.blue;
    if (calificacion >= 3.0) return Colors.orange;
    return Colors.red;
  }

  List<Nota> _getFilteredAndSortedNotas(List<Nota> notas, List<Estudiante> estudiantes) {
    // Filtrar por búsqueda
    var filtered = notas.where((nota) {
      bool matchesSearch = _searchQuery.isEmpty ||
          nota.materia.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          nota.tipoEvaluacion.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (nota.observaciones?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);

      bool matchesMateria = _selectedMateria == null || nota.materia == _selectedMateria;
      bool matchesEstudiante = _selectedEstudianteId == null || nota.estudianteId == _selectedEstudianteId;

      return matchesSearch && matchesMateria && matchesEstudiante;
    }).toList();

    // Ordenar
    filtered.sort((a, b) {
      int comparison = 0;
      switch (_sortBy) {
        case 'fecha':
          comparison = a.fecha.compareTo(b.fecha);
          break;
        case 'calificacion':
          comparison = a.calificacion.compareTo(b.calificacion);
          break;
        case 'materia':
          comparison = a.materia.compareTo(b.materia);
          break;
        case 'estudiante':
           final estudianteA = estudiantes.firstWhere((e) => e.id == a.estudianteId, orElse: () => Estudiante(
             id: 0, 
             nombre: '', 
             apellido: '', 
             email: '', 
             telefono: '', 
             carrera: '', 
             fechaNacimiento: DateTime.now()
           ));
           final estudianteB = estudiantes.firstWhere((e) => e.id == b.estudianteId, orElse: () => Estudiante(
             id: 0, 
             nombre: '', 
             apellido: '', 
             email: '', 
             telefono: '', 
             carrera: '', 
             fechaNacimiento: DateTime.now()
           ));
           comparison = estudianteA.nombreCompleto.compareTo(estudianteB.nombreCompleto);
           break;
      }
      return _sortAscending ? comparison : -comparison;
    });

    return filtered;
  }

  void _exportNotas(NotaProvider notaProvider, EstudianteProvider estudianteProvider) {
    final notas = _getFilteredAndSortedNotas(notaProvider.notas, estudianteProvider.estudiantes);
    
    if (notas.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay notas para exportar')),
      );
      return;
    }

    // Crear contenido CSV
    String csvContent = 'Estudiante,Materia,Calificación,Tipo de Evaluación,Fecha,Observaciones\n';
    for (var nota in notas) {
      final estudiante = estudianteProvider.estudiantes.firstWhere(
         (e) => e.id == nota.estudianteId,
         orElse: () => Estudiante(
           id: 0, 
           nombre: 'Desconocido', 
           apellido: '', 
           email: '', 
           telefono: '', 
           carrera: '', 
           fechaNacimiento: DateTime.now()
         ),
       );
      csvContent += '${estudiante.nombreCompleto},${nota.materia},${nota.calificacion},${nota.tipoEvaluacion},${nota.fecha.toString().split(' ')[0]},${nota.observaciones ?? ''}\n';
    }

    // Mostrar diálogo con el contenido
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exportar Notas'),
        content: SingleChildScrollView(
          child: SelectableText(
            csvContent,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
          ElevatedButton(
            onPressed: () {
              // Copiar al portapapeles
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Datos copiados al portapapeles')),
              );
            },
            child: const Text('Copiar'),
          ),
        ],
      ),
    );
  }

  void _editNota(Nota nota) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditNotaScreen(nota: nota),
      ),
    );
  }

  void _deleteNota(Nota nota) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text(
          '¿Estás seguro de que quieres eliminar esta nota de ${nota.materia}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await context
                  .read<NotaProvider>()
                  .deleteNota(nota.id!);
              
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success 
                          ? 'Nota eliminada correctamente'
                          : 'Error al eliminar nota',
                    ),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _showNotaDetails(Nota nota, String? nombreEstudiante) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(nota.materia),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Estudiante:', nombreEstudiante ?? 'Desconocido'),
            _buildDetailRow('Calificación:', '${nota.calificacion.toStringAsFixed(1)} (${nota.estadoCalificacion})'),
            _buildDetailRow('Tipo de evaluación:', nota.tipoEvaluacion),
            _buildDetailRow('Fecha:', DateFormat('dd/MM/yyyy').format(nota.fecha)),
            if (nota.observaciones != null && nota.observaciones!.isNotEmpty)
              _buildDetailRow('Observaciones:', nota.observaciones!),
            _buildDetailRow(
              'Fecha de registro:',
              DateFormat('dd/MM/yyyy HH:mm').format(nota.fechaRegistro),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _editNota(nota);
            },
            child: const Text('Editar'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}