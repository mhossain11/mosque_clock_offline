import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../core/format.dart';
import '../domain/settings.dart';
import 'clock_controller.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  static const _system = MethodChannel('mosque_clock/system');
  final _controller = Get.find<ClockController>();

  /// Edited copy; nothing changes on the board until Save.
  late final Settings s = Settings.fromJson({
    ..._controller.settings.toJson(),
    'jamaat': [..._controller.settings.jamaat],
  });

  Widget _stepper(String label, String value, VoidCallback minus, VoidCallback plus) => ListTile(
        title: Text(label),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton.filledTonal(onPressed: () => setState(minus), icon: const Icon(Icons.remove)),
          SizedBox(width: 80, child: Text(value, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22))),
          IconButton.filledTonal(onPressed: () => setState(plus), icon: const Icon(Icons.add)),
        ]),
      );

  Widget _number(String key, int value, ValueChanged<int> set, int min, int max) => _stepper(
        key.tr,
        '$value',
        () => set((value - 1).clamp(min, max)),
        () => set((value + 1).clamp(min, max)),
      );

  Widget _field(String key, String value, ValueChanged<String> set, {bool numeric = false}) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: TextFormField(
          initialValue: value,
          onChanged: set,
          keyboardType: numeric ? TextInputType.number : TextInputType.text,
          decoration: InputDecoration(labelText: key.tr, border: const OutlineInputBorder()),
        ),
      );

  Future<void> _save() async {
    if (s.pin.trim().isEmpty) s.pin = _controller.settings.pin;
    await _controller.save(s);
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('settings'.tr),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(onPressed: _save, child: Text('save'.tr)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'bn', label: Text('বাংলা')),
              ButtonSegment(value: 'en', label: Text('English')),
            ],
            selected: {s.lang},
            onSelectionChanged: (v) => setState(() => s.lang = v.first),
          ),
          for (var i = 0; i < prayerKeys.length; i++)
            if (!(i == 3 && s.maghribAuto))
              _stepper(
                prayerKeys[i].tr,
                clock12(s.jamaat[i]),
                () => s.jamaat[i] = (s.jamaat[i] - 5) % 1440,
                () => s.jamaat[i] = (s.jamaat[i] + 5) % 1440,
              ),
          SwitchListTile(
            title: Text('maghribAuto'.tr),
            value: s.maghribAuto,
            onChanged: (v) => setState(() => s.maghribAuto = v),
          ),
          if (s.maghribAuto) _number('maghribOffset', s.maghribOffset, (v) => s.maghribOffset = v, 0, 30),
          _field('name', s.name, (v) => s.name = v),
          _field('nameEn', s.nameEn, (v) => s.nameEn = v),
          _field('notice', s.notice, (v) => s.notice = v),
          _field('noticeEn', s.noticeEn, (v) => s.noticeEn = v),
          _number('hijri', s.hijriOffset, (v) => s.hijriOffset = v, -2, 2),
          _number('countdown', s.countdownMinutes, (v) => s.countdownMinutes = v, 1, 10),
          _number('afterSunrise', s.afterSunrise, (v) => s.afterSunrise = v, 10, 30),
          _number('beforeNoon', s.beforeNoon, (v) => s.beforeNoon = v, 3, 15),
          _number('beforeSunset', s.beforeSunset, (v) => s.beforeSunset = v, 10, 30),
          _number('clockOffset', s.clockOffset, (v) => s.clockOffset = v, -720, 720),
          _field('lat', '${s.latitude}', (v) => s.latitude = double.tryParse(v) ?? s.latitude, numeric: true),
          _field('lon', '${s.longitude}', (v) => s.longitude = double.tryParse(v) ?? s.longitude, numeric: true),
          _field('pin', s.pin, (v) => s.pin = v, numeric: true),
          _stepper('rotate'.tr, '${s.quarterTurns * 90}°', () => s.quarterTurns = (s.quarterTurns + 3) % 4,
              () => s.quarterTurns = (s.quarterTurns + 1) % 4),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => _system.invokeMethod('requestOverlay'),
            child: Text('overlay'.tr),
          ),
        ]),
      ),
    );
  }
}
