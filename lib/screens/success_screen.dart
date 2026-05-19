import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:aquameter_pro/theme/app_theme.dart';
import 'package:aquameter_pro/widgets/glass_card.dart';
import 'package:aquameter_pro/models/client_model.dart';
import 'package:aquameter_pro/screens/dashboard_screen.dart';

class SuccessScreen extends StatefulWidget {
  final ClientModel client;
  final double newReading;
  final double consumption;
  final double totalBill;
  final bool hasPhoto;

  const SuccessScreen({
    super.key,
    required this.client,
    required this.newReading,
    required this.consumption,
    required this.totalBill,
    required this.hasPhoto,
  });

  @override
  State<SuccessScreen> createState() => _SuccessScreenState();
}

class _SuccessScreenState extends State<SuccessScreen>
    with TickerProviderStateMixin {
  late AnimationController _rippleController;
  late AnimationController _checkController;

  @override
  void initState() {
    super.initState();
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _checkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
  }

  @override
  void dispose() {
    _rippleController.dispose();
    _checkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            _buildRipples(),
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
              child: Column(
                children: [
                  _buildCheckmarkSection(),
                  const SizedBox(height: 32),
                  _buildBillSummary(),
                  const SizedBox(height: 16),
                  _buildSmsStatus(),
                  const SizedBox(height: 16),
                  _buildSyncStatus(),
                  const SizedBox(height: 32),
                  _buildActionButtons(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRipples() {
    return Positioned(
      top: 60,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: Center(
          child: AnimatedBuilder(
            animation: _rippleController,
            builder: (_, __) {
              return Stack(
                alignment: Alignment.center,
                children: List.generate(4, (i) {
                  final progress =
                      (_rippleController.value + i * 0.25) % 1.0;
                  final size = 80.0 + progress * 220;
                  final opacity = (1 - progress) * 0.15;
                  return Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.success.withValues(alpha: opacity),
                        width: 2,
                      ),
                    ),
                  );
                }),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCheckmarkSection() {
    return Column(
      children: [
        const SizedBox(height: 40),
        // Animated checkmark circle
        ScaleTransition(
          scale: CurvedAnimation(
            parent: _checkController,
            curve: Curves.elasticOut,
          ),
          child: Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(
                colors: [AppColors.success, AppColors.successDark],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.success.withValues(alpha: 0.3),
                  blurRadius: 40,
                  spreadRadius: 6,
                ),
              ],
            ),
            child: const Icon(
              Icons.check_rounded,
              color: Colors.white,
              size: 60,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Bill Confirmed!',
          style: GoogleFonts.outfit(
            color: AppColors.textPrimary,
            fontSize: 32,
            fontWeight: FontWeight.w800,
          ),
        ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2),
        const SizedBox(height: 6),
        Text(
          'Reading submitted successfully',
          style: GoogleFonts.outfit(
            color: AppColors.textSecondary,
            fontSize: 16,
          ),
        ).animate().fadeIn(delay: 500.ms),
      ],
    );
  }

  Widget _buildBillSummary() {
    return GlassCard(
      borderColor: AppColors.success.withValues(alpha: 0.3),
      shadows: [
        BoxShadow(
          color: AppColors.success.withValues(alpha: 0.08),
          blurRadius: 20,
          spreadRadius: 0,
          offset: const Offset(0, 8),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.receipt_long_rounded,
                    color: AppColors.success, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                'Bill Summary',
                style: GoogleFonts.outfit(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: Colors.black.withValues(alpha: 0.08)),
          const SizedBox(height: 12),
          _summaryRow('Client', widget.client.name),
          _summaryRow('Account No.', widget.client.accountNumber),
          _summaryRow('Meter No.', widget.client.meterNumber),
          Divider(color: Colors.black.withValues(alpha: 0.08), height: 20),
          _summaryRow(
              'Previous Reading', '${widget.client.lastReading.toInt()} units'),
          _summaryRow('New Reading', '${widget.newReading.toInt()} units'),
          _summaryRow('Consumption',
              '${widget.consumption.toInt()} units', highlight: true),
          Divider(color: Colors.black.withValues(alpha: 0.08), height: 20),
          // Large total
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.successDark, AppColors.success],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppColors.success.withValues(alpha: 0.2),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Text(
                  'TOTAL AMOUNT DUE',
                  style: GoogleFonts.outfit(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                  ),
                ),
                const Spacer(),
                Text(
                  'KES ${widget.totalBill.toStringAsFixed(0)}',
                  style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          if (widget.hasPhoto) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.camera_alt_rounded,
                    color: AppColors.success, size: 14),
                const SizedBox(width: 6),
                Text(
                  'Meter photo attached',
                  style: GoogleFonts.outfit(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2);
  }

  Widget _summaryRow(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: GoogleFonts.outfit(
                  color: AppColors.textSecondary, fontSize: 13)),
          Text(
            value,
            style: GoogleFonts.outfit(
              color: highlight ? AppColors.primaryBlue : AppColors.textPrimary,
              fontSize: 13,
              fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmsStatus() {
    return GlassCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.sms_rounded,
                color: AppColors.primaryBlue, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SMS Notification Sent',
                  style: GoogleFonts.outfit(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Sent to ${widget.client.phone}',
                  style: GoogleFonts.outfit(
                    color: AppColors.primaryBlue,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_rounded,
                color: AppColors.success, size: 16),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 450.ms).slideX(begin: -0.1);
  }

  Widget _buildSyncStatus() {
    return GlassCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.cloud_done_rounded,
                color: AppColors.primaryBlue, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Synced to Cloud',
                  style: GoogleFonts.outfit(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                Text(
                  'Reading saved and backed up',
                  style: GoogleFonts.outfit(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const StatusBadge(
            label: 'Synced',
            color: AppColors.success,
            icon: Icons.check_circle_rounded,
          ),
        ],
      ),
    ).animate().fadeIn(delay: 500.ms).slideX(begin: 0.1);
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: AquaButton(
            label: 'Next Meter Nearby',
            icon: Icons.near_me_rounded,
            isLarge: true,
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const DashboardScreen()),
                (route) => false,
              );
            },
          ),
        ).animate().fadeIn(delay: 550.ms).slideY(begin: 0.2),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: GlassCard(
            onTap: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const DashboardScreen()),
                (route) => false,
              );
            },
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.home_rounded,
                    color: AppColors.textPrimary, size: 22),
                const SizedBox(width: 10),
                Text(
                  'Return to Dashboard',
                  style: GoogleFonts.outfit(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ).animate().fadeIn(delay: 620.ms).slideY(begin: 0.2),
      ],
    );
  }
}
