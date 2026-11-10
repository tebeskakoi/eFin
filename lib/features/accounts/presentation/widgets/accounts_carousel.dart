import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_radii.dart';
import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/features/accounts/data/accounts_list_provider.dart';
import 'package:fintuck/features/accounts/presentation/widgets/account_overview_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AccountsCarousel extends ConsumerStatefulWidget {
  const AccountsCarousel({super.key});

  @override
  ConsumerState<AccountsCarousel> createState() => _AccountsCarouselState();
}

class _AccountsCarouselState extends ConsumerState<AccountsCarousel> {
  final _pageController = PageController(
    viewportFraction: AppSizes.carouselViewportFraction,
  );
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accountsAsync = ref.watch(accountsListProvider);

    return accountsAsync.when(
      loading: () => const SizedBox(height: AppSizes.accountCardHeight),
      error: (_, _) => const SizedBox.shrink(),
      data: (result) {
        if (result.isFailure) return const SizedBox.shrink();
        final accounts = result.valueOrNull ?? [];

        if (accounts.isEmpty) return const SizedBox.shrink();

        return Column(
          children: [
            SizedBox(
              height: AppSizes.accountCardHeight,
              child: PageView.builder(
                controller: _pageController,
                padEnds: false,
                physics: const BouncingScrollPhysics(),
                itemCount: accounts.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) {
                  return Padding(
                    padding: EdgeInsets.only(
                      left: AppSpacing.s16,
                      right: index == accounts.length - 1 ? AppSpacing.s16 : 0,
                    ),
                    child: AccountOverviewCard(accounts[index]),
                  );
                },
              ),
            ),

            if (accounts.length > 1) ...[
              const SizedBox(height: AppSpacing.s16),
              _CustomPageIndicator(
                count: accounts.length,
                currentIndex: _currentPage,
              ),
            ],
          ],
        );
      },
    );
  }
}

class _CustomPageIndicator extends StatelessWidget {
  const _CustomPageIndicator({required this.count, required this.currentIndex});

  final int count;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final isActive = index == currentIndex;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
          height: AppSizes.indicatorDotHeight,
          width: isActive
              ? AppSizes.indicatorActiveWidth
              : AppSizes.indicatorDotWidth,
          decoration: BoxDecoration(
            color: isActive
                ? context.colors.textPrimary
                : context.colors.textPrimary.withValues(alpha: 0.3),
            borderRadius: AppRadii.fullAll,
          ),
        );
      }),
    );
  }
}
