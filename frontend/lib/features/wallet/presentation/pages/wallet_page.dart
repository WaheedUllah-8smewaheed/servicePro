import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/router/route_names.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/utils/extensions.dart';
import 'package:mobile/core/utils/formatters.dart';
import 'package:mobile/core/widgets/animated_widgets.dart';
import 'package:mobile/core/widgets/app_card.dart';
import 'package:mobile/core/widgets/empty_state.dart';
import 'package:mobile/core/widgets/error_view.dart';
import 'package:mobile/core/widgets/loading_view.dart';
import 'package:mobile/core/widgets/responsive_layout.dart';
import 'package:mobile/core/widgets/section_header.dart';
import 'package:mobile/features/wallet/domain/entities/wallet_entity.dart';
import 'package:mobile/features/wallet/presentation/providers/wallet_providers.dart';

class WalletPage extends ConsumerWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final walletAsync = ref.watch(walletControllerProvider);
    final onPrimary = context.colorScheme.onPrimary;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const GradientIconBadge(
              icon: Icons.account_balance_wallet_rounded,
              size: 34,
              iconSize: AppIconSizes.sm + 2,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(context.l10n.walletTitle),
          ],
        ),
      ),
      body: AmbientBackdrop(
        child: ResponsivePageContainer(
          maxWidth: AppSpacing.maxWebWidth,
          child: walletAsync.when(
            loading: () => const LoadingView(),
            error: (err, _) => ErrorView(
              message: err is Failure ? err.message : err.toString(),
              onRetry: () =>
                  ref.read(walletControllerProvider.notifier).refresh(),
            ),
            data: (wallet) => RefreshIndicator(
              onRefresh: () =>
                  ref.read(walletControllerProvider.notifier).refresh(),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isSplit = constraints.maxWidth >= 860;

                  final balanceCard = FadeSlideIn(
                    index: 0,
                    child: GradientHeroBanner(
                      padding: const EdgeInsets.all(AppSpacing.xxl),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              GlassPill(
                                icon: Icons.account_balance_wallet_rounded,
                                label: context.l10n.walletBalance,
                              ),
                              Icon(
                                Icons.auto_awesome_rounded,
                                size: AppIconSizes.lg,
                                color: onPrimary.withValues(alpha: 0.9),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          Text(
                            context.l10n.walletCreditsUnit(
                              wallet.balance.toStringAsFixed(0),
                            ),
                            style: AppTextStyles.displayLarge.copyWith(
                              color: onPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            context.l10n.walletTopUpHint,
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: onPrimary.withValues(alpha: 0.85),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          OutlinedButton.icon(
                            onPressed: () async {
                              await context.push(RouteNames.workerWalletTopUp);
                              if (context.mounted) {
                                await ref
                                    .read(walletControllerProvider.notifier)
                                    .refresh();
                              }
                            },
                            icon: const Icon(Icons.add_rounded),
                            label: Text(context.l10n.walletAddCredits),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: onPrimary,
                              side: BorderSide(
                                color: onPrimary.withValues(alpha: 0.7),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );

                  final transactionsSection = Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FadeSlideIn(
                        index: 1,
                        child: SectionHeader(
                          title: context.l10n.walletTransactions,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (wallet.transactions.isEmpty)
                        FadeSlideIn(
                          index: 2,
                          child: AppCard(
                            child: EmptyState(
                              title: context.l10n.walletNoTransactions,
                              icon: Icons.receipt_long_outlined,
                            ),
                          ),
                        )
                      else
                        ...List.generate(
                          wallet.transactions.length,
                          (index) => FadeSlideIn(
                            index: index + 2,
                            child: Padding(
                              padding:
                                  const EdgeInsets.only(bottom: AppSpacing.sm),
                              child: _TransactionTile(
                                transaction: wallet.transactions[index],
                              ),
                            ),
                          ),
                        ),
                    ],
                  );

                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: context.pagePadding,
                    children: isSplit
                        ? [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 5, child: balanceCard),
                                const SizedBox(width: AppSpacing.xl),
                                Expanded(flex: 7, child: transactionsSection),
                              ],
                            ),
                          ]
                        : [
                            balanceCard,
                            const SizedBox(height: AppSpacing.xxl),
                            transactionsSection,
                          ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.transaction});

  final WalletTransactionEntity transaction;

  @override
  Widget build(BuildContext context) {
    final isCredit = transaction.isCredit;
    final amountColor =
        isCredit ? context.statusColors.success : context.colorScheme.error;
    final tintColor = isCredit
        ? context.statusColors.successTint
        : context.appColors.errorTint;
    final sign = isCredit ? '+' : '';

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm + 2),
            decoration: BoxDecoration(
              color: tintColor,
              borderRadius: AppRadius.roundedMd,
            ),
            child: Icon(
              isCredit
                  ? Icons.arrow_downward_rounded
                  : Icons.arrow_upward_rounded,
              size: AppIconSizes.md,
              color: amountColor,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.typeDisplay.isNotEmpty
                      ? transaction.typeDisplay
                      : transaction.type.apiValue,
                  style: AppTextStyles.titleSmall.copyWith(
                    color: context.colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (transaction.note.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    transaction.note,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  Formatters.dateTime(transaction.createdAt),
                  style: AppTextStyles.labelSmall.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$sign${transaction.amount.toStringAsFixed(0)}',
                style: AppTextStyles.titleMedium.copyWith(
                  color: amountColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                transaction.balanceAfter.toStringAsFixed(0),
                style: AppTextStyles.labelSmall.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
