import 'package:flutter/material.dart';

import '../core/l10n/generated/app_localizations.dart';

/// 技能等级角标
class LevelBadge extends StatelessWidget {
  final int level; // 0-4
  final bool isTestBased;
  final double? scale;

  const LevelBadge({
    super.key,
    required this.level,
    this.isTestBased = false,
    this.scale = 1.0,
  });

  String _label(AppLocalizations l10n) {
    switch (level) {
      case 1:
        return l10n.skillAware;
      case 2:
        return l10n.skillFamiliar;
      case 3:
        return l10n.skillProficient;
      case 4:
        return l10n.skillExpert;
      default:
        return l10n.skillNotRated;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final label = _label(l10n);
    final isUnlit = level <= 0;

    return Transform.scale(
      scale: scale!,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: isUnlit ? scheme.surfaceContainerHighest : scheme.primaryContainer,
          borderRadius: BorderRadius.circular(999),
          border: isTestBased && !isUnlit
              ? Border.all(color: Colors.amber.shade600, width: 1)
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isTestBased && !isUnlit) ...[
              const Text('⚡', style: TextStyle(fontSize: 11)),
              const SizedBox(width: 3),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 11 * scale!,
                fontWeight: FontWeight.w600,
                color: isUnlit ? scheme.outline : scheme.onPrimaryContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
