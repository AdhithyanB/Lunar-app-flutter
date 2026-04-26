// lib/features/profile/screens/profile_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../core/theme/app_theme.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userProfileProvider);

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: userAsync.when(
        data: (user) {
          if (user == null) {
            return const Center(child: Text('Not logged in'));
          }
          return CustomScrollView(
            slivers: [
              // ── Hero header ──────────────────────────
              SliverAppBar(
                expandedHeight: 220,
                pinned: true,
                backgroundColor: AppColors.navyDark,
                foregroundColor: Colors.white,
                title: const Text('My Profile',
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: 'Cinzel',
                    fontSize: 16,
                    letterSpacing: 1)),
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.navyDark, AppColors.navy, AppColors.navyMid],
                      ),
                    ),
                    child: Stack(children: [
                      // Decorative circles
                      Positioned(top: -30, right: -30,
                        child: Container(width: 140, height: 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.04)))),
                      Positioned(bottom: -20, left: -20,
                        child: Container(width: 100, height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.gold.withValues(alpha: 0.07)))),
                      // Content
                      Positioned(
                        bottom: 20, left: 0, right: 0,
                        child: Column(children: [
                          // Avatar
                          Container(
                            width: 80, height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [AppColors.gold, AppColors.goldDark],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight),
                              boxShadow: [BoxShadow(
                                color: AppColors.gold.withValues(alpha: 0.4),
                                blurRadius: 16, spreadRadius: 2)],
                            ),
                            child: Center(
                              child: Text(
                                user.name.isNotEmpty
                                    ? user.name[0].toUpperCase()
                                    : '?',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 32,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'Cinzel'),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(user.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'Cinzel')),
                          const SizedBox(height: 2),
                          Text(user.phone,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.65),
                              fontSize: 13)),
                        ]),
                      ),
                    ]),
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Column(children: [

                  const SizedBox(height: 16),

                  // ── Info section ─────────────────────
                  _SectionHeader(title: 'Personal Details',
                      icon: Icons.person_outline),
                  _InfoCard(items: [
                    _InfoItem(icon: Icons.person_outline,
                        label: 'Full Name', value: user.name),
                    _InfoItem(icon: Icons.email_outlined,
                        label: 'Email',
                        value: user.email.isNotEmpty ? user.email : '—'),
                    _InfoItem(icon: Icons.phone_outlined,
                        label: 'Phone', value: user.phone, isLast: true),
                  ]),

                  const SizedBox(height: 12),

                  _SectionHeader(title: 'Delivery Address',
                      icon: Icons.location_on_outlined),
                  _InfoCard(items: [
                    _InfoItem(icon: Icons.home_outlined,
                        label: 'Address',
                        value: user.address.isNotEmpty ? user.address : '—'),
                    _InfoItem(icon: Icons.location_city_outlined,
                        label: 'City',
                        value: user.city.isNotEmpty ? user.city : '—'),
                    _InfoItem(icon: Icons.pin_drop_outlined,
                        label: 'PIN Code',
                        value: user.pincode.isNotEmpty ? user.pincode : '—',
                        isLast: true),
                  ]),

                  const SizedBox(height: 12),

                  // ── Actions ──────────────────────────
                  _SectionHeader(title: 'Account',
                      icon: Icons.manage_accounts_outlined),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.bgCard,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                        boxShadow: [BoxShadow(
                          color: AppColors.shadow, blurRadius: 8,
                          offset: const Offset(0, 2))],
                      ),
                      child: Column(children: [
                        _ActionTile(
                          icon: Icons.edit_outlined,
                          iconBg: AppColors.bgAccent,
                          iconColor: AppColors.navy,
                          label: 'Edit Profile',
                          subtitle: 'Update your personal information',
                          onTap: () => _showEditSheet(context, ref, user),
                        ),
                        const Divider(height: 1, indent: 56),
                        _ActionTile(
                          icon: Icons.shield_outlined,
                          iconBg: const Color(0xFFEEF4FF),
                          iconColor: AppColors.info,
                          label: 'Privacy & Security',
                          subtitle: 'Manage your account security',
                          onTap: () {},
                        ),
                        const Divider(height: 1, indent: 56),
                        _ActionTile(
                          icon: Icons.logout_rounded,
                          iconBg: const Color(0xFFFFF0F0),
                          iconColor: AppColors.error,
                          label: 'Sign Out',
                          subtitle: 'Sign out of your account',
                          labelColor: AppColors.error,
                          isLast: true,
                          showChevron: false,
                          onTap: () => _confirmLogout(context, ref),
                        ),
                      ]),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Footer ───────────────────────────
                  Text('Lunar Jewellers v1.0.0',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(fontSize: 11)),
                  const SizedBox(height: 4),
                  Text('Pure. Trusted. Timeless.',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(fontSize: 10, fontStyle: FontStyle.italic)),
                  const SizedBox(height: 32),
                ]),
              ),
            ],
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation(AppColors.navy))),
        error: (e, _) => Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.error_outline, color: AppColors.error, size: 40),
            const SizedBox(height: 12),
            Text('Error loading profile',
              style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () async =>
                  ref.read(authNotifierProvider.notifier).signOut(),
              child: const Text('Sign Out')),
          ])),
      ),
    );
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await ref.read(authNotifierProvider.notifier).signOut();
            },
            child: const Text('Sign Out',
                style: TextStyle(color: AppColors.error))),
        ],
      ),
    );
  }

  void _showEditSheet(BuildContext context, WidgetRef ref, dynamic user) {
    final nameCtrl    = TextEditingController(text: user.name as String);
    final emailCtrl   = TextEditingController(text: user.email as String);
    final addressCtrl = TextEditingController(text: user.address as String);
    final cityCtrl    = TextEditingController(text: user.city as String);
    final pinCtrl     = TextEditingController(text: user.pincode as String);
    final formKey     = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bgCard,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
          left: 20, right: 20, top: 20),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(child: Container(width: 40, height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(color: AppColors.divider,
                    borderRadius: BorderRadius.circular(2)))),
              Row(children: [
                Text('Edit Profile',
                  style: Theme.of(context).textTheme.headlineMedium),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close, color: AppColors.textSecondary),
                  onPressed: () => Navigator.pop(ctx)),
              ]),
              const SizedBox(height: 16),
              _EditField(ctrl: nameCtrl, hint: 'Full Name',
                  icon: Icons.person_outline),
              _EditField(ctrl: emailCtrl, hint: 'Email',
                  icon: Icons.email_outlined),
              _EditField(ctrl: addressCtrl, hint: 'Delivery Address',
                  icon: Icons.home_outlined),
              _EditField(ctrl: cityCtrl, hint: 'City',
                  icon: Icons.location_city_outlined),
              _EditField(ctrl: pinCtrl, hint: 'PIN Code',
                  icon: Icons.pin_drop_outlined),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  final uid = FirebaseAuth.instance.currentUser?.uid
                      ?? user.uid as String;
                  await ref.read(authNotifierProvider.notifier)
                      .saveUserProfile(
                    uid:     uid,
                    name:    nameCtrl.text.trim(),
                    email:   emailCtrl.text.trim(),
                    phone:   user.phone as String,
                    address: addressCtrl.text.trim(),
                    city:    cityCtrl.text.trim(),
                    pincode: pinCtrl.text.trim(),
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('SAVE CHANGES'),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Supporting widgets ────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  const _SectionHeader({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
    child: Row(children: [
      Icon(icon, color: AppColors.navy, size: 16),
      const SizedBox(width: 6),
      Text(title,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(color: AppColors.navy,
            fontWeight: FontWeight.w700, fontSize: 12,
            letterSpacing: 0.5)),
    ]),
  );
}

class _InfoCard extends StatelessWidget {
  final List<Widget> items;
  const _InfoCard({required this.items});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Container(
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(
          color: AppColors.shadow, blurRadius: 8,
          offset: const Offset(0, 2))],
      ),
      child: Column(children: items),
    ),
  );
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isLast;
  const _InfoItem({
    required this.icon, required this.label,
    required this.value, this.isLast = false,
  });

  @override
  Widget build(BuildContext context) => Column(children: [
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(children: [
        Container(
          width: 34, height: 34,
          decoration: BoxDecoration(
            color: AppColors.bgAccent,
            borderRadius: BorderRadius.circular(9)),
          child: Icon(icon, color: AppColors.navy, size: 16),
        ),
        const SizedBox(width: 12),
        Text(label,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(fontSize: 12,
              color: AppColors.textSecondary)),
        const Spacer(),
        Flexible(
          child: Text(value,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontSize: 13),
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis)),
      ]),
    ),
    if (!isLast) const Divider(height: 1, indent: 62),
  ]);
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final String subtitle;
  final Color? labelColor;
  final bool isLast;
  final bool showChevron;
  final VoidCallback onTap;
  const _ActionTile({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.subtitle,
    required this.onTap,
    this.labelColor,
    this.isLast = false,
    this.showChevron = true,
  });

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(children: [
        Container(
          width: 38, height: 38,
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: iconColor, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(
                  color: labelColor ?? AppColors.textPrimary,
                  fontSize: 14)),
            Text(subtitle,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(fontSize: 11)),
          ],
        )),
        if (showChevron)
          const Icon(Icons.chevron_right,
              color: AppColors.textHint, size: 18),
      ]),
    ),
  );
}

class _EditField extends StatelessWidget {
  final TextEditingController ctrl;
  final String hint;
  final IconData icon;
  const _EditField({
    required this.ctrl, required this.hint, required this.icon});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: ctrl,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
          hintText: hint, prefixIcon: Icon(icon)),
      validator: (v) =>
          (v == null || v.trim().isEmpty) ? 'Required' : null,
    ),
  );
}
