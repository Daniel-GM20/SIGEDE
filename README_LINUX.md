# SIME Inventory - Aplicación Linux

## Descripción
Sistema de gestión de inventario de herramientas para SIME, compilado para Linux.

## Requisitos del Sistema
- Linux x64 (64-bit)
- GTK3 (generalmente incluido en la mayoría de distribuciones Linux)
- Bibliotecas estándar de Linux

## Instalación y Ejecución

### Opción 1: Ejecutar directamente
```bash
# Construir la aplicación (si no está construida)
flutter build linux --release

# Ejecutar la aplicación
./build/linux/x64/release/bundle/sime_inventory
```

### Opción 2: Usar el script de lanzamiento
```bash
# Hacer ejecutable el script (solo la primera vez)
chmod +x run_linux.sh

# Ejecutar la aplicación
./run_linux.sh
```

### Opción 3: Ejecutar en modo desarrollo
```bash
# Ejecutar en modo debug
flutter run -d linux

# Ejecutar en modo release
flutter run -d linux --release
```

## Estructura de Archivos
```
build/linux/x64/release/bundle/
├── sime_inventory          # Ejecutable principal
├── lib/                    # Bibliotecas compartidas
│   ├── libapp.so
│   └── libflutter_linux_gtk.so
└── data/                   # Recursos de la aplicación
    ├── flutter_assets/
    └── icudtl.dat
```

## Características
- ✅ Interfaz de usuario moderna con Material Design
- ✅ Gestión de inventario de herramientas
- ✅ Sistema de préstamos
- ✅ Escáner QR integrado
- ✅ Base de datos SQLite local
- ✅ Interfaz responsive

## Solución de Problemas

### Error: "No such file or directory"
Asegúrate de que la aplicación esté construida:
```bash
flutter build linux --release
```

### Error: "Permission denied"
Haz el archivo ejecutable:
```bash
chmod +x build/linux/x64/release/bundle/sime_inventory
```

### Error de dependencias GTK
En Ubuntu/Debian:
```bash
sudo apt-get install libgtk-3-0 libxss1 libgconf-2-4
```

En Fedora/RHEL:
```bash
sudo dnf install gtk3 libXScrnSaver GConf2
```

## Desarrollo
Para modificar la aplicación:
1. Edita los archivos en `lib/`
2. Ejecuta `flutter run -d linux` para probar cambios
3. Ejecuta `flutter build linux --release` para crear una nueva versión

## Soporte
Para reportar problemas o solicitar características, contacta al equipo de desarrollo de SIME.
