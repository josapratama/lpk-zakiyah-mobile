import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class QRViewExample extends StatefulWidget {
  const QRViewExample({Key? key}) : super(key: key);

  @override
  State<QRViewExample> createState() => _QRViewExampleState();
}

class _QRViewExampleState extends State<QRViewExample> {
  final MobileScannerController controller = MobileScannerController();
  bool _scanned = false;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Scan QR")),
      body: Column(
        children: <Widget>[
          Expanded(
            flex: 5,
            child: MobileScanner(
              controller: controller,
              onDetect: (capture) {
                final List<Barcode> barcodes = capture.barcodes;
                for (final barcode in barcodes) {
                  if (barcode.rawValue != null && !_scanned) {
                    _handleScannedData(barcode.rawValue!);
                    break;
                  }
                }
              },
            ),
          ),
          Expanded(
            flex: 1,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Arahkan kamera ke QR code'),
                SizedBox(height: AppSpacing.lg),
                ElevatedButton(
                  onPressed: () {
                    // Simulasi hasil scan QR
                    _handleScannedData('https://example.com');
                  },
                  child: const Text('Simulasi Scan (Emulator)'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handleScannedData(String code) async {
    if (_scanned) return;
    _scanned = true;
    controller.stop();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Hasil Scan: $code')),
    );

    if (_isURL(code)) {
      final uri = Uri.parse(code);

      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (mounted) {
          Navigator.of(context).pop();
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tidak bisa membuka link')),
          );
        }
      }
    } else {
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Hasil Scan"),
          content: Text(code),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                controller.start();
                _scanned = false;
              },
              child: const Text("OK"),
            ),
          ],
        ),
      );
    }
  }

  bool _isURL(String data) {
    final uri = Uri.tryParse(data);
    return uri != null &&
        uri.hasScheme &&
        (uri.scheme == "http" || uri.scheme == "https");
  }
}
