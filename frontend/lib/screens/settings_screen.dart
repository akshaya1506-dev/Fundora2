import 'package:material_ui/material_ui.dart';

import '../l10n/fundora_strings.dart';
import '../theme/fundora_theme.dart';
import '../utils/currency_formatter.dart';
import '../utils/india_locale.dart';
import '../widgets/responsive_layout.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.language,
    required this.onLanguageChanged,
  });

  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(language);
    final sampleDate = DateTime.utc(2026, 12, 31, 9, 53);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= ResponsiveBreakpoints.tablet;
        final cols = isTablet ? 2 : 1;
        final innerW = constraints.maxWidth - 32;
        final cardW = cols == 1 ? double.infinity : (innerW - 14) / 2;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              strings.settingsTitle,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: FundoraColors.royalPurple,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              strings.settingsSubtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: FundoraColors.textMuted,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.languageLabel,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: FundoraColors.royalPurple,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<AppLanguage>(
                      segments: [
                        for (final lang in AppLanguage.values)
                          ButtonSegment(
                            value: lang,
                            icon: const Icon(Icons.translate, size: 17),
                            label: Text(lang.displayName),
                          ),
                      ],
                      selected: {language},
                      onSelectionChanged: (sel) => onLanguageChanged(sel.first),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.regionalTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: FundoraColors.royalPurple,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 14,
                      runSpacing: 12,
                      children: [
                        _LocaleInfoTile(
                          width: cardW,
                          icon: Icons.currency_rupee,
                          label: 'Indian Currency',
                          value: '${IndiaLocaleConfig.currencySymbol} (${IndiaLocaleConfig.currencyCode})',
                        ),
                        _LocaleInfoTile(
                          width: cardW,
                          icon: Icons.phone_android_outlined,
                          label: 'Mobile Number Format',
                          value: formatIndianMobile('9876543210'),
                        ),
                        _LocaleInfoTile(
                          width: cardW,
                          icon: Icons.calendar_today_outlined,
                          label: 'Date Format (${IndiaLocaleConfig.dateFormatPattern})',
                          value: formatDdMmYyyy(sampleDate),
                        ),
                        _LocaleInfoTile(
                          width: cardW,
                          icon: Icons.schedule_outlined,
                          label: 'Time Zone',
                          value: '${IndiaLocaleConfig.timeZone} · ${IndiaLocaleConfig.timeZoneAbbr}',
                        ),
                        _LocaleInfoTile(
                          width: cardW,
                          icon: Icons.format_list_numbered,
                          label: 'Indian Number Formatting',
                          value: '${formatInr(148500)} · ${formatInr(1250000)}',
                        ),
                        _LocaleInfoTile(
                          width: cardW,
                          icon: Icons.access_time,
                          label: 'IST Timestamp Sample',
                          value: formatIstTimestamp(sampleDate),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _LocaleInfoTile extends StatelessWidget {
  const _LocaleInfoTile({
    required this.width,
    required this.icon,
    required this.label,
    required this.value,
  });

  final double width;
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width == double.infinity ? null : width,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: FundoraColors.warmIvory,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: FundoraColors.purpleOutline),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: FundoraColors.lavenderTint,
            child: Icon(icon, color: FundoraColors.royalPurple, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: FundoraColors.textMuted,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    color: FundoraColors.royalPurple,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
