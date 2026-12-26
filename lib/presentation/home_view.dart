import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../core/format.dart';
import '../core/theme.dart';
import 'clock_controller.dart';
import 'seven_segment.dart';
import 'settings_view.dart';

/// Fixed 1080x1920 board scaled to fit any screen.
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  Future<void> _openSettings(ClockController c) async {
    final input = TextEditingController();
    final ok = await Get.dialog<bool>(AlertDialog(
      title: Text('pin'.tr),
      content: TextField(
        controller: input,
        autofocus: true,
        obscureText: true,
        keyboardType: TextInputType.number,
        onSubmitted: (v) => Get.back(result: v == c.settings.pin),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(result: input.text == c.settings.pin),
          child: const Text('OK'),
        ),
      ],
    ));
    if (ok == true) {
      await Get.to(() => const SettingsView());
    } else if (ok == false) {
      Get.snackbar('pin'.tr, 'wrongPin'.tr);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ClockController>(builder: (c) {
      final countdown = c.countdown;
      return Scaffold(
        // Long press on touch screens, OK or Menu key on a TV remote.
        body: Focus(
          autofocus: true,
          onKeyEvent: (_, e) {
            const keys = [
              LogicalKeyboardKey.select,
              LogicalKeyboardKey.enter,
              LogicalKeyboardKey.contextMenu,
            ];
            if (e is! KeyDownEvent || !keys.contains(e.logicalKey)) {
              return KeyEventResult.ignored;
            }
            _openSettings(c);
            return KeyEventResult.handled;
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onLongPress: () => _openSettings(c),
            child: RotatedBox(
              quarterTurns: c.settings.quarterTurns,
              child: Center(
                child: FittedBox(
                  child: Container(
                    width: 1080,
                    height: 1920,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      border: Border.all(color: AppColors.frame, width: 14),
                    ),
                    child: countdown == null ? _Board(c) : _Countdown(countdown),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}

/// One line that shrinks instead of overflowing.
class _Line extends StatelessWidget {
  const _Line(this.text, this.size, {this.color = AppColors.text});

  final String text;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(text,
            maxLines: 1,
            style: TextStyle(fontSize: size, height: 1.25, fontWeight: FontWeight.w700, color: color)),
      );
}

class _Board extends StatelessWidget {
  const _Board(this.c);

  final ClockController c;

  Widget _circle(String word) => Container(
        width: 100,
        height: 100,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.gold, width: 4),
        ),
        child: Text(word,
            textDirection: TextDirection.rtl,
            style: const TextStyle(fontFamily: 'Amiri', fontSize: 36, color: AppColors.gold)),
      );

  @override
  Widget build(BuildContext context) {
    final s = c.settings;
    final lang = s.lang;
    final sun = c.sun;
    final time = clock12(c.now.hour * 60 + c.now.minute);
    final seconds = c.now.second.toString().padLeft(2, '0');

    String range(int from, int to) =>
        localDigits('${clock12(from)} – ${clock12(to)}', lang);

    Widget forbidden(String key, int from, int to) => Expanded(
          child: Column(children: [
            _Line(key.tr, 32, color: AppColors.muted),
            _Line(range(from, to), 46),
          ]),
        );

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(children: [
          _circle('محمد'),
          const Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('لَا إِلٰهَ إِلَّا اللهُ مُحَمَّدٌ رَسُولُ اللهِ',
                  textDirection: TextDirection.rtl,
                  style: TextStyle(fontFamily: 'Amiri', fontSize: 50, color: AppColors.text)),
            ),
          ),
          _circle('الله'),
        ]),
        _Line(lang == 'bn' ? s.name : s.nameEn, 80, color: AppColors.gold),
        Container(
          height: 310,
          width: double.infinity,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: AppColors.panel, borderRadius: BorderRadius.circular(20)),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              SevenSegment(time, height: 260, color: AppColors.text),
              const SizedBox(width: 24),
              SevenSegment(seconds, height: 120, color: AppColors.text),
            ]),
          ),
        ),
        _Line(dateLine(c.now, s.hijriOffset, lang), 36, color: AppColors.muted),
        _Line('timetable'.tr, 76, color: AppColors.gold),
        Column(children: [
          for (var i = 0; i < prayerKeys.length; i++)
            Container(
              height: 126,
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.divider, width: 2)),
              ),
              child: Row(children: [
                SizedBox(
                  width: 390,
                  child: Align(alignment: Alignment.centerLeft, child: _Line(prayerKeys[i].tr, 82)),
                ),
                const Icon(Icons.double_arrow_rounded, size: 100, color: AppColors.gold),
                const Spacer(),
                SevenSegment(clock12(c.jamaatOf(i), '.'), height: 100, color: AppColors.text),
              ]),
            ),
        ]),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.warningPanel,
            border: Border.all(color: AppColors.warning, width: 3),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(children: [
            _Line('forbidden'.tr, 40, color: AppColors.warning),
            Row(children: [
              forbidden('sunrise', sun.sunrise, sun.sunrise + s.afterSunrise),
              forbidden('noon', sun.noon - s.beforeNoon, sun.noon),
              forbidden('sunset', sun.sunset - s.beforeSunset, sun.sunset),
            ]),
          ]),
        ),
        _Line(lang == 'bn' ? s.notice : s.noticeEn, 58, color: AppColors.gold),
      ],
    );
  }
}

class _Countdown extends StatelessWidget {
  const _Countdown(this.data);

  final (int, int) data;

  @override
  Widget build(BuildContext context) {
    final (index, left) = data;
    final lang = Get.locale?.languageCode ?? 'bn';
    final time = '${(left ~/ 60).toString().padLeft(2, '0')}:${(left % 60).toString().padLeft(2, '0')}';

    Widget text(String value, double size, [Color color = AppColors.text]) => Text(
          value,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: size, height: 1.3, fontWeight: FontWeight.w700, color: color),
        );

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        text('starts'.trParams({'name': prayerKeys[index].tr}), 84, AppColors.gold),
        const SizedBox(height: 60),
        FittedBox(fit: BoxFit.scaleDown, child: text(localDigits(time, lang), 320, AppColors.gold)),
        const SizedBox(height: 60),
        text('rows'.tr, 84),
        const SizedBox(height: 60),
        text('silent'.tr, 64, AppColors.gold),
      ],
    );
  }
}
