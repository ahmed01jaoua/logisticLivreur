import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/runsheet.dart';
import '../providers/runsheet_provider.dart';
import 'qr_scanner_screen.dart';

class RunsheetDetailScreen extends StatefulWidget {
  const RunsheetDetailScreen({Key? key}) : super(key: key);

  @override
  State<RunsheetDetailScreen> createState() => _RunsheetDetailScreenState();
}

class _RunsheetDetailScreenState extends State<RunsheetDetailScreen> {
  String _filterStatus = 'all';

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        context.read<RunsheetProvider>().resetSelection();
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Runsheet Details'),
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              context.read<RunsheetProvider>().resetSelection();
              Navigator.pop(context);
            },
          ),
        ),
        body: Consumer<RunsheetProvider>(
          builder: (context, provider, child) {
            if (provider.selectedRunsheet == null) {
              return const Center(child: Text('No runsheet selected'));
            }

            final runsheet = provider.selectedRunsheet!;
            final dateFormat = DateFormat('MMMM dd, yyyy');

            List<Coli> filteredItems = runsheet.items;
            if (_filterStatus != 'all') {
              filteredItems = runsheet.items
                  .where((item) => item.status.toString() == 'ValidationStatus.$_filterStatus')
                  .toList();
            }

            return Column(
              children: [
                _buildHeader(context, runsheet, dateFormat),
                _buildFilterChips(),
                Expanded(
                  child: _buildItemsList(context, provider, filteredItems),
                ),
              ],
            );
          },
        ),
        floatingActionButton: Consumer<RunsheetProvider>(
          builder: (context, provider, child) {
            if (provider.selectedRunsheet == null) {
              return const SizedBox.shrink();
            }

            return FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const QRScannerScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Scan QR'),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Runsheet runsheet, DateFormat dateFormat) {
    return Container(
      color: Colors.blue.shade50,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Runsheet ${runsheet.id}',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Date: ${dateFormat.format(runsheet.date)}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Total Items: ${runsheet.totalItems}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${runsheet.completionPercentage.toStringAsFixed(1)}%',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Complete',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: runsheet.completionPercentage / 100,
              minHeight: 8,
              valueColor: AlwaysStoppedAnimation<Color>(
                runsheet.completionPercentage == 100 ? Colors.green : Colors.blue,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatChip('Pending', runsheet.pendingItems, Colors.orange),
              _buildStatChip('Validated', runsheet.validatedItems, Colors.green),
              _buildStatChip('Failed', runsheet.failedItems, Colors.red),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(String label, int count, Color color) {
    return Chip(
      label: Text('$label: $count'),
      backgroundColor: color.withOpacity(0.2),
      labelStyle: TextStyle(
        color: color,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildFilterChips() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildFilterChip('All', 'all'),
            const SizedBox(width: 8),
            _buildFilterChip('Pending', 'pending'),
            const SizedBox(width: 8),
            _buildFilterChip('Validated', 'validated'),
            const SizedBox(width: 8),
            _buildFilterChip('Failed', 'failed'),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _filterStatus == value;

    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _filterStatus = value;
        });
      },
      selectedColor: Colors.blue,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black,
      ),
    );
  }

  Widget _buildItemsList(BuildContext context, RunsheetProvider provider, List<Coli> items) {
    if (items.isEmpty) {
      return Center(
        child: Text(
          'No items found',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final statusColor = _getStatusColor(item.status);
        final statusLabel = _getStatusLabel(item.status);

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ID: ${item.id}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.description,
                            style: Theme.of(context).textTheme.bodySmall,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'QR: ${item.qrCode}',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Chip(
                      label: Text(statusLabel),
                      backgroundColor: statusColor.withOpacity(0.2),
                      labelStyle: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                if (item.status == ValidationStatus.pending) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            try {
                              await provider.validateColi(item.id, true);
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Item validated'),
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              }
                            } catch (e) {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Error: $e'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          },
                          icon: const Icon(Icons.check),
                          label: const Text('Validate'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            try {
                              await provider.validateColi(item.id, false);
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Item marked as failed'),
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              }
                            } catch (e) {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Error: $e'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          },
                          icon: const Icon(Icons.close),
                          label: const Text('Failed'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Color _getStatusColor(ValidationStatus status) {
    switch (status) {
      case ValidationStatus.validated:
        return Colors.green;
      case ValidationStatus.failed:
        return Colors.red;
      case ValidationStatus.pending:
        return Colors.orange;
    }
  }

  String _getStatusLabel(ValidationStatus status) {
    switch (status) {
      case ValidationStatus.validated:
        return 'Validated';
      case ValidationStatus.failed:
        return 'Failed';
      case ValidationStatus.pending:
        return 'Pending';
    }
  }
}
