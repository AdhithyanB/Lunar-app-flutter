// lib/features/auth/screens/login_screen.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pinput/pinput.dart';
import '../providers/auth_provider.dart';
import '../../../core/theme/app_theme.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() =>
      _LoginScreenState();
}

class _LoginScreenState
    extends ConsumerState<LoginScreen> {
  final _phoneFormKey = GlobalKey<FormState>();
  final _phoneCtrl    = TextEditingController();
  final _otpCtrl      = TextEditingController();

  String _countryCode = '+91';
  String _phoneNumber = '';
  bool   _otpSent     = false;
  int    _seconds     = 60;
  Timer? _timer;

  // ── KEY FIX: listen for verificationId from initState ────────────────────
  // Firebase's codeSent fires async AFTER the await returns.
  // We must watch the provider state, not check it immediately after await.
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.listenManual<AuthState>(
        authNotifierProvider,
        (previous, next) {
          if (!mounted) return;
          // verificationId just got set → switch to OTP screen
          if (previous?.verificationId == null &&
              next.verificationId != null &&
              !_otpSent) {
            setState(() => _otpSent = true);
            _startTimer();
          }
          // Show error if any
          if (next.error != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(next.error!),
                backgroundColor: AppColors.error,
                behavior: SnackBarBehavior.floating,
              ),
            );
            ref
                .read(authNotifierProvider.notifier)
                .clearError();
          }
        },
        fireImmediately: false,
      );
    });
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    _timer?.cancel();
    super.dispose();
  }

  // ── Timer counts down properly ────────────────────────────────────────────
  void _startTimer() {
    _timer?.cancel();
    setState(() => _seconds = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() {
        if (_seconds > 0) {
          _seconds--;
        } else {
          t.cancel();
        }
      });
    });
  }

  // ── Send OTP — just fires, listener above handles the state change ────────
  void _sendOtp() {
    if (!_phoneFormKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    _phoneNumber = '$_countryCode${_phoneCtrl.text.trim()}';
    // No await — listener in initState detects verificationId being set
    ref
        .read(authNotifierProvider.notifier)
        .sendOtp(_phoneNumber);
  }

  // ── Resend OTP ────────────────────────────────────────────────────────────
  void _resendOtp() {
    _otpCtrl.clear();
    // Reset verificationId so listener fires again
    setState(() {
      _otpSent = false;
      _seconds = 60;
    });
    _timer?.cancel();
    Future.microtask(() {
      ref
          .read(authNotifierProvider.notifier)
          .sendOtp(_phoneNumber);
    });
  }

  // ── Verify OTP ────────────────────────────────────────────────────────────
  Future<void> _verifyOtp() async {
    final otp = _otpCtrl.text.trim();
    if (otp.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter the 6-digit OTP'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final uid = await ref
        .read(authNotifierProvider.notifier)
        .verifyOtp(otp);

    if (!mounted || uid == null) return;

    final exists = await ref
        .read(authNotifierProvider.notifier)
        .profileExists(uid);

    if (!mounted) return;

    if (exists) {
      context.go('/home');
    } else {
      context.go('/register', extra: {
        'uid':   uid,
        'phone': _phoneNumber,
      });
    }
  }

  // ── Change phone — reset everything ──────────────────────────────────────
  void _changePhone() {
    _timer?.cancel();
    _otpCtrl.clear();
    setState(() {
      _otpSent     = false;
      _seconds     = 60;
      _phoneNumber = '';
    });
    // Reset provider state so listener can fire again next time
    ref.read(authNotifierProvider.notifier).clearError();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);

    return Scaffold(
      backgroundColor: AppColors.navyDark,
      body: Stack(
        children: [
          // ── Background decorative circles ──────────
          Positioned(
            top: -60, right: -60,
            child: Container(
              width: 200, height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.navy.withValues(alpha: 0.8),
              ),
            ),
          ),
          Positioned(
            bottom: -80, left: -60,
            child: Container(
              width: 240, height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.navyLight
                    .withValues(alpha: 0.5),
              ),
            ),
          ),

          // ── Main content ───────────────────────────
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                  horizontal: 24),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 40),

                  // ── Logo & brand ─────────────────
                  Center(
                    child: Column(children: [
                      Container(
                        width: 86,
                        height: 86,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.navyLight,
                          border: Border.all(
                              color: AppColors.gold,
                              width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.gold
                                  .withValues(alpha: 0.25),
                              blurRadius: 20,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: const Icon(
                            Icons.diamond_outlined,
                            color: AppColors.gold,
                            size: 38),
                      ),
                      const SizedBox(height: 16),
                      ShaderMask(
                        shaderCallback: (b) =>
                            const LinearGradient(
                          colors: [
                            AppColors.goldLight,
                            AppColors.gold,
                          ],
                        ).createShader(b),
                        child: const Text(
                          'LUNAR JEWELLERS',
                          style: TextStyle(
                            fontSize: 14,
                            letterSpacing: 4,
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Cinzel',
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _otpSent
                            ? 'Enter the OTP sent to your phone'
                            : 'Sign in to continue',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textOnDark
                              .withValues(alpha: 0.6),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ]),
                  ),

                  const SizedBox(height: 36),

                  // ── White card ───────────────────
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius:
                          BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black
                              .withValues(alpha: 0.15),
                          blurRadius: 30,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [

                        // ══════════════════════════
                        // STEP 1 — Phone input
                        // ══════════════════════════
                        if (!_otpSent) ...[
                          Text(
                            'Mobile Number',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontSize: 13,
                                  color: AppColors
                                      .textSecondary,
                                ),
                          ),
                          const SizedBox(height: 10),
                          Form(
                            key: _phoneFormKey,
                            child: Column(children: [
                              Row(children: [
                                // Country code picker
                                Container(
                                  height: 54,
                                  padding: const EdgeInsets
                                      .symmetric(
                                      horizontal: 10),
                                  decoration: BoxDecoration(
                                    color: AppColors.bgInput,
                                    borderRadius:
                                        BorderRadius
                                            .circular(14),
                                    border: Border.all(
                                        color:
                                            AppColors.border),
                                  ),
                                  child:
                                      DropdownButtonHideUnderline(
                                    child:
                                        DropdownButton<String>(
                                      value: _countryCode,
                                      dropdownColor:
                                          AppColors.bgCard,
                                      style: const TextStyle(
                                        color: AppColors
                                            .textPrimary,
                                        fontSize: 14,
                                        fontWeight:
                                            FontWeight.w600,
                                      ),
                                      items: [
                                        '+91',
                                        '+971',
                                        '+1',
                                        '+44',
                                        '+65'
                                      ]
                                          .map((c) =>
                                              DropdownMenuItem(
                                                  value: c,
                                                  child: Text(
                                                      c)))
                                          .toList(),
                                      onChanged: (v) =>
                                          setState(() =>
                                              _countryCode =
                                                  v!),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                // Phone field
                                Expanded(
                                  child: TextFormField(
                                    controller: _phoneCtrl,
                                    keyboardType:
                                        TextInputType.phone,
                                    inputFormatters: [
                                      FilteringTextInputFormatter
                                          .digitsOnly,
                                      LengthLimitingTextInputFormatter(
                                          10),
                                    ],
                                    style: const TextStyle(
                                      color: AppColors
                                          .textPrimary,
                                      fontSize: 16,
                                      letterSpacing: 2,
                                      fontWeight:
                                          FontWeight.w500,
                                    ),
                                    decoration:
                                        const InputDecoration(
                                      hintText: '9876543210',
                                      prefixIcon: Icon(
                                          Icons.phone_outlined),
                                    ),
                                    validator: (v) {
                                      if (v == null ||
                                          v.isEmpty) {
                                        return 'Enter phone number';
                                      }
                                      if (v.length < 10) {
                                        return 'Enter 10-digit number';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ]),
                              const SizedBox(height: 8),
                              Align(
                                alignment:
                                    Alignment.centerLeft,
                                child: Text(
                                  'An OTP will be sent to this number',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall,
                                ),
                              ),
                              const SizedBox(height: 20),
                              ElevatedButton(
                                onPressed: authState
                                        .isLoading
                                    ? null
                                    : _sendOtp,
                                child: authState.isLoading
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child:
                                            CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation(
                                                  Colors.white),
                                        ),
                                      )
                                    : const Text('SEND OTP'),
                              ),
                            ]),
                          ),
                        ],

                        // ══════════════════════════
                        // STEP 2 — OTP input
                        // ══════════════════════════
                        if (_otpSent) ...[

                          // Phone + change button
                          Row(children: [
                            const Icon(
                                Icons.phone_outlined,
                                color: AppColors.navy,
                                size: 16),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _phoneNumber,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      color: AppColors.navy,
                                      fontWeight:
                                          FontWeight.w600,
                                    ),
                                overflow:
                                    TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: _changePhone,
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5),
                                decoration: BoxDecoration(
                                  color: AppColors.bgAccent,
                                  borderRadius:
                                      BorderRadius.circular(
                                          8),
                                  border: Border.all(
                                      color:
                                          AppColors.border),
                                ),
                                child: Text(
                                  'Change',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: AppColors.navy,
                                        fontWeight:
                                            FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                ),
                              ),
                            ),
                          ]),

                          const SizedBox(height: 24),

                          Text(
                            'Enter 6-digit OTP',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontSize: 13,
                                  color:
                                      AppColors.textSecondary,
                                ),
                          ),
                          const SizedBox(height: 14),

                          // OTP boxes
                          Center(
                            child: Pinput(
                              length: 6,
                              controller: _otpCtrl,
                              autofocus: true,
                              defaultPinTheme: PinTheme(
                                width: 48,
                                height: 54,
                                textStyle: const TextStyle(
                                  fontSize: 20,
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.bgInput,
                                  borderRadius:
                                      BorderRadius.circular(
                                          12),
                                  border: Border.all(
                                      color: AppColors.border),
                                ),
                              ),
                              focusedPinTheme: PinTheme(
                                width: 48,
                                height: 54,
                                textStyle: const TextStyle(
                                  fontSize: 20,
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.bgAccent,
                                  borderRadius:
                                      BorderRadius.circular(
                                          12),
                                  border: Border.all(
                                      color: AppColors.navy,
                                      width: 2),
                                ),
                              ),
                              submittedPinTheme: PinTheme(
                                width: 48,
                                height: 54,
                                textStyle: const TextStyle(
                                  fontSize: 20,
                                  color: AppColors.navy,
                                  fontWeight: FontWeight.w700,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.bgAccent,
                                  borderRadius:
                                      BorderRadius.circular(
                                          12),
                                  border: Border.all(
                                      color:
                                          AppColors.navyLight),
                                ),
                              ),
                              onCompleted: (_) => _verifyOtp(),
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Resend timer
                          Center(
                            child: _seconds > 0
                                ? RichText(
                                    text: TextSpan(
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                      children: [
                                        const TextSpan(
                                            text:
                                                'Resend OTP in '),
                                        TextSpan(
                                          text: '${_seconds}s',
                                          style: const TextStyle(
                                            color:
                                                AppColors.navy,
                                            fontWeight:
                                                FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : GestureDetector(
                                    onTap: authState.isLoading
                                        ? null
                                        : _resendOtp,
                                    child: Text(
                                      'Resend OTP',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color:
                                                AppColors.navy,
                                            fontWeight:
                                                FontWeight.w700,
                                          ),
                                    ),
                                  ),
                          ),

                          const SizedBox(height: 20),

                          // Verify button
                          ElevatedButton(
                            onPressed: authState.isLoading
                                ? null
                                : _verifyOtp,
                            child: authState.isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child:
                                        CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor:
                                          AlwaysStoppedAnimation(
                                              Colors.white),
                                    ),
                                  )
                                : const Text(
                                    'VERIFY & CONTINUE'),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // ── Footer ───────────────────────
                  Row(children: [
                    const Expanded(
                        child: Divider(
                            color: Colors.white12)),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12),
                      child: Text(
                        'LUNAR JEWELLERS',
                        style: TextStyle(
                          fontSize: 9,
                          letterSpacing: 3,
                          color: AppColors.textOnDark
                              .withValues(alpha: 0.3),
                          fontFamily: 'Cinzel',
                        ),
                      ),
                    ),
                    const Expanded(
                        child: Divider(
                            color: Colors.white12)),
                  ]),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
