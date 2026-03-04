import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/sheet_provider.dart';
import '../models/sheet_data.dart';

class ViewScreen extends StatelessWidget {
  const ViewScreen({super.key});

  Future<void> _makePhoneCall(String phoneNumber) async {
    // Basic cleanup of phone number
    final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: cleanNumber,
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SheetProvider>();
    final sheetData = provider.sheetData;

    if (sheetData.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('View List')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.folder_open_rounded, size: 80, color: Theme.of(context).colorScheme.primary.withOpacity(0.5)),
              const SizedBox(height: 16),
              Text(
                'No data loaded.\nPlease load an Excel file first.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('View List'),
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: math.max(
            MediaQuery.of(context).size.width,
            sheetData.headers.length * 150.0 + 32.0,
          ),
          child: Column(
            children: [
              // Sticky Header
              Container(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: sheetData.headers.map((header) {
                    return Container(
                      width: 150, // Fixed width per column for alignment
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        header,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const Divider(height: 1, thickness: 2),
              // Data Rows
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 80, top: 8),
                  itemCount: sheetData.rows.length,
                  itemBuilder: (context, index) {
                    final row = sheetData.rows[index];
                    final isEven = index % 2 == 0;
                    
                    return Container(
                      color: isEven ? Colors.transparent : Theme.of(context).cardTheme.color?.withOpacity(0.5),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      child: Row(
                        children: sheetData.headers.map((header) {
                          final value = row[header]?.toString() ?? '';
                          final isPhone = SheetData.isPhoneColumn(header);
                          
                          return SizedBox(
                            width: 150,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      value,
                                      style: Theme.of(context).textTheme.bodyLarge,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (isPhone && value.isNotEmpty)
                                    IconButton(
                                      icon: const Icon(Icons.call, color: Colors.green),
                                      onPressed: () => _makePhoneCall(value),
                                      tooltip: 'Call $value',
                                    ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
