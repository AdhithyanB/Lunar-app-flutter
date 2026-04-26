// lib/features/catalogue/screens/catalogue_screen.dart

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import '../models/product_model.dart';
import '../providers/catalogue_provider.dart';
import '../../home/providers/home_provider.dart';
import '../../../core/theme/app_theme.dart';

class CatalogueScreen extends ConsumerStatefulWidget {
  const CatalogueScreen({super.key});

  @override
  ConsumerState<CatalogueScreen> createState() =>
      _CatalogueScreenState();
}

class _CatalogueScreenState
    extends ConsumerState<CatalogueScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredAsync =
        ref.watch(filteredProductsProvider);
    final selectedCat =
        ref.watch(selectedCategoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Catalogue')),
      body: Column(children: [

        // ── Search bar ────────────────────────────────
        Padding(
          padding:
              const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (v) {
              ref
                  .read(searchQueryProvider.notifier)
                  .state = v;
              setState(() {});
            },
            style: const TextStyle(
                color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: 'Search jewellery…',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear,
                          size: 18),
                      onPressed: () {
                        _searchCtrl.clear();
                        ref
                            .read(searchQueryProvider
                                .notifier)
                            .state = '';
                        setState(() {});
                      })
                  : null,
            ),
          ),
        ),

        // ── Category filter chips ─────────────────────
        Consumer(builder: (context, ref, _) {
          final cats = ref.watch(categoriesProvider);
          return cats.when(
            data: (list) => SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 8),
                children: [
                  _FilterChip(
                    label: 'All',
                    value: 'all',
                    selected: selectedCat == 'all',
                  ),
                  ...list.map((c) {
                    final name =
                        c['name'] as String? ?? '';
                    final value = name.toLowerCase();
                    return _FilterChip(
                      label: name,
                      value: value,
                      selected: selectedCat == value,
                    );
                  }),
                ],
              ),
            ),
            loading: () =>
                const SizedBox(height: 48),
            error: (_, __) =>
                const SizedBox(height: 48),
          );
        }),

        const Divider(height: 1),

        // ── Product grid ──────────────────────────────
        Expanded(
          child: filteredAsync.when(
            data: (list) => list.isEmpty
                ? const _EmptyState()
                : GridView.builder(
                    padding:
                        const EdgeInsets.all(14),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.70,
                    ),
                    itemCount: list.length,
                    itemBuilder: (_, i) =>
                        _ProductGridCard(
                            product: list[i]),
                  ),
            loading: () => const _ShimmerGrid(),
            error: (e, _) => Center(
              child: Text('Error: $e',
                  style: const TextStyle(
                      color: AppColors.error)),
            ),
          ),
        ),
      ]),
    );
  }
}

// ── Filter Chip ───────────────────────────────────────────────────────────────
class _FilterChip extends ConsumerWidget {
  final String label;
  final String value;
  final bool selected;
  const _FilterChip({
    required this.label,
    required this.value,
    required this.selected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () => ref
          .read(selectedCategoryProvider.notifier)
          .state = value,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(
            horizontal: 14, vertical: 4),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.gold
              : AppColors.bgCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: selected
                  ? AppColors.gold
                  : AppColors.divider),
        ),
        child: Text(label,
            style: TextStyle(
              color: selected
                  ? AppColors.bgDark
                  : AppColors.textSecondary,
              fontSize: 12,
              fontWeight: selected
                  ? FontWeight.w600
                  : FontWeight.normal,
            )),
      ),
    );
  }
}

// ── Product Grid Card ─────────────────────────────────────────────────────────
class _ProductGridCard extends StatelessWidget {
  final ProductModel product;
  const _ProductGridCard({required this.product});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () =>
          context.push('/product/${product.id}'),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(12),
          border:
              Border.all(color: AppColors.divider),
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            // ── Image ──────────────────────────────
            Expanded(
              flex: 3,
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(
                        top: Radius.circular(12)),
                child: product.imageUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: product.imageUrl,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        placeholder: (_, __) =>
                            Container(
                                color: AppColors
                                    .bgElevated),
                        errorWidget:
                            (_, __, ___) => Container(
                          color: AppColors.bgElevated,
                          child: const Icon(
                              Icons.diamond_outlined,
                              color:
                                  AppColors.textHint),
                        ),
                      )
                    : Container(
                        color: AppColors.bgElevated,
                        child: const Center(
                          child: Icon(
                              Icons.diamond_outlined,
                              color: AppColors.textHint,
                              size: 40),
                        ),
                      ),
              ),
            ),

            // ── Info ────────────────────────────────
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    // Name
                    Text(product.name,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontSize: 12),
                        maxLines: 2,
                        overflow:
                            TextOverflow.ellipsis),

                    // Category
                    Text(product.categoryName,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(fontSize: 10)),

                    // Weight info
                    Row(
                      children: [
                        if (product
                            .grossWeight.isNotEmpty)
                          Flexible(
                            child: Text(
                              'GW: ${product.grossWeight}g',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    fontSize: 10,
                                    color: AppColors
                                        .textSecondary,
                                  ),
                              overflow:
                                  TextOverflow.ellipsis,
                            ),
                          ),
                        if (product
                                .grossWeight
                                .isNotEmpty &&
                            product
                                .netWeight.isNotEmpty)
                          const Text('  |  ',
                              style: TextStyle(
                                  color:
                                      AppColors.divider,
                                  fontSize: 10)),
                        if (product
                            .netWeight.isNotEmpty)
                          Flexible(
                            child: Text(
                              'NW: ${product.netWeight}g',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    fontSize: 10,
                                    color: AppColors.gold,
                                    fontWeight:
                                        FontWeight.w600,
                                  ),
                              overflow:
                                  TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off,
                color: AppColors.textHint, size: 52),
            const SizedBox(height: 12),
            Text('No products found',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium),
          ],
        ),
      );
}

// ── Shimmer grid ──────────────────────────────────────────────────────────────
class _ShimmerGrid extends StatelessWidget {
  const _ShimmerGrid();

  @override
  Widget build(BuildContext context) =>
      GridView.builder(
        padding: const EdgeInsets.all(14),
        gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.70,
        ),
        itemCount: 6,
        itemBuilder: (_, __) => Shimmer.fromColors(
          baseColor: AppColors.bgCard,
          highlightColor: AppColors.bgElevated,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius:
                  BorderRadius.circular(12),
            ),
          ),
        ),
      );
}
