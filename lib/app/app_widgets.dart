import 'package:flutter/material.dart';

const brandInk = Color(0xFF004651);
const brandTeal = Color(0xFF00A181);
const pageBackground = Color(0xFFF3F7F6);

class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(32, 28, 32, 36),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1240),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: brandInk,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: const Color(0xFF607579),
              ),
            ),
            const SizedBox(height: 26),
            child,
          ],
        ),
      ),
    ),
  );
}

class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.all(22)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFE3EBE9)),
    ),
    child: child,
  );
}

class ConnectionBadge extends StatelessWidget {
  const ConnectionBadge({super.key, required this.connected});

  final bool connected;

  @override
  Widget build(BuildContext context) {
    final color = connected ? brandTeal : const Color(0xFFB45E4C);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
      decoration: BoxDecoration(
        color: connected ? const Color(0xFFE7F5EF) : const Color(0xFFFFF0EC),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            connected ? 'Connected' : 'Not connected',
            style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class NoticePanel extends StatelessWidget {
  const NoticePanel({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: const Color(0xFFF2F7F6),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFE1EBE8)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: brandTeal, size: 21),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: brandInk, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(message, style: const TextStyle(color: Color(0xFF607579), height: 1.45)),
            ],
          ),
        ),
      ],
    ),
  );
}

class FeatureActionCard extends StatelessWidget {
  const FeatureActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(18),
    child: AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5F1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: brandTeal, size: 21),
          ),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(color: brandInk, fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 6),
          Text(description, style: const TextStyle(color: Color(0xFF607579), height: 1.4)),
          const SizedBox(height: 14),
          const Row(
            children: [
              Text('Open', style: TextStyle(color: brandTeal, fontWeight: FontWeight.w600)),
              SizedBox(width: 6),
              Icon(Icons.arrow_forward, size: 16, color: brandTeal),
            ],
          ),
        ],
      ),
    ),
  );
}

class MeasurementWorkspace extends StatelessWidget {
  const MeasurementWorkspace({
    super.key,
    required this.modeName,
    required this.description,
    required this.connected,
  });

  final String modeName;
  final String description;
  final bool connected;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      LayoutBuilder(
        builder: (context, constraints) {
          final setup = AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('METHOD', style: TextStyle(color: Color(0xFF819290), fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1)),
                const SizedBox(height: 9),
                Text(modeName, style: const TextStyle(color: brandInk, fontSize: 19, fontWeight: FontWeight.w700)),
                const SizedBox(height: 7),
                Text(description, style: const TextStyle(color: Color(0xFF607579), height: 1.45)),
                const SizedBox(height: 24),
                const Divider(height: 1, color: Color(0xFFE8EEEC)),
                const SizedBox(height: 18),
                const Text('Configuration', style: TextStyle(color: brandInk, fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(
                      connected ? Icons.check_circle_outline : Icons.hourglass_empty,
                      size: 18,
                      color: connected ? brandTeal : const Color(0xFF9A7B3F),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        connected ? 'Ready to configure' : 'Waiting for device',
                        style: const TextStyle(color: Color(0xFF607579), fontSize: 13),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                const Text(
                  'Settings and controls will be available after device communication is implemented.',
                  style: TextStyle(color: Color(0xFF819290), height: 1.45, fontSize: 12),
                ),
              ],
            ),
          );
          final plot = AppCard(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              height: 278,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Measurement results', style: TextStyle(color: brandInk, fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  const Text('The chart and summary will appear after a measurement.', style: TextStyle(color: Color(0xFF819290), fontSize: 13)),
                  const Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.multiline_chart, size: 42, color: Color(0xFFB4C7C3)),
                          SizedBox(height: 10),
                          Text('No data yet', style: TextStyle(color: Color(0xFF819290))),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
          if (constraints.maxWidth < 860) {
            return Column(children: [setup, const SizedBox(height: 16), plot]);
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 330, child: setup),
              const SizedBox(width: 16),
              Expanded(child: plot),
            ],
          );
        },
      ),
      const SizedBox(height: 16),
      const NoticePanel(
        icon: Icons.info_outline,
        title: 'Measurements are not available yet',
        message: 'This screen defines the workspace layout. Instrument control, measurement settings, and result storage require a separate device communication implementation.',
      ),
    ],
  );
}
