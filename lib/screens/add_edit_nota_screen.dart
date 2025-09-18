import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/nota_provider.dart';
import '../providers/estudiante_provider.dart';
import '../models/nota.dart';
import '../models/estudiante.dart';

class AddEditNotaScreen extends StatefulWidget {
  final Nota? nota;

  const AddEditNotaScreen({super.key, this.nota});

  @override
  State<AddEditNotaScreen> createState() => _AddEditNotaScreenState();
}

class _AddEditNotaScreenState extends State<AddEditNotaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _materiaController = TextEditingController();
  final _calificacionController = TextEditingController();
  final _observacionesController = TextEditingController();
  
  Estudiante? _estudianteSeleccionado;
  String _tipoEvaluacion = 'Parcial';
  DateTime _fechaSeleccionada = DateTime.now();
  bool _isLoading = false;

  final List<String> _tiposEvaluacion = [
    'Parcial',
    'Final',
    'Quiz',
    'Taller',
    'Proyecto',
    'Exposición',
    'Laboratorio',
    'Ensayo',
    'Otro'
  ];

  @override
  void initState() {
    super.initState();
    if (widget.nota != null) {
      _initializeWithExistingNota();
    }
  }

  void _initializeWithExistingNota() {
    final nota = widget.nota!;
    _materiaController.text = nota.materia;
    _calificacionController.text = nota.calificacion.toString();
    _observacionesController.text = nota.observaciones ?? '';
    _tipoEvaluacion = nota.tipoEvaluacion;
    _fechaSeleccionada = nota.fecha;
    
    // Buscar el estudiante correspondiente
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final estudianteProvider = context.read<EstudianteProvider>();
      _estudianteSeleccionado = estudianteProvider.getEstudianteById(nota.estudianteId);
      setState(() {});
    });
  }

  @override
  void dispose() {
    _materiaController.dispose();
    _calificacionController.dispose();
    _observacionesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.nota == null ? 'Agregar Nota' : 'Editar Nota'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Información de la Nota',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildEstudianteSelector(),
                      const SizedBox(height: 16),
                      _buildMateriaField(),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: _buildCalificacionField()),
                          const SizedBox(width: 16),
                          Expanded(child: _buildTipoEvaluacionField()),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildFechaField(),
                      const SizedBox(height: 16),
                      _buildObservacionesField(),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancelar'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveNota,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Text(widget.nota == null ? 'Guardar' : 'Actualizar'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEstudianteSelector() {
    return Consumer<EstudianteProvider>(
      builder: (context, provider, child) {
        final estudiantes = provider.estudiantes;
        
        if (estudiantes.isEmpty) {
          return Card(
            color: Colors.orange[50],
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.warning, color: Colors.orange),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'No hay estudiantes registrados. Agrega estudiantes primero.',
                      style: TextStyle(color: Colors.orange),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return DropdownButtonFormField<Estudiante>(
          value: _estudianteSeleccionado,
          decoration: const InputDecoration(
            labelText: 'Estudiante *',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.person),
          ),
          items: estudiantes.map((estudiante) {
            return DropdownMenuItem<Estudiante>(
              value: estudiante,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    estudiante.nombreCompleto,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  Text(
                    'ID: ${estudiante.id}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _estudianteSeleccionado = value;
            });
          },
          validator: (value) {
            if (value == null) {
              return 'Por favor selecciona un estudiante';
            }
            return null;
          },
        );
      },
    );
  }

  Widget _buildMateriaField() {
    return TextFormField(
      controller: _materiaController,
      decoration: const InputDecoration(
        labelText: 'Materia *',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.book),
        hintText: 'Ej: Matemáticas, Historia, Ciencias',
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Por favor ingresa la materia';
        }
        if (value.trim().length < 2) {
          return 'La materia debe tener al menos 2 caracteres';
        }
        return null;
      },
    );
  }

  Widget _buildCalificacionField() {
    return TextFormField(
      controller: _calificacionController,
      decoration: const InputDecoration(
        labelText: 'Calificación *',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.grade),
        hintText: '0.0 - 5.0',
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Por favor ingresa la calificación';
        }
        
        final calificacion = double.tryParse(value.trim());
        if (calificacion == null) {
          return 'Ingresa un número válido';
        }
        
        if (calificacion < 0.0 || calificacion > 5.0) {
          return 'La calificación debe estar entre 0.0 y 5.0';
        }
        
        return null;
      },
    );
  }

  Widget _buildTipoEvaluacionField() {
    return DropdownButtonFormField<String>(
      value: _tipoEvaluacion,
      decoration: const InputDecoration(
        labelText: 'Tipo de Evaluación',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.assignment),
      ),
      items: _tiposEvaluacion.map((tipo) {
        return DropdownMenuItem<String>(
          value: tipo,
          child: Text(tipo),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _tipoEvaluacion = value!;
        });
      },
    );
  }

  Widget _buildFechaField() {
    return InkWell(
      onTap: _selectDate,
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Fecha de la Evaluación',
          border: OutlineInputBorder(),
          prefixIcon: Icon(Icons.calendar_today),
        ),
        child: Text(
          DateFormat('dd/MM/yyyy').format(_fechaSeleccionada),
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }

  Widget _buildObservacionesField() {
    return TextFormField(
      controller: _observacionesController,
      decoration: const InputDecoration(
        labelText: 'Observaciones (Opcional)',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.note),
        hintText: 'Comentarios adicionales sobre la evaluación',
      ),
      maxLines: 3,
      maxLength: 500,
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _fechaSeleccionada,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (picked != null && picked != _fechaSeleccionada) {
      setState(() {
        _fechaSeleccionada = picked;
      });
    }
  }

  Future<void> _saveNota() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_estudianteSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor selecciona un estudiante'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final nota = Nota(
        id: widget.nota?.id,
        estudianteId: _estudianteSeleccionado!.id!,
        materia: _materiaController.text.trim(),
        calificacion: double.parse(_calificacionController.text.trim()),
        tipoEvaluacion: _tipoEvaluacion,
        fecha: _fechaSeleccionada,
        observaciones: _observacionesController.text.trim().isEmpty 
            ? null 
            : _observacionesController.text.trim(),
        fechaRegistro: widget.nota?.fechaRegistro ?? DateTime.now(),
      );

      final notaProvider = context.read<NotaProvider>();
      bool success;

      if (widget.nota == null) {
        success = await notaProvider.addNota(nota);
      } else {
        success = await notaProvider.updateNota(nota);
      }

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                widget.nota == null 
                    ? 'Nota agregada correctamente'
                    : 'Nota actualizada correctamente',
              ),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                widget.nota == null 
                    ? 'Error al agregar la nota'
                    : 'Error al actualizar la nota',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}