import 'dart:io';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/sheet_data.dart';

class ExcelService {
  /// Picks an Excel file and parses its contents.
  static Future<SheetData?> importFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx', 'xls'],
    );

    if (result != null && result.files.single.path != null) {
      String filePath = result.files.single.path!;
      return await _parseExcel(filePath);
    }
    return null;
  }

  /// Parses the Excel file and extracts headers and rows.
  static Future<SheetData> _parseExcel(String filePath) async {
    var bytes = File(filePath).readAsBytesSync();
    var excel = Excel.decodeBytes(bytes);

    // Using the first table/sheet
    var sheetName = excel.tables.keys.first;
    var table = excel.tables[sheetName];

    if (table == null || table.rows.isEmpty) {
      return SheetData.empty();
    }

    // Attempt to extract headers from the first row
    List<String> headers = [];
    var firstRow = table.rows.first;
    for (var cell in firstRow) {
      if (cell != null && cell.value != null) {
        headers.add(cell.value.toString().trim());
      } else {
        headers.add('Column ${headers.length + 1}'); // Fallback header
      }
    }

    // Extract dynamic data from subsequent rows
    List<Map<String, dynamic>> dataRows = [];
    for (int r = 1; r < table.maxRows; r++) {
      var row = table.rows[r];
      bool isEmptyRow = true;
      Map<String, dynamic> rowData = {};

      for (int c = 0; c < headers.length; c++) {
        var cell = (c < row.length) ? row[c] : null;
        var value = cell?.value;
        if (value != null && value.toString().trim().isNotEmpty) {
          isEmptyRow = false;
        }
        rowData[headers[c]] = value?.toString() ?? '';
      }

      if (!isEmptyRow) {
        dataRows.add(rowData);
      }
    }

    return SheetData(headers: headers, rows: dataRows);
  }

  /// Generates an Excel file from SheetData and shares it / allows user to save it.
  static Future<void> exportSheet(SheetData sheetData, {String fileName = 'Updated_PPS_List.xlsx'}) async {
    var excel = Excel.createExcel();
    var sheetName = excel.getDefaultSheet() ?? 'Sheet1';
    var sheet = excel[sheetName];

    // Write Headers
    for (int c = 0; c < sheetData.headers.length; c++) {
      var cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: 0));
      cell.value = TextCellValue(sheetData.headers[c]);
    }

    // Write Rows
    for (int r = 0; r < sheetData.rows.length; r++) {
      var rowMap = sheetData.rows[r];
      for (int c = 0; c < sheetData.headers.length; c++) {
        String columnHeader = sheetData.headers[c];
        var cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r + 1));
        cell.value = TextCellValue(rowMap[columnHeader]?.toString() ?? '');
      }
    }

    // Save locally to a temp directory and share
    var fileBytes = excel.save();
    if (fileBytes != null) {
      final directory = await getApplicationDocumentsDirectory();
      final File file = File('${directory.path}/$fileName');
      await file.writeAsBytes(fileBytes);

      // Share to let user save wherever they want
      await Share.shareXFiles([XFile(file.path)], text: 'Exported PPS List');
    }
  }
}
