# SIME Inventory - Sistema de Gestión de Inventario

Una aplicación Flutter completa para la gestión de inventario de herramientas de trabajo, diseñada específicamente para la empresa SIME.

## Características Principales

### 🔧 Gestión de Inventario
- **Categorías predefinidas**: Escuadras, Martillos/Mazos, Tornillos, Destornilladores, Llaves, Taladros, Sierras
- **Identificadores únicos automáticos**: Cada herramienta tiene un ID único generado automáticamente
- **Variantes personalizables**: Tamaño, material (hule, metal), y otras especificaciones
- **Control de stock**: Cantidad total y disponible en tiempo real
- **Códigos QR**: Generación automática para cada herramienta

### 📋 Sistema de Préstamos
- **Préstamos por proyecto**: Registro único por proyecto con múltiples herramientas
- **Seguimiento completo**: Fecha de inicio, herramientas prestadas, cantidades
- **Actualizaciones dinámicas**: Agregar herramientas durante el proyecto
- **Control de devoluciones**: Marcar herramientas como devueltas, rotas o perdidas
- **Historial completo**: Registro de todos los préstamos por mes y año

### 📱 Funcionalidades Avanzadas
- **Scanner QR**: Escaneo de códigos QR para registro rápido de herramientas
- **Interfaz responsive**: Optimizada para móvil, tablet y desktop
- **Base de datos local**: SQLite para almacenamiento offline
- **Autenticación**: Sistema de login seguro (admin/admin123 por defecto)

## Estructura del Proyecto

\`\`\`
lib/
├── core/
│   ├── database/
│   │   └── database_helper.dart      # Manejo de SQLite
│   ├── models/
│   │   ├── user.dart                 # Modelo de usuario
│   │   ├── category.dart             # Modelo de categoría
│   │   ├── tool.dart                 # Modelo de herramienta
│   │   └── loan.dart                 # Modelo de préstamo
│   ├── providers/
│   │   ├── auth_provider.dart        # Gestión de autenticación
│   │   ├── inventory_provider.dart   # Gestión de inventario
│   │   └── loan_provider.dart        # Gestión de préstamos
│   └── theme/
│       └── app_theme.dart            # Tema de la aplicación
├── presentation/
│   └── screens/
│       ├── auth/
│       │   └── login_screen.dart     # Pantalla de login
│       ├── main/
│       │   └── main_screen.dart      # Navegación principal
│       ├── dashboard/
│       │   └── dashboard_screen.dart # Dashboard con estadísticas
│       ├── inventory/
│       │   ├── inventory_screen.dart # Gestión de inventario
│       │   └── widgets/              # Componentes de inventario
│       ├── loans/
│       │   ├── loans_screen.dart     # Gestión de préstamos
│       │   └── widgets/              # Componentes de préstamos
│       └── profile/
│           └── profile_screen.dart   # Perfil de usuario
└── main.dart                         # Punto de entrada
\`\`\`

## Instalación y Configuración

### Prerrequisitos
- Flutter SDK (>=3.10.0)
- Dart SDK (>=3.0.0)
- Android Studio / VS Code
- Dispositivo Android/iOS o emulador

### Pasos de instalación

1. **Clonar el repositorio**
\`\`\`bash
git clone <repository-url>
cd sime_inventory
\`\`\`

2. **Instalar dependencias**
\`\`\`bash
flutter pub get
\`\`\`

3. **Ejecutar la aplicación**
\`\`\`bash
flutter run
\`\`\`

### Para diferentes plataformas

**Android:**
\`\`\`bash
flutter build apk --release
\`\`\`

**iOS:**
\`\`\`bash
flutter build ios --release
\`\`\`

**Web:**
\`\`\`bash
flutter build web --release
\`\`\`

**Desktop (Windows/macOS/Linux):**
\`\`\`bash
flutter build windows --release
flutter build macos --release
flutter build linux --release
\`\`\`

## Uso de la Aplicación

### 1. Inicio de Sesión
- Usuario por defecto: `admin`
- Contraseña por defecto: `admin123`
- Puede modificarse desde la sección de Perfil

### 2. Dashboard
- Resumen de herramientas totales y disponibles
- Préstamos activos
- Estadísticas generales del inventario

### 3. Gestión de Inventario
- **Agregar herramientas**: Seleccionar categoría, especificar variantes
- **Editar herramientas**: Modificar cantidades, especificaciones
- **Buscar herramientas**: Por nombre, categoría o identificador
- **Scanner QR**: Escanear códigos para identificación rápida

### 4. Sistema de Préstamos
- **Crear préstamo**: Especificar proyecto, ubicación, fecha
- **Agregar herramientas**: Buscar por nombre/ID o escanear QR
- **Actualizar préstamo**: Agregar más herramientas durante el proyecto
- **Finalizar proyecto**: Marcar como completado
- **Gestionar devoluciones**: Registrar herramientas devueltas/rotas

### 5. Historial
- Ver préstamos por mes/año
- Filtrar por estado (activo, completado, etc.)
- Exportar reportes (funcionalidad futura)

## Reglas de Negocio

### Identificadores de Herramientas
- **Formato**: `[PREFIJO_CATEGORIA]-[NUMERO_SECUENCIAL]`
- **Ejemplo**: `ESQ-001`, `MAR-015`, `TOR-234`
- **Generación automática**: El sistema asigna IDs únicos

### Préstamos por Proyecto
- Un registro único por proyecto
- Múltiples trabajadores pueden usar el mismo registro
- Herramientas pueden agregarse en diferentes fechas
- Seguimiento individual de cada herramienta

### Estados de Herramientas en Préstamos
- **Prestada**: Herramienta en uso en el proyecto
- **Devuelta**: Herramienta regresada al inventario
- **Rota**: Herramienta dañada, no disponible
- **Perdida**: Herramienta extraviada

## Dependencias Principales

\`\`\`yaml
dependencies:
  flutter: sdk
  provider: ^6.1.1          # Gestión de estado
  sqflite: ^2.3.0           # Base de datos SQLite
  qr_code_scanner: ^1.0.1   # Scanner QR
  qr_flutter: ^4.1.0        # Generador QR
  flutter_screenutil: ^5.9.0 # UI responsive
  permission_handler: ^11.0.1 # Permisos de cámara
  intl: ^0.18.1             # Formateo de fechas
  uuid: ^4.1.0              # Generación de IDs únicos
\`\`\`

## Permisos Requeridos

### Android (android/app/src/main/AndroidManifest.xml)
\`\`\`xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
\`\`\`

### iOS (ios/Runner/Info.plist)
\`\`\`xml
<key>NSCameraUsageDescription</key>
<string>Esta aplicación necesita acceso a la cámara para escanear códigos QR</string>
\`\`\`

## Contribución

1. Fork el proyecto
2. Crear una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abrir un Pull Request

## Licencia

Este proyecto está bajo la Licencia MIT - ver el archivo [LICENSE](LICENSE) para más detalles.

## Soporte

Para soporte técnico o reportar bugs, crear un issue en el repositorio del proyecto.

---

**Desarrollado para SIME** - Sistema de Gestión de Inventario de Herramientas
\`\`\`

```dart file="" isHidden
