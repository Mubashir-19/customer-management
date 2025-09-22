import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(''),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        toolbarHeight: 8,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSection(context, 'Data Management', [
            _buildListTile(
              context,
              'Backup Data',
              'Export your data to a backup file',
              Icons.backup,
              () {
                // Navigate to backup screen
              },
            ),
            _buildListTile(
              context,
              'Restore Data',
              'Import data from a backup file',
              Icons.restore,
              () {
                // Navigate to restore screen
              },
            ),
            _buildListTile(
              context,
              'Export Reports',
              'Generate and export reports',
              Icons.assessment,
              () {
                // Navigate to reports screen
              },
            ),
          ]),
          const SizedBox(height: 24),
          _buildSection(context, 'App Information', [
            _buildListTile(
              context,
              'About',
              'App version and information',
              Icons.info,
              () {
                _showAboutDialog(context);
              },
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    List<Widget> children,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Card(child: Column(children: children)),
      ],
    );
  }

  Widget _buildListTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Customer Management System',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(Icons.store, size: 48),
      children: [
        const Text(
          'A lightweight Flutter mobile app for milk suppliers to manage customer records, daily quantities & extras, generate reports, and keep manual backups.',
        ),
      ],
    );
  }
}
