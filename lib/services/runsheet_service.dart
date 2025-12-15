import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/runsheet.dart';

class RunsheetService {
  static const String _storageKey = 'runsheets';

  Future<List<Runsheet>> fetchRunsheets() async {
    try {
      // Simulate API call with delay
      await Future.delayed(const Duration(milliseconds: 500));

      // Try to load from local storage
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getString(_storageKey);

      if (stored != null && stored.isNotEmpty) {
        final decoded = jsonDecode(stored) as List<dynamic>;
        return decoded.map((e) => Runsheet.fromJson(e)).toList();
      }

      // Return mock data if no stored data
      return _getMockRunsheets();
    } catch (e) {
      throw Exception('Failed to fetch runsheets: $e');
    }
  }

  Future<void> updateRunsheet(Runsheet runsheet) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getString(_storageKey);

      if (stored != null && stored.isNotEmpty) {
        final decoded = jsonDecode(stored) as List<dynamic>;
        final index = decoded.indexWhere((r) => r['id'] == runsheet.id);

        if (index != -1) {
          decoded[index] = runsheet.toJson();
          await prefs.setString(_storageKey, jsonEncode(decoded));
        }
      }
    } catch (e) {
      throw Exception('Failed to update runsheet: $e');
    }
  }

  List<Runsheet> _getMockRunsheets() {
    final now = DateTime.now();
    return [
      Runsheet(
        id: 'RS001',
        driverId: 'DRV001',
        date: now,
        items: [
          Coli(
            id: 'COLI001',
            qrCode: 'QR001',
            description: 'Package to 123 Main St',
            createdAt: now,
          ),
          Coli(
            id: 'COLI002',
            qrCode: 'QR002',
            description: 'Package to 456 Oak Ave',
            createdAt: now,
          ),
          Coli(
            id: 'COLI003',
            qrCode: 'QR003',
            description: 'Package to 789 Pine Rd',
            createdAt: now,
          ),
        ],
        createdAt: now,
      ),
      Runsheet(
        id: 'RS002',
        driverId: 'DRV001',
        date: now.add(const Duration(days: 1)),
        items: [
          Coli(
            id: 'COLI004',
            qrCode: 'QR004',
            description: 'Package to 321 Elm St',
            createdAt: now,
          ),
          Coli(
            id: 'COLI005',
            qrCode: 'QR005',
            description: 'Package to 654 Maple Dr',
            createdAt: now,
          ),
        ],
        createdAt: now,
      ),
      Runsheet(
        id: 'RS003',
        driverId: 'DRV001',
        date: now.add(const Duration(days: 2)),
        items: [
          Coli(
            id: 'COLI006',
            qrCode: 'QR006',
            description: 'Package to 987 Cedar Ln',
            createdAt: now,
          ),
        ],
        createdAt: now,
      ),
    ];
  }
}
