import 'package:flutter/material.dart';

import '../../app/app_widgets.dart';
import 'measurement_history_view_model.dart';
import 'measurement_record.dart';

class MeasurementHistoryView extends StatelessWidget {
  const MeasurementHistoryView({
    super.key,
    required this.viewModel,
  });

  final MeasurementHistoryViewModel viewModel;

  Future<void> _saveAll(BuildContext context) async {
    try {
      final path = await viewModel.saveAllMeasurements();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('All measurements saved to $path')),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save measurements: $error')),
      );
    }
  }

  Future<void> _saveOne(
    BuildContext context,
    MeasurementRecord record,
  ) async {
    try {
      final path = await viewModel.saveMeasurement(record);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Measurement saved to $path')),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save measurement: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: viewModel,
    builder: (context, _) => AppPage(
      title: 'Completed measurements',
      subtitle: 'Review completed runs and save one measurement or the full history.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5F1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.save_outlined, color: brandTeal),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Auto-save completed measurements',
                            style: TextStyle(color: brandInk, fontWeight: FontWeight.w700),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Save each completed run automatically on this computer.',
                            style: TextStyle(color: Color(0xFF607579), height: 1.35),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Switch.adaptive(
                      value: viewModel.autoSaveEnabled,
                      onChanged: viewModel.isLoading
                          ? null
                          : viewModel.setAutoSaveEnabled,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(height: 1, color: Color(0xFFE8EEEC)),
                const SizedBox(height: 14),
                const Text(
                  'Auto-save file',
                  style: TextStyle(color: brandInk, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  viewModel.historyFilePath,
                  style: const TextStyle(color: Color(0xFF607579), fontSize: 12),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Export folder',
                  style: TextStyle(color: brandInk, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  viewModel.exportDirectoryPath,
                  style: const TextStyle(color: Color(0xFF607579), fontSize: 12),
                ),
              ],
            ),
          ),
          if (viewModel.errorMessage case final error?) ...[
            const SizedBox(height: 14),
            NoticePanel(
              icon: Icons.warning_amber_rounded,
              title: 'History storage issue',
              message: error,
            ),
          ],
          const SizedBox(height: 24),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 10,
            spacing: 12,
            children: [
              Text(
                'Completed measurements (${viewModel.records.length})',
                style: const TextStyle(color: brandInk, fontSize: 18, fontWeight: FontWeight.w700),
              ),
              OutlinedButton.icon(
                onPressed: viewModel.records.isEmpty || viewModel.isLoading
                    ? null
                    : () => _saveAll(context),
                icon: const Icon(Icons.download_outlined),
                label: const Text('Save all'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (viewModel.isLoading)
            const AppCard(
              child: SizedBox(
                height: 160,
                child: Center(child: CircularProgressIndicator()),
              ),
            )
          else if (viewModel.records.isEmpty)
            const AppCard(
              child: SizedBox(
                width: double.infinity,
                height: 176,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.history, size: 38, color: Color(0xFF9DB6B1)),
                    SizedBox(height: 10),
                    Text(
                      'No completed measurements yet',
                      style: TextStyle(color: brandInk, fontWeight: FontWeight.w600),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Finished 4PP and van der Pauw runs will appear here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF607579)),
                    ),
                  ],
                ),
              ),
            )
          else
            ...viewModel.records.map(
              (record) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _MeasurementRecordTile(
                  record: record,
                  onSave: () => _saveOne(context, record),
                ),
              ),
            ),
          if (!viewModel.isLoading) ...[
            const SizedBox(height: 14),
            const NoticePanel(
              icon: Icons.info_outline,
              title: 'Measurement runner not connected yet',
              message:
                  'The history and local save options are ready. Completed measurements will be added when the 4PP or van der Pauw workflow reports its results.',
            ),
          ],
        ],
      ),
    ),
  );
}

class _MeasurementRecordTile extends StatelessWidget {
  const _MeasurementRecordTile({
    required this.record,
    required this.onSave,
  });

  final MeasurementRecord record;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final details = Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5F1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.science_outlined, color: brandTeal),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.method,
                  style: const TextStyle(color: brandInk, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_formatDate(record.completedAt)} · ${record.data.length} saved fields',
                  style: const TextStyle(color: Color(0xFF607579), fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      );
      final saveButton = TextButton.icon(
        onPressed: onSave,
        icon: const Icon(Icons.save_alt, size: 18),
        label: const Text('Save'),
      );

      return AppCard(
        padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
        child: constraints.maxWidth < 480
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  details,
                  Align(alignment: Alignment.centerRight, child: saveButton),
                ],
              )
            : Row(
                children: [
                  Expanded(child: details),
                  const SizedBox(width: 8),
                  saveButton,
                ],
              ),
      );
    },
  );

  String _formatDate(DateTime value) {
    final local = value.toLocal();
    String twoDigits(int number) => number.toString().padLeft(2, '0');
    return '${local.year}-${twoDigits(local.month)}-${twoDigits(local.day)} '
        '${twoDigits(local.hour)}:${twoDigits(local.minute)}';
  }
}
