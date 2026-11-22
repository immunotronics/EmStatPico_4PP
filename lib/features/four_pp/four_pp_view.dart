import 'package:flutter/material.dart';

import '../../app/app_widgets.dart';
import 'four_pp_view_model.dart';

class FourPpView extends StatelessWidget {
  const FourPpView({
    super.key,
    required this.viewModel,
    required this.connected,
  });

  final FourPpViewModel viewModel;
  final bool connected;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: viewModel,
    builder: (context, _) => AppPage(
      title: '4PP measurement',
      subtitle: 'Four-point probe method for measuring a sample’s electrical properties.',
      child: MeasurementWorkspace(
        modeName: 'Four-point probe · 4PP',
        description: 'Prepare a measurement using the four-point probe method.',
        connected: connected,
      ),
    ),
  );
}
