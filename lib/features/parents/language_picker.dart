import 'package:material_ui/material_ui.dart';

import '../../design_system/tokens.dart';
import '../../l10n/gen/app_localizations.dart';

/// Device language (null) / English / Arabic. Add languages here as ARB files arrive.
class LanguagePicker extends StatelessWidget {
  const LanguagePicker({super.key, required this.value, required this.onChanged});
  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final options = <(String?, String)>[
      (null, l.languageSystem),
      ('en', l.languageEnglish),
      ('ar', l.languageArabic),
    ];
    return SegmentedButton<String?>(
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        minimumSize: const Size(0, MkaSizes.minTouch),
        selectedBackgroundColor: MkaColors.emerald,
        selectedForegroundColor: MkaColors.white,
        backgroundColor: MkaColors.white,
      ),
      segments: [
        for (final o in options) ButtonSegment(value: o.$1, label: Text(o.$2, maxLines: 1)),
      ],
      selected: {value},
      emptySelectionAllowed: false,
      onSelectionChanged: (s) => onChanged(s.first),
    );
  }
}
