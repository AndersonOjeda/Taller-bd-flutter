# Taller de Base de Datos - Flutter

Una aplicación Flutter para gestionar estudiantes y notas con soporte para SQLite y Hive como bases de datos.

## Características

- ✅ Gestión completa de estudiantes (CRUD)
- ✅ Gestión completa de notas (CRUD)
- ✅ Soporte para SQLite y Hive
- ✅ Cambio dinámico entre bases de datos
- ✅ Búsqueda y filtrado de datos
- ✅ Cálculo automático de promedios
- ✅ Interfaz de usuario moderna y responsiva
- ✅ Validación de formularios

## Estructura del Proyecto

```
lib/
├── database/
│   ├── database_helper.dart    # Helper para SQLite
│   └── hive_helper.dart        # Helper para Hive
├── models/
│   ├── estudiante.dart         # Modelo de Estudiante
│   ├── estudiante.g.dart       # Adaptador Hive generado
│   ├── nota.dart               # Modelo de Nota
│   └── nota.g.dart             # Adaptador Hive generado
├── providers/
│   ├── estudiante_provider.dart # Provider para gestión de estudiantes
│   └── nota_provider.dart       # Provider para gestión de notas
├── screens/
│   ├── home_screen.dart                 # Pantalla principal
│   ├── estudiantes_screen.dart          # Lista de estudiantes
│   ├── add_edit_estudiante_screen.dart  # Formulario de estudiantes
│   ├── notas_screen.dart                # Lista de notas
│   └── add_edit_nota_screen.dart        # Formulario de notas
└── main.dart                   # Punto de entrada de la aplicación
```

## Dependencias

- `flutter`: Framework de desarrollo
- `sqflite`: Base de datos SQLite
- `hive`: Base de datos NoSQL
- `hive_flutter`: Integración de Hive con Flutter
- `provider`: Gestión de estado
- `intl`: Internacionalización y formateo de fechas
- `path`: Manejo de rutas de archivos

### Dependencias de desarrollo

- `hive_generator`: Generador de adaptadores Hive
- `build_runner`: Herramienta de generación de código

## Instalación y Configuración

1. **Clonar o descargar el proyecto**

2. **Instalar dependencias**
   ```bash
   flutter pub get
   ```

3. **Generar adaptadores de Hive**
   ```bash
   flutter packages pub run build_runner build
   ```

4. **Ejecutar la aplicación**
   ```bash
   flutter run
   ```

## Uso de la Aplicación

### Dashboard
- Muestra estadísticas generales
- Indica la base de datos actualmente en uso
- Permite cambiar entre SQLite y Hive

### Gestión de Estudiantes
- **Agregar**: Botón flotante (+) en la pestaña de estudiantes
- **Buscar**: Campo de búsqueda en la parte superior
- **Filtrar**: Por carrera usando el dropdown
- **Editar**: Tocar el menú de opciones (⋮) en cada estudiante
- **Eliminar**: Opción en el menú de cada estudiante
- **Ver detalles**: Tocar directamente sobre un estudiante

### Gestión de Notas
- **Agregar**: Botón flotante (+) en la pestaña de notas
- **Buscar**: Campo de búsqueda en la parte superior
- **Filtrar**: Por materia y/o estudiante usando los dropdowns
- **Editar**: Tocar el menú de opciones (⋮) en cada nota
- **Eliminar**: Opción en el menú de cada nota
- **Ver detalles**: Tocar directamente sobre una nota

### Cambio de Base de Datos
- Usar el ícono de almacenamiento (📦) en la barra superior
- Seleccionar entre SQLite o Hive
- Los datos se cargan automáticamente desde la base seleccionada

## Modelos de Datos

### Estudiante
- `id`: Identificador único
- `codigo`: Código del estudiante
- `nombres`: Nombres del estudiante
- `apellidos`: Apellidos del estudiante
- `email`: Correo electrónico
- `telefono`: Número de teléfono
- `carrera`: Carrera que estudia
- `fechaNacimiento`: Fecha de nacimiento
- `fechaRegistro`: Fecha de registro en el sistema

### Nota
- `id`: Identificador único
- `estudianteId`: ID del estudiante asociado
- `materia`: Nombre de la materia
- `calificacion`: Calificación numérica (0.0 - 5.0)
- `tipoEvaluacion`: Tipo de evaluación (Parcial, Final, Quiz, etc.)
- `fecha`: Fecha de la evaluación
- `observaciones`: Comentarios adicionales (opcional)
- `fechaRegistro`: Fecha de registro en el sistema

## Características Técnicas

### Gestión de Estado
- Utiliza Provider para la gestión de estado
- Separación clara entre lógica de negocio y UI
- Notificación automática de cambios a la interfaz

### Persistencia de Datos
- **SQLite**: Base de datos relacional tradicional
- **Hive**: Base de datos NoSQL rápida y eficiente
- Cambio dinámico entre ambas sin reiniciar la aplicación

### Validaciones
- Formularios con validación en tiempo real
- Verificación de formatos de email y teléfono
- Validación de rangos de calificaciones
- Prevención de datos duplicados

### Interfaz de Usuario
- Diseño Material Design
- Navegación por pestañas
- Búsqueda y filtrado en tiempo real
- Diálogos de confirmación para acciones destructivas
- Indicadores de estado de carga
- Mensajes de retroalimentación (SnackBars)

## Comandos Útiles

```bash
# Instalar dependencias
flutter pub get

# Generar código (adaptadores Hive)
flutter packages pub run build_runner build

# Limpiar y regenerar código
flutter packages pub run build_runner build --delete-conflicting-outputs

# Ejecutar en modo debug
flutter run

# Ejecutar en modo release
flutter run --release

# Analizar código
flutter analyze

# Ejecutar tests
flutter test
```

## Solución de Problemas

### Error de adaptadores Hive
Si encuentras errores relacionados con adaptadores Hive:
```bash
flutter packages pub run build_runner build --delete-conflicting-outputs
```

### Error de dependencias
Si hay conflictos de dependencias:
```bash
flutter clean
flutter pub get
```

### Error de base de datos
Si hay problemas con la base de datos, la aplicación creará automáticamente nuevas instancias limpias.

## Contribución

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## Licencia

Este proyecto está bajo la Licencia MIT - ver el archivo [LICENSE](LICENSE) para más detalles.