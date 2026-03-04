class SheetData {
  List<String> headers;
  List<Map<String, dynamic>> rows;

  SheetData({
    required this.headers,
    required this.rows,
  });

  bool get isEmpty => headers.isEmpty && rows.isEmpty;

  factory SheetData.empty() {
    return SheetData(headers: [], rows: []);
  }

  void addRow(Map<String, dynamic> row) {
    rows.add(row);
  }

  void removeRow(int index) {
    if (index >= 0 && index < rows.length) {
      rows.removeAt(index);
    }
  }

  // Helper method to determine if a header looks like a phone column
  static bool isPhoneColumn(String header) {
    final lower = header.toLowerCase();
    return lower.contains('phone') ||
           lower.contains('mobile') ||
           lower.contains('contact') ||
           lower.contains('tel');
  }
}
