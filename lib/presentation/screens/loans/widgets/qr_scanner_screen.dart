import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/inventory_provider.dart';
import '../../../../core/models/tool.dart';

class QRScannerScreen extends StatefulWidget {
  final Function(Tool) onToolScanned;

  const QRScannerScreen({
    super.key,
    required this.onToolScanned,
  });

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? controller;
  bool isScanning = true;

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Escanear QR'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(isScanning ? Icons.pause : Icons.play_arrow),
            onPressed: () {
              setState(() {
                isScanning = !isScanning;
                if (isScanning) {
                  controller?.resumeCamera();
                } else {
                  controller?.pauseCamera();
                }
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.flash_on),
            onPressed: () => controller?.toggleFlash(),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 4,
            child: QRView(
              key: qrKey,
              onQRViewCreated: _onQRViewCreated,
              overlay: QrScannerOverlayShape(
                borderColor: Theme.of(context).primaryColor,
                borderRadius: 10,
                borderLength: 30,
                borderWidth: 10,
                cutOutSize: 250.w,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Container(
              color: Colors.black,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Apunta la cámara al código QR',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'de la herramienta',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onQRViewCreated(QRViewController controller) {
    this.controller = controller;
    controller.scannedDataStream.listen((scanData) {
      if (scanData.code != null && isScanning) {
        _handleScannedCode(scanData.code!);
      }
    });
  }

  void _handleScannedCode(String code) async {
    setState(() => isScanning = false);
    controller?.pauseCamera();

    final inventoryProvider = context.read<InventoryProvider>();
    
    // Try to find tool by QR code or identifier
    Tool? tool = inventoryProvider.tools.cast<Tool?>().firstWhere(
      (t) => t?.qrCode == code || t?.identifier == code,
      orElse: () => null,
    );

    if (tool != null) {
      // Show confirmation dialog
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Herramienta encontrada'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Identificador: ${tool.identifier}'),
              Text('Nombre: ${tool.name}'),
              if (tool.variant != null) Text('Variante: ${tool.variant}'),
              if (tool.size != null) Text('Tamaño: ${tool.size}'),
              if (tool.material != null) Text('Material: ${tool.material}'),
              SizedBox(height: 8.h),
              Text('Disponibles: ${tool.availableQuantity}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: tool.availableQuantity > 0
                  ? () => Navigator.pop(context, true)
                  : null,
              child: const Text('Agregar'),
            ),
          ],
        ),
      );

      if (confirmed == true) {
        widget.onToolScanned(tool);
        Navigator.pop(context);
      } else {
        setState(() => isScanning = true);
        controller?.resumeCamera();
      }
    } else {
      // Tool not found
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se encontró herramienta con código: $code'),
          backgroundColor: Colors.red,
        ),
      );
      setState(() => isScanning = true);
      controller?.resumeCamera();
    }
  }
}
