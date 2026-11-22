import 'package:flutter/material.dart';

import '../../app/app_widgets.dart';
import 'readme_view_model.dart';

class ReadmeView extends StatelessWidget {
  const ReadmeView({
    super.key,
    required this.viewModel,
    required this.connected,
    required this.onOpenMeasurement,
    required this.onOpenSwitches,
    required this.onOpenTerminal,
  });

  final ReadmeViewModel viewModel;
  final bool connected;
  final VoidCallback onOpenMeasurement;
  final VoidCallback onOpenSwitches;
  final VoidCallback onOpenTerminal;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: viewModel,
    builder: (context, _) => AppPage(
      title: 'Welcome to EmStat Pico 4PP',
      subtitle: 'Set up your workspace and open the area you need.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: brandInk,
              borderRadius: BorderRadius.circular(20),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 600;
                final intro = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your measurement workspace',
                      style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      connected
                          ? 'Your device is connected. You can continue to measurement setup.'
                          : 'Connect your device to prepare and start a measurement.',
                      style: const TextStyle(color: Color(0xFFD1E5E1), height: 1.45),
                    ),
                  ],
                );
                final statusIcon = Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: const Color(0xFF155D62),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Icon(
                    connected ? Icons.sensors : Icons.usb_rounded,
                    color: const Color(0xFFA4E473),
                    size: 36,
                  ),
                );
                if (compact) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [intro, const SizedBox(height: 20), statusIcon],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: intro),
                    const SizedBox(width: 24),
                    statusIcon,
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Quick access',
            style: TextStyle(color: brandInk, fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = constraints.maxWidth < 720
                  ? constraints.maxWidth
                  : (constraints.maxWidth - 28) / 3;
              return Wrap(
                spacing: 14,
                runSpacing: 14,
                children: [
                  SizedBox(
                    width: cardWidth,
                    child: FeatureActionCard(
                      icon: Icons.show_chart,
                      title: 'New measurement',
                      description: 'Choose 4PP or van der Pauw mode.',
                      onTap: onOpenMeasurement,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: FeatureActionCard(
                      icon: Icons.tune,
                      title: 'Switches',
                      description: 'Instrument switch and input controls.',
                      onTap: onOpenSwitches,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: FeatureActionCard(
                      icon: Icons.terminal,
                      title: 'Terminal',
                      description: 'View text communication with the instrument.',
                      onTap: onOpenTerminal,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          const NoticePanel(
            icon: Icons.info_outline,
            title: 'Connection and measurements',
            message:
                'The interface is ready for further development. USB communication and measurement operations are not configured yet.',
          ),
          const SizedBox(height: 14),
          const AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Authors', style: TextStyle(color: brandInk, fontSize: 15, fontWeight: FontWeight.w700)),
                SizedBox(height: 12),
                _AuthorCredit(name: 'Jarosław Judek', email: 'jjudek@immunotronics.net'),
                SizedBox(height: 9),
                _AuthorCredit(name: 'Marcin Szymon Filipiak', email: 'msfilipiak@immunotronics.net'),
                SizedBox(height: 12),
                Text(
                  'Open source software · BSD 3-Clause License',
                  style: TextStyle(color: Color(0xFF607579), fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _AuthorCredit extends StatelessWidget {
  const _AuthorCredit({required this.name, required this.email});

  final String name;
  final String email;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 2,
    children: [
      Text(name, style: const TextStyle(color: brandInk, fontWeight: FontWeight.w600)),
      Text(email, style: const TextStyle(color: Color(0xFF607579))),
    ],
  );
}
