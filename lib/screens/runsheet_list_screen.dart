import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/runsheet_provider.dart';
import 'runsheet_detail_screen.dart';

class RunsheetListScreen extends StatelessWidget {
  const RunsheetListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Runsheets'),
        elevation: 0,
        centerTitle: true,
      ),
      body: Consumer<RunsheetProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (provider.runsheets.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inbox_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No runsheets available',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pull down to refresh',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.fetchRunsheets(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.runsheets.length,
              itemBuilder: (context, index) {
                final runsheet = provider.runsheets[index];
                final dateFormat = DateFormat('MMM dd, yyyy');

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    onTap: () {
                      provider.selectRunsheet(runsheet.id);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const RunsheetDetailScreen(),
                        ),
                      );
                    },
                    title: Text(
                      'Runsheet ${runsheet.id}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        Text(
                          'Date: ${dateFormat.format(runsheet.date)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Items: ${runsheet.totalItems}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: runsheet.completionPercentage / 100,
                            minHeight: 6,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              runsheet.completionPercentage == 100
                                  ? Colors.green
                                  : Colors.blue,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${runsheet.validatedItems}/${runsheet.totalItems} validated',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Colors.grey[400],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
