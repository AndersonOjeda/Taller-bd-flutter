import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/estudiante_provider.dart';
import '../providers/nota_provider.dart';
import 'estudiantes_screen.dart';
import 'add_edit_estudiante_screen.dart';
import 'notas_screen.dart';
import 'add_edit_nota_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final estudianteProvider = context.read<EstudianteProvider>();
    final notaProvider = context.read<NotaProvider>();
    
    await estudianteProvider.loadEstudiantes();
    await notaProvider.loadNotas();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registro de Estudiantes y Notas'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildDashboard(),
          const EstudiantesScreen(),
          const NotasScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Estudiantes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.grade),
            label: 'Notas',
          ),
        ],
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }



  Widget _buildDashboard() {
    return Consumer2<EstudianteProvider, NotaProvider>(
      builder: (context, estudianteProvider, notaProvider, child) {
        final totalEstudiantes = estudianteProvider.estudiantes.length;
        final totalNotas = notaProvider.notas.length;
        
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dashboard',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            const Icon(Icons.people, size: 48, color: Colors.blue),
                            const SizedBox(height: 8),
                            Text(
                              '$totalEstudiantes',
                              style: Theme.of(context).textTheme.headlineLarge,
                            ),
                            const Text('Estudiantes'),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            const Icon(Icons.grade, size: 48, color: Colors.green),
                            const SizedBox(height: 8),
                            Text(
                              '$totalNotas',
                              style: Theme.of(context).textTheme.headlineLarge,
                            ),
                            const Text('Notas'),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Acciones Rápidas',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AddEditEstudianteScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.person_add),
                      label: const Text('Nuevo Estudiante'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AddEditNotaScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.grade),
                      label: const Text('Nueva Nota'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (totalNotas > 0) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Estadísticas de Notas',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                'Promedio General',
                                notaProvider.promedioGeneral.toStringAsFixed(2),
                                Icons.trending_up,
                                _getColorByCalificacion(notaProvider.promedioGeneral),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildStatCard(
                                'Aprobados',
                                '${notaProvider.notasAprobadas}',
                                Icons.check_circle,
                                Colors.green,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildStatCard(
                                'Reprobados',
                                '${notaProvider.notasReprobadas}',
                                Icons.cancel,
                                Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: const TextStyle(fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Color _getColorByCalificacion(double calificacion) {
    if (calificacion >= 4.0) return Colors.green;
    if (calificacion >= 3.5) return Colors.blue;
    if (calificacion >= 3.0) return Colors.orange;
    return Colors.red;
  }

  Widget? _buildFloatingActionButton() {
    if (_selectedIndex == 0) return null;
    
    return FloatingActionButton(
      onPressed: () {
        if (_selectedIndex == 1) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddEditEstudianteScreen(),
            ),
          );
        } else if (_selectedIndex == 2) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddEditNotaScreen(),
            ),
          );
        }
      },
      child: const Icon(Icons.add),
    );
  }
}