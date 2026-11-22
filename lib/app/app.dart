import 'dart:ui' show AppExitResponse;

import 'package:flutter/material.dart';

import '../core/em_stat_device.dart';
import '../core/usb_port.dart';
import '../features/four_pp/four_pp_view.dart';
import '../features/four_pp/four_pp_view_model.dart';
import '../features/measurement_history/measurement_history_view.dart';
import '../features/measurement_history/measurement_history_view_model.dart';
import '../features/readme/readme_view.dart';
import '../features/readme/readme_view_model.dart';
import '../features/switches/switches_view.dart';
import '../features/switches/switches_view_model.dart';
import '../features/terminal/terminal_view.dart';
import '../features/terminal/terminal_view_model.dart';
import '../features/vdp/vdp_view.dart';
import '../features/vdp/vdp_view_model.dart';
import 'app_widgets.dart';

class EmStatApp extends StatefulWidget {
  const EmStatApp({super.key});

  @override
  State<EmStatApp> createState() => _EmStatAppState();
}

class _EmStatAppState extends State<EmStatApp> {
  late final UsbPort _usbPort;
  late final EmStatDevice _emStatDevice;
  late final ReadmeViewModel _readme;
  late final TerminalViewModel _terminal;
  late final SwitchesViewModel _switches;
  late final FourPpViewModel _fourPp;
  late final VdpViewModel _vdp;
  late final MeasurementHistoryViewModel _measurementHistory;
  late final AppLifecycleListener _lifecycle;
  bool _resourcesDisposed = false;

  @override
  void initState() {
    super.initState();
    _usbPort = UsbPort();
    _emStatDevice = EmStatDevice(usbPort: _usbPort);
    _readme = ReadmeViewModel();
    _terminal = TerminalViewModel(usbPort: _usbPort);
    _switches = SwitchesViewModel(emStatDevice: _emStatDevice);
    _fourPp = FourPpViewModel(emStatDevice: _emStatDevice);
    _vdp = VdpViewModel(emStatDevice: _emStatDevice);
    _measurementHistory = MeasurementHistoryViewModel();
    _measurementHistory.load();
    _lifecycle = AppLifecycleListener(
      onExitRequested: () async {
        _disposeResources();
        return AppExitResponse.exit;
      },
    );
  }

  void _disposeResources() {
    if (_resourcesDisposed) return;
    _resourcesDisposed = true;
    _vdp.dispose();
    _fourPp.dispose();
    _switches.dispose();
    _measurementHistory.dispose();
    _terminal.dispose();
    _readme.dispose();
    _emStatDevice.dispose();
    _usbPort.dispose();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _disposeResources();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'EmStat Pico 4PP',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorSchemeSeed: brandTeal,
      scaffoldBackgroundColor: pageBackground,
      useMaterial3: true,
    ),
    home: EmStatHomePage(
      readme: _readme,
      terminal: _terminal,
      switches: _switches,
      fourPp: _fourPp,
      vdp: _vdp,
      measurementHistory: _measurementHistory,
    ),
  );
}

enum _Section { overview, measurement, history, switches, terminal }

enum _MeasurementMode { fourPoint, vanDerPauw }

class EmStatHomePage extends StatefulWidget {
  const EmStatHomePage({
    super.key,
    required this.readme,
    required this.terminal,
    required this.switches,
    required this.fourPp,
    required this.vdp,
    required this.measurementHistory,
  });

  final ReadmeViewModel readme;
  final TerminalViewModel terminal;
  final SwitchesViewModel switches;
  final FourPpViewModel fourPp;
  final VdpViewModel vdp;
  final MeasurementHistoryViewModel measurementHistory;

  @override
  State<EmStatHomePage> createState() => _EmStatHomePageState();
}

class _EmStatHomePageState extends State<EmStatHomePage> {
  _Section _section = _Section.overview;
  _MeasurementMode _measurementMode = _MeasurementMode.fourPoint;

  void _navigate(_Section section) => setState(() => _section = section);

  String get _sectionTitle => switch (_section) {
    _Section.overview => 'Overview',
    _Section.measurement => 'Measurement',
    _Section.history => 'Measurement history',
    _Section.switches => 'Switches',
    _Section.terminal => 'Terminal',
  };

  Widget _buildPage(bool connected) => switch (_section) {
    _Section.overview => ReadmeView(
      viewModel: widget.readme,
      connected: connected,
      onOpenMeasurement: () => _navigate(_Section.measurement),
      onOpenSwitches: () => _navigate(_Section.switches),
      onOpenTerminal: () => _navigate(_Section.terminal),
    ),
    _Section.measurement => _MeasurementPage(
      connected: connected,
      mode: _measurementMode,
      onModeChanged: (mode) => setState(() => _measurementMode = mode),
      fourPp: widget.fourPp,
      vdp: widget.vdp,
    ),
    _Section.history => MeasurementHistoryView(
      viewModel: widget.measurementHistory,
    ),
    _Section.switches => SwitchesView(
      viewModel: widget.switches,
      connected: connected,
    ),
    _Section.terminal => TerminalView(viewModel: widget.terminal),
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    body: LayoutBuilder(
      builder: (context, constraints) {
        final compactNavigation = constraints.maxWidth < 900;
        return Row(
          children: [
            _AppNavigation(
              section: _section,
              compact: compactNavigation,
              onSelected: _navigate,
            ),
            Expanded(
              child: Column(
                children: [
                  Container(
                    height: 76,
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(bottom: BorderSide(color: Color(0xFFE3EBE9))),
                    ),
                    child: Row(
                      children: [
                        Text(
                          _sectionTitle,
                          style: const TextStyle(
                            color: brandInk,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        ListenableBuilder(
                          listenable: widget.terminal,
                          builder: (context, _) => ConnectionBadge(
                            connected: widget.terminal.status.toLowerCase() == 'connected',
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListenableBuilder(
                      listenable: widget.terminal,
                      builder: (context, _) => _buildPage(
                        widget.terminal.status.toLowerCase() == 'connected',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _AppNavigation extends StatelessWidget {
  const _AppNavigation({
    required this.section,
    required this.compact,
    required this.onSelected,
  });

  final _Section section;
  final bool compact;
  final ValueChanged<_Section> onSelected;

  @override
  Widget build(BuildContext context) => Container(
    width: compact ? 78 : 238,
    padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 18, vertical: 20),
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(right: BorderSide(color: Color(0xFFE3EBE9))),
    ),
    child: Column(
      crossAxisAlignment: compact ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: compact ? 5 : 8),
          child: Row(
            mainAxisAlignment: compact ? MainAxisAlignment.center : MainAxisAlignment.start,
            children: [
              Image.asset(
                'assets/brand/ImmunoTronics_logo.png',
                width: compact ? 56 : 64,
                height: 54,
                fit: BoxFit.contain,
                semanticLabel: 'ImmunoTronics logo',
              ),
              if (!compact) ...[
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('EmStat Pico 4PP', style: TextStyle(color: brandInk, fontWeight: FontWeight.w700)),
                      SizedBox(height: 2),
                      Text('ImmunoTronics', style: TextStyle(color: Color(0xFF718487), fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 30),
        if (!compact)
          const Padding(
            padding: EdgeInsets.fromLTRB(10, 0, 0, 10),
            child: Text(
              'WORKSPACE',
              style: TextStyle(
                color: Color(0xFF91A09F),
                fontWeight: FontWeight.w700,
                fontSize: 10,
                letterSpacing: 1.1,
              ),
            ),
          ),
        _NavigationItem(
          compact: compact,
          icon: Icons.dashboard_outlined,
          label: 'Overview',
          selected: section == _Section.overview,
          onTap: () => onSelected(_Section.overview),
        ),
        _NavigationItem(
          compact: compact,
          icon: Icons.show_chart,
          label: 'Measurement',
          selected: section == _Section.measurement,
          onTap: () => onSelected(_Section.measurement),
        ),
        _NavigationItem(
          compact: compact,
          icon: Icons.history,
          label: 'History',
          selected: section == _Section.history,
          onTap: () => onSelected(_Section.history),
        ),
        _NavigationItem(
          compact: compact,
          icon: Icons.tune,
          label: 'Switches',
          selected: section == _Section.switches,
          onTap: () => onSelected(_Section.switches),
        ),
        _NavigationItem(
          compact: compact,
          icon: Icons.terminal,
          label: 'Terminal',
          selected: section == _Section.terminal,
          onTap: () => onSelected(_Section.terminal),
        ),
        const Spacer(),
        if (!compact)
          const Padding(
            padding: EdgeInsets.only(left: 10, bottom: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Version 0.1.0', style: TextStyle(color: Color(0xFF91A09F), fontSize: 11)),
                SizedBox(height: 4),
                Text('Open source · BSD-3-Clause', style: TextStyle(color: Color(0xFF91A09F), fontSize: 11)),
              ],
            ),
          ),
      ],
    ),
  );
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.compact,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final bool compact;
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? brandInk : const Color(0xFF607579);
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Tooltip(
        message: compact ? label : '',
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 46,
            padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 12),
            decoration: BoxDecoration(
              color: selected ? const Color(0xFFE8F5F1) : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: compact ? MainAxisAlignment.center : MainAxisAlignment.start,
              children: [
                Icon(icon, size: 20, color: foreground),
                if (!compact) ...[
                  const SizedBox(width: 12),
                  Text(label, style: TextStyle(color: foreground, fontWeight: selected ? FontWeight.w600 : FontWeight.w500)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MeasurementPage extends StatelessWidget {
  const _MeasurementPage({
    required this.connected,
    required this.mode,
    required this.onModeChanged,
    required this.fourPp,
    required this.vdp,
  });

  final bool connected;
  final _MeasurementMode mode;
  final ValueChanged<_MeasurementMode> onModeChanged;
  final FourPpViewModel fourPp;
  final VdpViewModel vdp;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(32, 20, 32, 0),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('4PP · four-point'),
                selected: mode == _MeasurementMode.fourPoint,
                onSelected: (_) => onModeChanged(_MeasurementMode.fourPoint),
              ),
              ChoiceChip(
                label: const Text('vdP · van der Pauw'),
                selected: mode == _MeasurementMode.vanDerPauw,
                onSelected: (_) => onModeChanged(_MeasurementMode.vanDerPauw),
              ),
            ],
          ),
        ),
      ),
      Expanded(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: mode == _MeasurementMode.fourPoint
              ? FourPpView(key: const ValueKey('four-point'), viewModel: fourPp, connected: connected)
              : VdpView(key: const ValueKey('van-der-pauw'), viewModel: vdp, connected: connected),
        ),
      ),
    ],
  );
}
