import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import 'package:asyndence/core/theme/app_colors.dart';
import 'package:asyndence/core/theme/app_typography.dart';
import 'package:asyndence/features/timer/application/timer_session_providers.dart';
import 'package:asyndence/features/timer/domain/services/session_export_service.dart';

/// Export button for the session history page.
///
/// Opens a dialog to choose format (CSV/JSON), then writes the file to the
/// user's documents directory and shows a confirmation snackbar.
class ExportButton extends ConsumerWidget {
  const ExportButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => IconButton(
        icon: const Icon(Icons.file_download_outlined),
        tooltip: 'Export sessions',
        onPressed: () => _showExportDialog(context, ref),
      );

  Future<void> _showExportDialog(BuildContext context, WidgetRef ref) async {
    final format = await showDialog<_ExportFormat>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Export Sessions'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, _ExportFormat.csv),
            child: const Text('CSV'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, _ExportFormat.json),
            child: const Text('JSON'),
          ),
        ],
      ),
    );

    if (format == null || !context.mounted) return;

    try {
      final sessions = ref.read(allTimerSessionsProvider).valueOrNull ?? [];
      if (sessions.isEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No sessions to export.')),
          );
        }
        return;
      }

      final content = switch (format) {
        _ExportFormat.csv => exportToCsv(sessions),
        _ExportFormat.json => exportToJson(sessions),
      };

      final ext = switch (format) {
        _ExportFormat.csv => 'csv',
        _ExportFormat.json => 'json',
      };

      final docsDir = await getApplicationDocumentsDirectory();
      final now = DateTime.now();
      final timestamp =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final fileName = 'asyndence_sessions_$timestamp.$ext';
      final file = File('${docsDir.path}/$fileName');
      await file.writeAsString(content);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Exported to ${file.path}',
              style: AppTypography.caption.copyWith(
                color: AppColors.onBackground,
              ),
            ),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    }
  }
}

enum _ExportFormat { csv, json }
