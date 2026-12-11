import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:localsend_app/gen/strings.g.dart';
import 'package:localsend_app/provider/device_info_provider.dart';
import 'package:localsend_app/provider/http_provider.dart';
import 'package:localsend_isolates/model/device.dart';
import 'package:localsend_isolates/rust/api/model.dart';
import 'package:localsend_isolates/util/rust.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:refena_flutter/refena_flutter.dart';

/// Scans a Seal Local pairing code, then verifies the advertised device
/// through the normal LocalSend registration handshake before returning it.
class QrPairingDialog extends StatefulWidget {
  const QrPairingDialog({super.key});

  @override
  State<QrPairingDialog> createState() => _QrPairingDialogState();
}

class _QrPairingDialogState extends State<QrPairingDialog> with Refena {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.qrCode],
  );
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_busy) return;
    final raw = capture.barcodes.isEmpty ? null : capture.barcodes.first.rawValue;
    if (raw == null || raw.isEmpty) return;

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic> || decoded['type'] != 'seal-local-pair' || decoded['version'] != 1) {
        throw const FormatException('This is not a Seal Local pairing code.');
      }

      final ips = (decoded['ips'] as List<dynamic>?)?.whereType<String>().toList() ?? const <String>[];
      final port = decoded['port'];
      final https = decoded['https'];
      final expectedFingerprint = decoded['fingerprint'];
      if (ips.isEmpty || port is! int || port < 1 || port > 65535 || https is! bool || expectedFingerprint is! String || expectedFingerprint.isEmpty) {
        throw const FormatException('The pairing code is incomplete.');
      }

      final payload = ref.read(deviceFullInfoProvider).toRegisterDto();
      Object? lastError;
      for (final ip in ips) {
        try {
          final response = await ref.read(httpProvider).discovery.register(
            protocol: https ? ProtocolType.https : ProtocolType.http,
            ip: ip,
            port: port,
            payload: payload,
          );
          if (response.body.token.toUpperCase() != expectedFingerprint.toUpperCase()) {
            throw const FormatException('The device identity does not match this QR code.');
          }
          if (!mounted) return;
          Navigator.of(context).pop(response.body.toDevice(ip, port, https));
          return;
        } catch (error) {
          lastError = error;
          if (error is FormatException) rethrow;
        }
      }
      throw lastError ?? const FormatException('Could not connect to this device.');
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = error is FormatException ? error.message : error.humanErrorMessage;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(t.dialogs.qr.title),
      content: SizedBox(
        width: 300,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    MobileScanner(controller: _controller, onDetect: _onDetect),
                    if (_busy)
                      const ColoredBox(
                        color: Color(0x88000000),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _busy ? 'Verifying device…' : 'Scan the Seal Local pairing QR code on the other device.',
              textAlign: TextAlign.center,
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error), textAlign: TextAlign.center),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(t.general.close)),
      ],
    );
  }
}
