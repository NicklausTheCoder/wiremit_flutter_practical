import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/dev/debug_settings.dart';
import '../../core/formatting/formatters.dart';
import '../../core/navigation/routes.dart';
import '../../core/providers.dart';
import '../../domain/models.dart';
import '../card/card_details_screen.dart';
import '../identity/document_screen.dart';
import '../settings/settings_screen.dart';
import '../shared/activity_row.dart';
import '../shared/presenters.dart';
import 'dashboard_controller.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dashboardControllerProvider);
    final controller = ref.read(dashboardControllerProvider.notifier);

    return Scaffold(
      body: SafeArea(
        child: state.when(
          skipLoadingOnRefresh: true,
          skipLoadingOnReload: true,
          loading: () => const _DashboardSkeleton(),
          error: (error, _) => ErrorState(
            title: 'We couldn\'t load your account',
            message: 'Check your connection and try again. Your money is safe.',
            onRetry: controller.retry,
            hint: ref.watch(debugSettingsProvider).failDashboard
                ? 'Dashboard failure is switched on in Settings > Developer.'
                : null,
          ),
          data: (data) => RefreshIndicator(
            onRefresh: () async {
              final ok = await controller.refresh();
              if (!ok && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Couldn\'t refresh. Showing your last update.',
                    ),
                  ),
                );
              }
            },
            child: _DashboardContent(data: data),
          ),
        ),
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({required this.data});

  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    final now = DateTime.now();
    final recent = data.activity;

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            WmSpacing.screen,
            WmSpacing.lg,
            WmSpacing.sm,
            0,
          ),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                WmAvatar(initials: data.customer.initials),
                const SizedBox(width: WmSpacing.md),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          greetingFor(now),
                          style: WmType.caption.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                        Text(
                          data.customer.firstName,
                          style: WmType.heading.copyWith(color: c.textPrimary),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Settings',
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () => Navigator.of(
                    context,
                  ).push(wmRoute(context, (_) => const SettingsScreen())),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            WmSpacing.screen,
            WmSpacing.lg,
            WmSpacing.screen,
            0,
          ),
          sliver: SliverList.list(
            children: [
              _BalanceCard(data: data, now: now),
              const SizedBox(height: WmSpacing.md),
              _IdentityBanner(status: data.identityStatus),
            ],
          ),
        ),
        SliverToBoxAdapter(
          child: WmSectionHeader(
            title: 'Your card',
            actionLabel: 'Manage',
            onAction: () => Navigator.of(
              context,
            ).push(wmRoute(context, (_) => const CardDetailsScreen())),
          ),
        ),
        SliverToBoxAdapter(
          child: WmListRow(
            leading: const CardThumbnail(),
            title: 'Wiremit Visa',
            subtitle: Formatters.maskedCard(data.card.last4),
            semanticLabel:
                'Wiremit Visa ending ${data.card.last4}, '
                '${data.card.walletStatus.label}',
            trailing: StatusChip(
              label: data.card.walletStatus.label,
              tone: data.card.walletStatus.tone,
            ),
            onTap: () => Navigator.of(
              context,
            ).push(wmRoute(context, (_) => const CardDetailsScreen())),
          ),
        ),
        SliverToBoxAdapter(child: WmSectionHeader(title: 'Activity')),
        if (recent.isEmpty)
          const SliverToBoxAdapter(
            child: EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No activity yet',
              message: 'Money you send and receive will show up here.',
            ),
          )
        else
          SliverList.builder(
            itemCount: recent.length,
            itemBuilder: (context, i) =>
                ActivityRow(activity: recent[i], now: now),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: WmSpacing.xl)),
      ],
    );
  }
}

class _BalanceCard extends ConsumerWidget {
  const _BalanceCard({required this.data, required this.now});

  final DashboardData data;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.wm;
    final hidden = ref.watch(balanceHiddenProvider);
    final balance = data.balance;
    final age = now.difference(data.updatedAt);
    final updated = age.inMinutes < 1
        ? 'Updated just now'
        : 'Updated ${Formatters.activityDate(data.updatedAt, now: now)}';

    return Container(
      padding: const EdgeInsets.fromLTRB(
        WmSpacing.lg,
        WmSpacing.sm,
        WmSpacing.xs,
        WmSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(WmRadius.card),
        border: Border.all(color: c.border.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Available balance',
                  style: WmType.caption.copyWith(color: c.textSecondary),
                ),
              ),
              IconButton(
                tooltip: hidden ? 'Show balance' : 'Hide balance',
                icon: Icon(
                  hidden
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
                onPressed: () =>
                    ref.read(balanceHiddenProvider.notifier).toggle(),
              ),
            ],
          ),
          AmountDisplay(
            text: hidden
                ? Formatters.hiddenMoney(balance.currency)
                : Formatters.money(balance),
            semanticLabel: hidden
                ? 'Balance hidden'
                : 'Available balance, '
                      '${Formatters.moneyForScreenReader(balance)}',
          ),
          const SizedBox(height: WmSpacing.xs),
          Text(updated, style: WmType.caption.copyWith(color: c.textSecondary)),
        ],
      ),
    );
  }
}

class _IdentityBanner extends StatelessWidget {
  const _IdentityBanner({required this.status});

  final IdentityStatus status;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    final notStarted = status == IdentityStatus.notStarted;
    final text = switch (status) {
      IdentityStatus.notStarted => 'Verify your identity to unlock your card',
      IdentityStatus.inReview => 'We\'re checking your identity',
      IdentityStatus.verified => 'Your identity is verified',
    };

    return Container(
      padding: const EdgeInsets.only(left: WmSpacing.md, right: WmSpacing.xs),
      constraints: const BoxConstraints(minHeight: 56),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(WmRadius.card),
        border: Border.all(color: c.border.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(
            notStarted ? Icons.verified_user_outlined : Icons.shield_outlined,
            color: c.primary,
          ),
          const SizedBox(width: WmSpacing.md),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: WmSpacing.md),
              child: Text(
                text,
                style: WmType.caption.copyWith(color: c.textPrimary),
              ),
            ),
          ),
          if (notStarted)
            WmButton.text(
              label: 'Start',
              onPressed: () => Navigator.of(
                context,
              ).push(wmRoute(context, (_) => const DocumentScreen())),
            )
          else
            Padding(
              padding: const EdgeInsets.only(right: WmSpacing.sm),
              child: StatusChip(label: status.label, tone: status.tone),
            ),
        ],
      ),
    );
  }
}

class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading your dashboard',
      liveRegion: true,
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: WmSpacing.lg),
        children: const [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: WmSpacing.screen),
            child: Row(
              children: [
                Skeleton.circle(),
                SizedBox(width: WmSpacing.md),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Skeleton(width: 90, height: 12),
                    SizedBox(height: WmSpacing.xs),
                    Skeleton(width: 60),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: WmSpacing.lg),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: WmSpacing.screen),
            child: Skeleton(height: 132, radius: WmRadius.card),
          ),
          SizedBox(height: WmSpacing.md),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: WmSpacing.screen),
            child: Skeleton(height: 56, radius: WmRadius.card),
          ),
          SizedBox(height: WmSpacing.xl),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: WmSpacing.screen),
            child: Skeleton(width: 100),
          ),
          ActivityRowSkeleton(),
          SizedBox(height: WmSpacing.md),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: WmSpacing.screen),
            child: Skeleton(width: 120),
          ),
          ActivityRowSkeleton(),
          ActivityRowSkeleton(),
          ActivityRowSkeleton(),
        ],
      ),
    );
  }
}
