// lib/features/home/screens/home_screen.dart

import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import '../providers/home_provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../catalogue/providers/catalogue_provider.dart';
import '../../catalogue/models/product_model.dart';
import '../../../core/theme/app_theme.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bannersAsync    = ref.watch(bannersProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final goldPriceAsync  = ref.watch(goldPriceProvider);
    final productsAsync   = ref.watch(productsProvider);
    final userAsync       = ref.watch(userProfileProvider);

    final userName =
        userAsync.valueOrNull?.name.split(' ').first ?? 'there';

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: const Text('Lunar Jewellers'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => context.go('/catalogue'),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.navy,
        backgroundColor: AppColors.bgCard,
        onRefresh: () async {
          ref.invalidate(bannersProvider);
          ref.invalidate(goldPriceProvider);
          ref.invalidate(productsProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Greeting ──────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hello, $userName 👋',
                      style: Theme.of(context).textTheme.titleLarge,
                      overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text('Discover fine jewellery today',
                      style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),

              // ── Gold price ticker ──────────────────────
              goldPriceAsync.when(
                data: (data) => _GoldPriceTicker(data: data),
                loading: () => const _Shimmer(height: 62),
                error: (_, __) => const SizedBox.shrink(),
              ),

              const SizedBox(height: 16),

              // ── Banners ────────────────────────────────
              bannersAsync.when(
                data: (list) => list.isEmpty
                    ? const _FallbackBanner()
                    : CarouselSlider(
                        options: CarouselOptions(
                          height: 170,
                          autoPlay: true,
                          enlargeCenterPage: true,
                          viewportFraction: 0.92,
                          autoPlayInterval: const Duration(seconds: 4),
                        ),
                        items: list.map((b) => _BannerCard(
                          imageUrl: b['imageUrl'] as String? ?? '',
                          title:    b['title']    as String? ?? '',
                        )).toList(),
                      ),
                loading: () => const _Shimmer(height: 170),
                error: (_, __) => const _FallbackBanner(),
              ),

              const SizedBox(height: 22),

              // ── Categories ─────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text('Shop by Category',
                  style: Theme.of(context).textTheme.headlineMedium),
              ),
              const SizedBox(height: 12),
              categoriesAsync.when(
                data: (list) => SizedBox(
                  height: 90,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (_, i) => _CategoryChip(
                      label:   list[i]['name']     as String? ?? '',
                      iconUrl: list[i]['imageUrl'] as String? ?? '',
                    ),
                  ),
                ),
                loading: () => const _Shimmer(height: 90),
                error: (_, __) => const SizedBox.shrink(),
              ),

              const SizedBox(height: 22),

              // ── Featured ───────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Featured',
                      style: Theme.of(context).textTheme.headlineMedium),
                    GestureDetector(
                      onTap: () => context.go('/catalogue'),
                      child: Text('View All',
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: AppColors.gold,
                            fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              productsAsync.when(
                data: (list) => list.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(child: Text('No products yet',
                          style: Theme.of(context).textTheme.bodyMedium)))
                    : GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.74,
                        ),
                        itemCount: list.length > 6 ? 6 : list.length,
                        itemBuilder: (_, i) =>
                            _ProductCard(product: list[i]),
                      ),
                loading: () => const _Shimmer(height: 280),
                error: (_, __) => const SizedBox.shrink(),
              ),

              // ── FIX: bottom padding so content clears nav bar ──
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _Shimmer extends StatelessWidget {
  final double height;
  const _Shimmer({required this.height});
  @override
  Widget build(BuildContext context) => Shimmer.fromColors(
    baseColor: AppColors.bgElevated,
    highlightColor: AppColors.bgCard,
    child: Container(height: height,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(color: AppColors.bgElevated,
        borderRadius: BorderRadius.circular(12))),
  );
}

class _GoldPriceTicker extends StatelessWidget {
  final Map<String, dynamic> data;
  const _GoldPriceTicker({required this.data});

  @override
  Widget build(BuildContext context) {
    final p22k = data['pricePerGram22k'] ?? 0;
    final p24k = data['pricePerGram24k'] ?? 0;
    final date = data['date'] as String? ?? '';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(color: AppColors.shadow,
            blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(children: [
        Container(width: 32, height: 32,
          decoration: BoxDecoration(
            color: AppColors.gold.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8)),
          child: const Icon(Icons.show_chart,
              color: AppColors.gold, size: 17)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Gold Rate${date.isNotEmpty ? '  ·  $date' : ''}',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(fontSize: 10)),
              Text('22K: ₹$p22k  |  24K: ₹$p24k',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: AppColors.gold, fontSize: 13),
                overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
        const Icon(Icons.verified, color: AppColors.gold, size: 14),
      ]),
    );
  }
}

class _FallbackBanner extends StatelessWidget {
  const _FallbackBanner();
  @override
  Widget build(BuildContext context) => Container(
    height: 170,
    margin: const EdgeInsets.symmetric(horizontal: 16),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [AppColors.navyDark, AppColors.navy],
        begin: Alignment.topLeft, end: Alignment.bottomRight),
      borderRadius: BorderRadius.circular(16)),
    child: Center(child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.diamond_outlined, color: AppColors.gold, size: 36),
        const SizedBox(height: 8),
        Text('Lunar Jewellers',
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(color: Colors.white)),
        Text('Pure. Trusted. Timeless.',
          style: TextStyle(fontSize: 11,
            color: Colors.white.withValues(alpha: 0.6),
            fontStyle: FontStyle.italic)),
      ],
    )),
  );
}

class _BannerCard extends StatelessWidget {
  final String imageUrl;
  final String title;
  const _BannerCard({required this.imageUrl, required this.title});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(vertical: 4),
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
    clipBehavior: Clip.antiAlias,
    child: imageUrl.isNotEmpty
        ? Stack(fit: StackFit.expand, children: [
            CachedNetworkImage(imageUrl: imageUrl, fit: BoxFit.cover),
            if (title.isNotEmpty)
              Positioned(bottom: 12, left: 14, right: 14,
                child: Text(title,
                  style: const TextStyle(color: Colors.white,
                    fontWeight: FontWeight.bold, fontSize: 15,
                    shadows: [Shadow(blurRadius: 8)]),
                  maxLines: 1, overflow: TextOverflow.ellipsis)),
          ])
        : const _FallbackBanner(),
  );
}

class _CategoryChip extends ConsumerWidget {
  final String label;
  final String iconUrl;
  const _CategoryChip({required this.label, required this.iconUrl});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () {
        ref.read(selectedCategoryProvider.notifier).state =
            label.toLowerCase();
        context.go('/catalogue');
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56, height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.bgCard,
              border: Border.all(color: AppColors.border),
              boxShadow: [BoxShadow(color: AppColors.shadow,
                  blurRadius: 6, offset: const Offset(0, 2))],
            ),
            child: iconUrl.isNotEmpty
                ? ClipOval(child: CachedNetworkImage(
                    imageUrl: iconUrl, fit: BoxFit.cover))
                : const Icon(Icons.diamond_outlined,
                    color: AppColors.navy, size: 22),
          ),
          const SizedBox(height: 5),
          SizedBox(
            width: 62,
            child: Text(label,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(fontSize: 10),
              textAlign: TextAlign.center,
              maxLines: 2, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final ProductModel product;
  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/product/${product.id}'),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
          boxShadow: [BoxShadow(color: AppColors.shadow,
              blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(14)),
                child: product.imageUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: product.imageUrl,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        placeholder: (_, __) => Container(color: AppColors.bgElevated),
                        errorWidget: (_, __, ___) => Container(
                          color: AppColors.bgElevated,
                          child: const Icon(Icons.diamond_outlined,
                              color: AppColors.textHint)),
                      )
                    : Container(color: AppColors.bgElevated,
                        child: const Center(child: Icon(
                            Icons.diamond_outlined,
                            color: AppColors.textHint, size: 36))),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 7, 8, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Text(product.name,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                    // Weight only — no price
                    Row(children: [
                      if (product.grossWeight.isNotEmpty)
                        Flexible(child: Text(
                          'GW: ${product.grossWeight}g',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(fontSize: 10,
                              color: AppColors.textSecondary),
                          overflow: TextOverflow.ellipsis)),
                      if (product.grossWeight.isNotEmpty &&
                          product.netWeight.isNotEmpty)
                        const Text('  ·  ',
                          style: TextStyle(color: AppColors.divider, fontSize: 10)),
                      if (product.netWeight.isNotEmpty)
                        Flexible(child: Text(
                          'NW: ${product.netWeight}g',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(fontSize: 10,
                              color: AppColors.gold,
                              fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis)),
                    ]),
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
