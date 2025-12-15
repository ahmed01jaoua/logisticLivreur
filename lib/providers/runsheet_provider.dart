import 'package:flutter/foundation.dart';
import '../models/runsheet.dart';
import '../services/runsheet_service.dart';

class RunsheetProvider extends ChangeNotifier {
  final RunsheetService _service = RunsheetService();

  List<Runsheet> _runsheets = [];
  Runsheet? _selectedRunsheet;
  bool _isLoading = false;
  String? _errorMessage;

  List<Runsheet> get runsheets => _runsheets;
  Runsheet? get selectedRunsheet => _selectedRunsheet;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchRunsheets() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _runsheets = await _service.fetchRunsheets();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to fetch runsheets: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> selectRunsheet(String runsheetId) async {
    try {
      final runsheet = _runsheets.firstWhere((r) => r.id == runsheetId);
      _selectedRunsheet = runsheet;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Runsheet not found: $e';
      notifyListeners();
    }
  }

  Future<void> validateColi(String coliId, bool isValid) async {
    if (_selectedRunsheet == null) return;

    try {
      final itemIndex =
          _selectedRunsheet!.items.indexWhere((item) => item.id == coliId);
      if (itemIndex == -1) return;

      _selectedRunsheet!.items[itemIndex].status =
          isValid ? ValidationStatus.validated : ValidationStatus.failed;

      await _service.updateRunsheet(_selectedRunsheet!);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to update coli status: $e';
      notifyListeners();
    }
  }

  Future<void> validateColiByQrCode(String qrCode) async {
    if (_selectedRunsheet == null) return;

    try {
      final coli = _selectedRunsheet!.items.firstWhere(
        (item) => item.qrCode == qrCode,
        orElse: () => throw Exception('QR code not found in runsheet'),
      );

      if (coli.status == ValidationStatus.validated) {
        throw Exception('Item already validated');
      }

      coli.status = ValidationStatus.validated;
      await _service.updateRunsheet(_selectedRunsheet!);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'QR validation failed: $e';
      notifyListeners();
      rethrow;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void resetSelection() {
    _selectedRunsheet = null;
    notifyListeners();
  }
}
