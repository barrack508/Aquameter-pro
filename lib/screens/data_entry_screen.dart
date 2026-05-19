import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:aquameter_pro/theme/app_theme.dart';
import 'package:aquameter_pro/widgets/glass_card.dart';
import 'package:aquameter_pro/models/client_model.dart';
import 'package:aquameter_pro/screens/success_screen.dart';

class DataEntryScreen extends StatefulWidget {
  final ClientModel client;

  const DataEntryScreen({super.key, required this.client});

  @override
  State<DataEntryScreen> createState() => _DataEntryScreenState();
}

class _DataEntryScreenState extends State<DataEntryScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _readingController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  double? _newReading;
  bool _hasPhoto = false;
  bool _hasError = false;
  String _errorMessage = '';

  static const double ratePerUnit = 100.0;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );
    _readingController.addListener(_onReadingChanged);

    // Auto-focus keyboard
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_focusNode);
    });
  }

  @override
  void dispose() {
    _readingController.dispose();
    _focusNode.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  void _onReadingChanged() {
    final text = _readingController.text;
    if (text.isEmpty) {
      setState(() {
        _newReading = null;
        _hasError = false;
        _errorMessage = '';
      });
      return;
    }

    final val = double.tryParse(text);
    if (val == null) {
      setState(() {
        _newReading = null;
        _hasError = true;
        _errorMessage = 'Enter a valid number';
      });
      return;
    }

    setState(() {
      _newReading = val;
      if (val <= widget.client.lastReading) {
        _hasError = true;
        _errorMessage =
            'New reading must be greater than ${widget.client.lastReading.toInt()}';
      } else {
        _hasError = false;
        _errorMessage = '';
      }
    });
  }

  double get _consumption =>
      (_newReading != null && _newReading! > widget.client.lastReading)
          ? _newReading! - widget.client.lastReading
          : 0;

  double get _totalBill => _consumption * ratePerUnit;

  bool get _isValid =>
      _newReading != null && _newReading! > widget.client.lastReading;

  void _onConfirm() {
    if (!_isValid) {
      HapticFeedback.heavyImpact();
      _shakeController.reset();
      _shakeController.forward();
      return;
    }

    HapticFeedback.lightImpact();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SuccessScreen(
          client: widget.client,
          newReading: _newReading!,
          consumption: _consumption,
          totalBill: _totalBill,
          hasPhoto: _hasPhoto,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          color: _hasError && _readingController.text.isNotEmpty
              ? const Color(0xFFFFF2F2)
              : AppColors.background,
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  child: Column(
                    children: [
                      const SizedBox(height: 16),
                      _buildClientSummaryBar(),
                      const SizedBox(height: 20),
                      _buildStep1InputField(),
                      const SizedBox(height: 16),
                      if (_readingController.text.isNotEmpty)
                        _buildStep2Calculation(),
                      const SizedBox(height: 16),
                      _buildStep3Photo(),
                      const SizedBox(height: 28),
                      _buildStep4ConfirmButton(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 20, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const GlassCard(
              padding: EdgeInsets.all(10),
              child: Icon(Icons.arrow_back_ios_new_rounded,
                  color: AppColors.textPrimary, size: 20),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Enter Reading',
                    style: GoogleFonts.outfit(
                        color: AppColors.textSecondary, fontSize: 13)),
                Text(widget.client.name,
                    style: GoogleFonts.outfit(
                        color: AppColors.textPrimary,
                        fontSize: 19,
                        fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          // Step indicator
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _stepDot(true),
                _stepDot(_isValid),
                _stepDot(_hasPhoto),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: -0.1);
  }

  Widget _stepDot(bool active) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 8,
      height: 8,
      margin: const EdgeInsets.symmetric(horizontal: 3),
      decoration: BoxDecoration(
        color: active ? AppColors.primaryBlue : Colors.black12,
        shape: BoxShape.circle,
        boxShadow: active
            ? [
                BoxShadow(
                  color: AppColors.primaryBlue.withValues(alpha: 0.3),
                  blurRadius: 6,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
    );
  }

  Widget _buildClientSummaryBar() {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          const Icon(Icons.speed_rounded, color: AppColors.primaryBlue, size: 18),
          const SizedBox(width: 10),
          Text('Previous Reading: ',
              style:
                  GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 14)),
          Text(
            '${widget.client.lastReading.toInt()} units',
            style: GoogleFonts.outfit(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
          const Spacer(),
          Text('Meter: ',
              style:
                  GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 12)),
          Text(
            widget.client.meterNumber,
            style: GoogleFonts.outfit(
              color: AppColors.primaryBlue,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms);
  }

  Widget _buildStep1InputField() {
    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) {
        final shakeOffset = sin(_shakeAnimation.value * pi * 6) * 10;
        return Transform.translate(
          offset: Offset(shakeOffset, 0),
          child: child,
        );
      },
      child: GlassCard(
        borderColor: _hasError && _readingController.text.isNotEmpty
            ? AppColors.error.withValues(alpha: 0.6)
            : _isValid
                ? AppColors.success.withValues(alpha: 0.5)
                : AppColors.primaryBlue.withValues(alpha: 0.1),
        shadows: [
          BoxShadow(
            color: _hasError && _readingController.text.isNotEmpty
                ? AppColors.error.withValues(alpha: 0.1)
                : _isValid
                    ? AppColors.success.withValues(alpha: 0.08)
                    : Colors.black.withValues(alpha: 0.04),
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
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'STEP 1',
                    style: GoogleFonts.outfit(
                      color: AppColors.primaryBlue,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Enter New Meter Reading',
                  style: GoogleFonts.outfit(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _readingController,
              focusNode: _focusNode,
              keyboardType: TextInputType.number,
              cursorColor: AppColors.primaryBlue,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))
              ],
              style: GoogleFonts.outfit(
                color: AppColors.textPrimary,
                fontSize: 42,
                fontWeight: FontWeight.w800,
              ),
              decoration: InputDecoration(
                hintText: '0',
                hintStyle: GoogleFonts.outfit(
                  color: AppColors.textDim,
                  fontSize: 42,
                  fontWeight: FontWeight.w800,
                ),
                suffixText: 'units',
                suffixStyle: GoogleFonts.outfit(
                  color: AppColors.primaryBlue,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
                border: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.zero,
              ),
            ),
            // Error / success message
            if (_readingController.text.isNotEmpty) ...[
              const SizedBox(height: 10),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: _hasError
                    ? Row(
                        key: const ValueKey('error'),
                        children: [
                          const Icon(Icons.warning_rounded,
                              color: AppColors.error, size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorMessage,
                              style: GoogleFonts.outfit(
                                color: AppColors.error,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      )
                    : Row(
                        key: const ValueKey('ok'),
                        children: [
                          const Icon(Icons.check_circle_rounded,
                              color: AppColors.success, size: 16),
                          const SizedBox(width: 8),
                          Text(
                            'Valid reading ✓',
                            style: GoogleFonts.outfit(
                              color: AppColors.success,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ],
        ),
      ).animate().fadeIn(delay: 150.ms),
    );
  }

  Widget _buildStep2Calculation() {
    return GlassCard(
      borderColor: _isValid
          ? AppColors.success.withValues(alpha: 0.4)
          : Colors.black.withValues(alpha: 0.06),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'STEP 2',
                  style: GoogleFonts.outfit(
                    color: AppColors.success,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Real-Time Bill Calculation',
                style: GoogleFonts.outfit(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _calcRow(
            'New Reading',
            '${_newReading?.toInt() ?? 0} units',
            AppColors.textPrimary,
          ),
          _calcRow(
            'Previous Reading',
            '${widget.client.lastReading.toInt()} units',
            AppColors.textSecondary,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Divider(color: Colors.black.withValues(alpha: 0.08)),
          ),
          _calcRow(
            'Consumption',
            '${_consumption.toInt()} units',
            AppColors.primaryBlue,
            isBold: true,
          ),
          _calcRow(
            'Rate',
            'KES 100 per unit',
            AppColors.textSecondary,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Divider(color: Colors.black.withValues(alpha: 0.08)),
          ),
          // Total Bill
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: AppColors.headerGradient,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryBlue.withValues(alpha: 0.2),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Text(
                  'TOTAL BILL',
                  style: GoogleFonts.outfit(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
                const Spacer(),
                Text(
                  'KES ${_totalBill.toStringAsFixed(0)}',
                  style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1);
  }

  Widget _calcRow(String label, String value, Color color,
      {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style:
                  GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 14)),
          Text(value,
              style: GoogleFonts.outfit(
                color: color,
                fontSize: 14,
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
              )),
        ],
      ),
    );
  }

  Widget _buildStep3Photo() {
    return GlassCard(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _hasPhoto = !_hasPhoto);
      },
      borderColor: _hasPhoto
          ? AppColors.success.withValues(alpha: 0.4)
          : Colors.black.withValues(alpha: 0.06),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'STEP 3',
              style: GoogleFonts.outfit(
                color: AppColors.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _hasPhoto ? 'Photo Captured ✓' : 'Capture Meter Photo',
                  style: GoogleFonts.outfit(
                    color: _hasPhoto ? AppColors.success : AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                Text(
                  'Optional — tap to take proof photo',
                  style: GoogleFonts.outfit(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _hasPhoto
                  ? AppColors.success.withValues(alpha: 0.25)
                  : AppColors.primaryBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _hasPhoto ? Icons.check_circle_rounded : Icons.camera_alt_rounded,
              color: _hasPhoto ? AppColors.success : AppColors.primaryBlue,
              size: 24,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildStep4ConfirmButton() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: SizedBox(
        width: double.infinity,
        key: ValueKey(_isValid),
        child: GestureDetector(
          onTap: _onConfirm,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(vertical: 22),
            decoration: BoxDecoration(
              gradient: _isValid
                  ? const LinearGradient(
                      colors: [AppColors.successDark, AppColors.success],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    )
                  : null,
              color: _isValid
                  ? null
                  : Colors.black.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: _isValid
                    ? AppColors.success.withValues(alpha: 0.4)
                    : Colors.black.withValues(alpha: 0.05),
              ),
              boxShadow: _isValid
                  ? [
                      BoxShadow(
                        color: AppColors.success.withValues(alpha: 0.4),
                        blurRadius: 24,
                        spreadRadius: 2,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : [],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _isValid ? Icons.check_circle_rounded : Icons.lock_rounded,
                  color: _isValid ? Colors.white : Colors.black38,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  _isValid
                      ? 'Confirm & Bill Client'
                      : 'Enter Valid Reading First',
                  style: GoogleFonts.outfit(
                    color: _isValid ? Colors.white : Colors.black38,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2);
  }
}
