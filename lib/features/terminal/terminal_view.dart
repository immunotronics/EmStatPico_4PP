import 'package:flutter/material.dart';

import '../../app/app_widgets.dart';
import 'terminal_view_model.dart';

class TerminalView extends StatelessWidget {
  const TerminalView({super.key, required this.viewModel});

  final TerminalViewModel viewModel;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: viewModel,
    builder: (context, _) {
      final connected = viewModel.status.toLowerCase() == 'connected';
      return AppPage(
        title: 'Terminal',
        subtitle: 'View text communication with the instrument.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppCard(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  const Icon(Icons.terminal, color: brandTeal, size: 22),
                  const SizedBox(width: 11),
                  const Expanded(
                    child: Text('Instrument console', style: TextStyle(color: brandInk, fontWeight: FontWeight.w700)),
                  ),
                  ConnectionBadge(connected: connected),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              height: 320,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF102C31),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Align(
                alignment: Alignment.topLeft,
                child: Text(
                  connected
                      ? 'No messages received.'
                      : 'Waiting for an instrument connection…',
                  style: TextStyle(color: Color(0xFFA6C4BD), fontFamily: 'Consolas', fontSize: 13),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Expanded(
                  child: TextField(
                    enabled: false,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      hintText: 'Commands will be available when communication is implemented',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(14)),
                        borderSide: BorderSide(color: Color(0xFFE3EBE9)),
                      ),
                      disabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(14)),
                        borderSide: BorderSide(color: Color(0xFFE3EBE9)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  height: 54,
                  child: FilledButton.icon(
                    onPressed: null,
                    icon: Icon(Icons.send_rounded),
                    label: Text('Send'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const NoticePanel(
              icon: Icons.info_outline,
              title: 'Terminal is in preview mode',
              message: 'Sending and receiving commands requires USB communication to be implemented.',
            ),
          ],
        ),
      );
    },
  );
}
