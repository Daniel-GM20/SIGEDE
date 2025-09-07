#!/bin/bash

# Script para ejecutar la aplicación SIME Inventory en Linux
# Autor: Sistema de Gestión de Inventario SIME

echo "Iniciando SIME Inventory..."
echo "Directorio de la aplicación: $(pwd)"

# Verificar si la aplicación está construida
if [ ! -f "./build/linux/x64/release/bundle/sime_inventory" ]; then
    echo "La aplicación no está construida. Construyendo..."
    flutter build linux --release
fi

# Ejecutar la aplicación
echo "Ejecutando SIME Inventory..."
./build/linux/x64/release/bundle/sime_inventory

echo "SIME Inventory ha terminado."
