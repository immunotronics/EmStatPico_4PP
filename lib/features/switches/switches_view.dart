import 'package:flutter/material.dart';

import '../../app/app_widgets.dart';
import 'switches_view_model.dart';

class SwitchesView extends StatelessWidget {
  const SwitchesView({
    super.key,
    required this.viewModel,
    required this.connected,
  });

  final SwitchesViewModel viewModel;
  final bool connected;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: viewModel,
    builder: (context, _) {
      final statusMessage = viewModel.status.toLowerCase().contains('not connected')
          ? 'Switch control is not connected to the instrument.'
          : viewModel.status;
      return AppPage(
        title: 'Switches',
        subtitle: 'Control the instrument switches and signal paths.',
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCard(
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5F1),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(Icons.tune, color: brandTeal, size: 25),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Switch module', style: TextStyle(color: brandInk, fontSize: 17, fontWeight: FontWeight.w700)),
                      SizedBox(height: 5),
                      Text('Control panel for the instrument.', style: TextStyle(color: Color(0xFF607579))),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                ConnectionBadge(connected: connected),
              ],
            ),
          ),
          const SizedBox(height: 16),
          NoticePanel(
            icon: Icons.info_outline,
            title: 'Controls are unavailable',
            message: '$statusMessage Communication with the switch module is not configured yet. The instrument controls will appear here once it is implemented.',
          ),
          const SizedBox(height: 16),
          const AppCard(
            child: SizedBox(
              width: double.infinity,
              height: 150,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.toggle_off_outlined, color: Color(0xFFB4C7C3), size: 39),
                  SizedBox(height: 8),
                  Text('No controls available yet', style: TextStyle(color: Color(0xFF819290))),
                ],
              ),
            ),
          ),
        ],
        ),
      );
    },
  );
}
