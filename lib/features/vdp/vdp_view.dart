import 'package:flutter/material.dart';

import '../../app/app_widgets.dart';
import 'vdp_view_model.dart';

class VdpView extends StatelessWidget {
  const VdpView({
    super.key,
    required this.viewModel,
    required this.connected,
  });

  final VdpViewModel viewModel;
  final bool connected;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: viewModel,
    builder: (context, _) => AppPage(
      title: 'van der Pauw measurement',
      subtitle: 'Measure a sample’s electrical properties using the van der Pauw method.',
      child: MeasurementWorkspace(
        modeName: 'van der Pauw · vdP',
        description: 'Prepare a measurement using the van der Pauw method.',
        connected: connected,
      ),
    ),
  );
}
