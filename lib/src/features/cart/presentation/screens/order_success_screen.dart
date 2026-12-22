import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mini_shop/src/core/i18n/locale_keys.g.dart';
import 'package:mini_shop/src/extensions/context_extension.dart';
import 'package:mini_shop/src/routing/app_routes.dart';
import 'package:mini_shop/src/shared/widgets/ui/app/actions/app_button.dart';

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final tt = context.textTheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          context.go(AppRoutes.home);
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 88,
                    color: cs.primary,
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  LocaleKeys.order_success_title.tr(),
                  textAlign: TextAlign.center,
                  style: tt.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  LocaleKeys.order_success_subtitle.tr(),
                  textAlign: TextAlign.center,
                  style: tt.bodyMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: AppButton(
                    label: LocaleKeys.order_success_back_to_home.tr(),
                    prefixIcon: const Icon(Icons.shopping_bag_outlined, size: 20),
                    onPressed: () {
                      context.go(AppRoutes.home);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
