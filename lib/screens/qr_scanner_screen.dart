import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/runsheet_provider.dart';
import '../widgets/qr_code_input_widget.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({Key? key}) : super(key: key);

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  final TextEditingController _qrController = TextEditingController();
  bool _isScanning = false;
  String? _lastScannedQR;
  bool? _lastScanResult;

  @override
  void dispose() {
    _qrController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Code Scanner'),
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const SizedBox(height: 24),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.blue, width: 2),
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      Icons.qr_code_2,
                      size: 80,
                      color: Colors.blue[600],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Position QR code in frame',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Point your device camera at the QR code to scan it automatically',
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Or enter QR code manually:',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              QRCodeInputWidget(
                controller: _qrController,
                onSubmitted: (qrCode) => _handleQRScan(qrCode),
              ),
              const SizedBox(height: 32),
              if (_lastScannedQR != null) _buildScanResultWidget(),
              const SizedBox(height: 32),
              Consumer<RunsheetProvider>(
                builder: (context, provider, child) {
                  if (provider.errorMessage != null && provider.errorMessage!.isNotEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        border: Border.all(color: Colors.red),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline, color: Colors.red),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              provider.errorMessage ?? '',
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 20),
                            onPressed: () => provider.clearError(),
                          ),
                        ],
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  child: Text('Close Scanner'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleQRScan(String qrCode) async {
    if (qrCode.isEmpty) return;

    setState(() {
      _isScanning = true;
      _lastScannedQR = qrCode;
      _lastScanResult = null;
    });

    try {
      await context.read<RunsheetProvider>().validateColiByQrCode(qrCode);

      setState(() {
        _lastScanResult = true;
      });

      _qrController.clear();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('QR code validated successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _lastScanResult = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Scan failed: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } finally {
      setState(() {
        _isScanning = false;
      });

      if (_lastScanResult == true) {
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            setState(() {
              _lastScannedQR = null;
              _lastScanResult = null;
            });
          }
        });
      }
    }
  }

  Widget _buildScanResultWidget() {
    final isSuccess = _lastScanResult == true;
    final color = isSuccess ? Colors.green : Colors.red;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(
            isSuccess ? Icons.check_circle : Icons.error_circle,
            color: color,
            size: 48,
          ),
          const SizedBox(height: 12),
          Text(
            isSuccess ? 'Item Validated' : 'Validation Failed',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(color: color, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'QR Code: $_lastScannedQR',
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          if (!isSuccess) ...[
            const SizedBox(height: 8),
            Text(
              'This QR code was not found in the runsheet',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
