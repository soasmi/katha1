import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/sheet_provider.dart';

class UpdateScreen extends StatelessWidget {
  const UpdateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SheetProvider>();
    final sheetData = provider.sheetData;

    if (sheetData.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Update List')),
        body: Center(
          child: Text(
            'No data loaded.\nPlease load an Excel file first.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Update List'),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download),
            tooltip: 'Save updated list',
            onPressed: () async {
              await provider.exportData();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Add or Remove Entries',
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Remember to save after making changes.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () {
                  _showAddEntryDialog(context, provider);
                },
                icon: const Icon(Icons.add_circle_outline, size: 28),
                label: const Text('Add New Entry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Existing Entries (Tap to delete):',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  itemCount: sheetData.rows.length,
                  itemBuilder: (context, index) {
                    final row = sheetData.rows[index];
                    // Find a sensible title from the row (e.g. first non-empty value)
                    String preview = '';
                    for (var header in sheetData.headers) {
                      final val = row[header]?.toString() ?? '';
                      if (val.isNotEmpty) {
                        preview = val;
                        break;
                      }
                    }

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      color: Theme.of(context).cardTheme.color,
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        title: Text(
                          preview.isNotEmpty ? preview : '(Empty Row)',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          'Entry #${index + 1}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 32),
                          onPressed: () {
                            _confirmDelete(context, provider, index);
                          },
                        ),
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

  void _showAddEntryDialog(BuildContext context, SheetProvider provider) {
    showDialog(
      context: context,
      builder: (context) {
        return AddEntryDialog(provider: provider);
      },
    );
  }

  void _confirmDelete(BuildContext context, SheetProvider provider, int index) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Delete Entry?', style: Theme.of(context).textTheme.titleLarge),
          content: Text(
            'Are you sure you want to permanently delete this entry from the list?',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
              ),
              onPressed: () {
                provider.removeRow(index);
                Navigator.pop(context);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}

class AddEntryDialog extends StatefulWidget {
  final SheetProvider provider;

  const AddEntryDialog({super.key, required this.provider});

  @override
  State<AddEntryDialog> createState() => _AddEntryDialogState();
}

class _AddEntryDialogState extends State<AddEntryDialog> {
  final Map<String, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    for (var header in widget.provider.sheetData.headers) {
      _controllers[header] = TextEditingController();
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(maxWidth: 500),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'New Entry',
              style: Theme.of(context).textTheme.displayMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: widget.provider.sheetData.headers.map((header) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: TextField(
                        controller: _controllers[header],
                        style: Theme.of(context).textTheme.titleLarge,
                        decoration: InputDecoration(
                          labelText: header,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      side: BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
                    ),
                    child: Text(
                      'Cancel',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      final newRow = <String, dynamic>{};
                      for (var entry in _controllers.entries) {
                        newRow[entry.key] = entry.value.text;
                      }
                      widget.provider.addRow(newRow);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Add Entry'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
