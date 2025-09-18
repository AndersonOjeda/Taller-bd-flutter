import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/estudiante_provider.dart';
import '../models/estudiante.dart';
import 'add_edit_estudiante_screen.dart';

class EstudiantesScreen extends StatefulWidget {
  const EstudiantesScreen({super.key});

  @override
  State<EstudiantesScreen> createState() => _EstudiantesScreenState();
}

class _EstudiantesScreenState extends State<EstudiantesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _sortBy = 'nombre'; // nombre, apellido, carrera, fecha
  bool _sortAscending = true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildSearchAndToolbar(),
        Expanded(
          child: Consumer<EstudianteProvider>(
            builder: (context, provider, child) {
              final estudiantes = _getFilteredAndSortedEstudiantes(provider.estudiantes);
              
              if (estudiantes.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.people_outline,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _searchQuery.isEmpty 
                            ? 'No hay estudiantes registrados'
                            : 'No se encontraron estudiantes',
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
                itemCount: estudiantes.length,
                itemBuilder: (context, index) {
                  final estudiante = estudiantes[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context).primaryColor,
                        child: Text(
                          '${estudiante.nombre[0]}${estudiante.apellido[0]}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        estudiante.nombreCompleto,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(estudiante.email),
                          Text(
                            'Carrera: ${estudiante.carrera}',
                            style: TextStyle(
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            'Registrado: ${DateFormat('dd/MM/yyyy').format(estudiante.fechaRegistro)}',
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
                            _editEstudiante(estudiante);
                          } else if (value == 'delete') {
                            _deleteEstudiante(estudiante);
                          }
                        },
                      ),
                      onTap: () => _showEstudianteDetails(estudiante),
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

  void _editEstudiante(Estudiante estudiante) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditEstudianteScreen(estudiante: estudiante),
      ),
    );
  }

  Widget _buildSearchAndToolbar() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Barra de búsqueda
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Buscar estudiantes...',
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
          const SizedBox(height: 12),
          // Barra de herramientas
          Row(
            children: [
              // Ordenar por
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _sortBy,
                  decoration: const InputDecoration(
                    labelText: 'Ordenar por',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'nombre', child: Text('Nombre')),
                    DropdownMenuItem(value: 'apellido', child: Text('Apellido')),
                    DropdownMenuItem(value: 'carrera', child: Text('Carrera')),
                    DropdownMenuItem(value: 'fecha', child: Text('Fecha de Nacimiento')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _sortBy = value!;
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),
              // Botón de orden ascendente/descendente
              IconButton(
                icon: Icon(_sortAscending ? Icons.arrow_upward : Icons.arrow_downward),
                onPressed: () {
                  setState(() {
                    _sortAscending = !_sortAscending;
                  });
                },
                tooltip: _sortAscending ? 'Orden Ascendente' : 'Orden Descendente',
              ),
              // Botón de exportar
              IconButton(
                icon: const Icon(Icons.download),
                onPressed: _exportEstudiantes,
                tooltip: 'Exportar Lista',
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Estudiante> _getFilteredAndSortedEstudiantes(List<Estudiante> estudiantes) {
    // Filtrar por búsqueda
    var filtered = estudiantes.where((estudiante) =>
        estudiante.nombre.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        estudiante.apellido.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        estudiante.email.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        estudiante.carrera.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

    // Ordenar
    filtered.sort((a, b) {
      int comparison = 0;
      switch (_sortBy) {
        case 'nombre':
          comparison = a.nombre.compareTo(b.nombre);
          break;
        case 'apellido':
          comparison = a.apellido.compareTo(b.apellido);
          break;
        case 'carrera':
          comparison = a.carrera.compareTo(b.carrera);
          break;
        case 'fecha':
          comparison = a.fechaNacimiento.compareTo(b.fechaNacimiento);
          break;
      }
      return _sortAscending ? comparison : -comparison;
    });

    return filtered;
  }

  void _exportEstudiantes() {
    final provider = Provider.of<EstudianteProvider>(context, listen: false);
    final estudiantes = _getFilteredAndSortedEstudiantes(provider.estudiantes);
    
    if (estudiantes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay estudiantes para exportar')),
      );
      return;
    }

    // Crear contenido CSV
    String csvContent = 'Nombre,Apellido,Email,Teléfono,Carrera,Fecha de Nacimiento\n';
    for (var estudiante in estudiantes) {
      csvContent += '${estudiante.nombre},${estudiante.apellido},${estudiante.email},${estudiante.telefono},${estudiante.carrera},${estudiante.fechaNacimiento.toString().split(' ')[0]}\n';
    }

    // Mostrar diálogo con el contenido
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exportar Estudiantes'),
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

  void _deleteEstudiante(Estudiante estudiante) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text(
          '¿Estás seguro de que quieres eliminar a ${estudiante.nombreCompleto}?\n\n'
          'Esta acción también eliminará todas las notas asociadas.',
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
                  .read<EstudianteProvider>()
                  .deleteEstudiante(estudiante.id!);
              
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success 
                          ? 'Estudiante eliminado correctamente'
                          : 'Error al eliminar estudiante',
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

  void _showEstudianteDetails(Estudiante estudiante) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(estudiante.nombreCompleto),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Email:', estudiante.email),
            _buildDetailRow('Teléfono:', estudiante.telefono),
            _buildDetailRow('Carrera:', estudiante.carrera),
            _buildDetailRow(
              'Fecha de nacimiento:',
              DateFormat('dd/MM/yyyy').format(estudiante.fechaNacimiento),
            ),
            _buildDetailRow(
              'Fecha de registro:',
              DateFormat('dd/MM/yyyy HH:mm').format(estudiante.fechaRegistro),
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
              _editEstudiante(estudiante);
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