import 'package:flutter/material.dart';
import '../models/sheet_data.dart';
import '../services/excel_service.dart';

class SheetProvider extends ChangeNotifier {
  SheetData _sheetData = SheetData.empty();
  bool _isLoading = false;

  SheetData get sheetData => _sheetData;
  bool get isLoading => _isLoading;
  bool get hasData => !_sheetData.isEmpty;

  /// Trigger file import UI flow and process data.
  Future<bool> loadFile() async {
    _isLoading = true;
    notifyListeners();

    try {
      SheetData? data = await ExcelService.importFile();
      if (data != null) {
        _sheetData = data;
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint('Error loading file: $e');
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  /// Export the current table.
  Future<void> exportData() async {
    if (hasData) {
      await ExcelService.exportSheet(_sheetData);
    }
  }

  /// Adds a new row based on dynamic headers and notifies.
  void addRow(Map<String, dynamic> row) {
    _sheetData.addRow(row);
    notifyListeners();
  }

  /// Removes a row based on index and notifies.
  void removeRow(int index) {
    _sheetData.removeRow(index);
    notifyListeners();
  }
}
