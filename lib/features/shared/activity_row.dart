import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/formatting/formatters.dart';
import '../../domain/models.dart';
import 'presenters.dart';

class ActivityRow extends StatelessWidget {
  const ActivityRow({super.key, required this.activity, required this.now});

  final Activity activity;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    final a = activity;
    final date = Formatters.activityDate(a.date, now: now);
    final amount = Formatters.signedMoney(a.amount, a.direction);
    final incoming = a.direction == ActivityDirection.incoming;

    return WmListRow(
      title: a.title,
      subtitle: date,
      semanticLabel:
          '${a.title}, $date, '
          '${incoming ? 'received' : 'sent'} '
          '${Formatters.moneyForScreenReader(a.amount)}, ${a.status.label}',
      leading: a.category.isPerson
          ? WmAvatar(initials: Formatters.initials(a.title))
          : WmAvatar(icon: a.category.icon),
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          AmountDisplay(
            text: amount,
            size: AmountSize.small,
            color: incoming ? c.success : c.textPrimary,
          ),
          const SizedBox(height: WmSpacing.xs),
          StatusChip(label: a.status.label, tone: a.status.tone),
        ],
      ),
    );
  }
}

class ActivityRowSkeleton extends StatelessWidget {
  const ActivityRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(
        horizontal: WmSpacing.screen,
        vertical: WmSpacing.md,
      ),
      child: Row(
        children: [
          Skeleton.circle(),
          SizedBox(width: WmSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Skeleton(width: 140),
                SizedBox(height: WmSpacing.sm),
                Skeleton(width: 80, height: 12),
              ],
            ),
          ),
          Skeleton(width: 72),
        ],
      ),
    );
  }
}

class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    required this.title,
    required this.message,
    required this.onRetry,
    this.hint,
  });

  final String title;
  final String message;
  final VoidCallback onRetry;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(WmSpacing.screen),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_outlined, size: 48, color: c.textSecondary),
            const SizedBox(height: WmSpacing.lg),
            Semantics(
              header: true,
              liveRegion: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: WmType.title.copyWith(color: c.textPrimary),
              ),
            ),
            const SizedBox(height: WmSpacing.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: WmType.body.copyWith(color: c.textSecondary),
            ),
            const SizedBox(height: WmSpacing.xl),
            WmButton(label: 'Try again', onPressed: onRetry),
            if (hint != null) ...[
              const SizedBox(height: WmSpacing.md),
              Text(
                hint!,
                textAlign: TextAlign.center,
                style: WmType.caption.copyWith(color: c.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return Padding(
      padding: const EdgeInsets.all(WmSpacing.screen),
      child: Column(
        children: [
          Icon(icon, size: 40, color: c.textSecondary),
          const SizedBox(height: WmSpacing.md),
          Text(
            title,
            textAlign: TextAlign.center,
            style: WmType.heading.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: WmSpacing.xs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: WmType.caption.copyWith(color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}
