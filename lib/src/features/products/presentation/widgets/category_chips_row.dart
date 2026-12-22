import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mini_shop/src/core/i18n/locale_keys.g.dart';
import 'package:mini_shop/src/extensions/context_extension.dart';
import 'package:mini_shop/src/shared/widgets/ui/app/actions/app_chip.dart';
import '../providers/products_providers.dart';

class CategoryChipsRow extends ConsumerWidget {
  const CategoryChipsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);

    return SizedBox(
      height: 48,
      child: categoriesAsync.when(
        data: (categories) {
          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: categories.length + 1,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              if (index == 0) {
                final isAllSelected = selectedCategory == null;
                return AppChip(
                  label: LocaleKeys.products_all_categories.tr(),
                  selected: isAllSelected,
                  onSelected: (_) {
                    ref.read(selectedCategoryProvider.notifier).select(null);
                  },
                );
              }

              final category = categories[index - 1];
              final isSelected = selectedCategory == category.slug;
              return AppChip(
                label: category.name,
                selected: isSelected,
                onSelected: (_) {
                  ref.read(selectedCategoryProvider.notifier).select(category.slug);
                },
              );
            },
          );
        },
        loading: () => ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          itemCount: 5,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, __) => const AppChip(
            label: '           ',
            selected: false,
          ),
        ),
        error: (error, _) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Text(
                'Failed to load categories',
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colors.error,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.refresh, size: 20),
                onPressed: () => ref.invalidate(categoriesProvider),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
