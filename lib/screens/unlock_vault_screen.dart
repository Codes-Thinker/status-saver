import 'dart:async';
import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/services/vault_services.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';
import 'package:watsapp_status_sever/widgets/forget_pin_header.dart';
import 'package:watsapp_status_sever/widgets/vault_header.dart';
import 'package:watsapp_status_sever/widgets/vault_indicator_pin.dart';
import 'package:watsapp_status_sever/widgets/vault_numeric_keyboard.dart';

class UnlockVaultScreen extends StatefulWidget {
  final VaultService vaultService;

  const UnlockVaultScreen({super.key, required this.vaultService});

  @override
  State<UnlockVaultScreen> createState() => _UnlockVaultScreenState();
}

class _UnlockVaultScreenState extends State<UnlockVaultScreen> {
  String _pin = '';
  String? _errorText;
  bool _verifying = false;
  int _lockoutSeconds = 0;
  Timer? _cooldownTimer;

  void _startLockoutTicker(int seconds) {
    _cooldownTimer?.cancel();
    setState(() => _lockoutSeconds = seconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_lockoutSeconds <= 1) {
        timer.cancel();
        setState(() {
          _lockoutSeconds = 0;
          _errorText = null;
        });
      } else {
        setState(() => _lockoutSeconds -= 1);
      }
    });
  }

  void _onDigit(String digit) {
    if (_verifying ||
        _lockoutSeconds > 0 ||
        _pin.length >= VaultService.pinLength) {
      return;
    }
    final nextPin = '$_pin$digit';
    setState(() {
      _errorText = null;
      _pin = nextPin;
    });

    if (nextPin.length == VaultService.pinLength) {
      _verify(nextPin);
    }
  }

  void _onBackspace() {
    if (_verifying || _pin.isEmpty) return;
    setState(() {
      _errorText = null;
      _pin = _pin.substring(0, _pin.length - 1);
    });
  }

  Future<void> _verify(String pinToCheck) async {
    setState(() => _verifying = true);
    final result = await widget.vaultService.verifyPin(pinToCheck);
    if (!mounted) return;

    if (result.isUnlocked) {
      Navigator.of(context).pop(true);
      return;
    }

    final lockoutSec = result.lockoutRemaining?.inSeconds ?? 0;
    if (lockoutSec > 0) {
      _startLockoutTicker(lockoutSec.clamp(1, 30));
    }

    setState(() {
      _verifying = false;
      _pin = '';
      _errorText = result.errorMessage ?? 'Incorrect PIN.';
    });
  }

  Future<void> _onForgotPin() async {
    if (_verifying) return;
    final resetDone = await showForgotPinResetDialog(
      context: context,
      vaultService: widget.vaultService,
    );
    if (!mounted || !resetDone) return;
    Navigator.of(context).pop(false);
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    final isLockedOut = _lockoutSeconds > 0;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppColors.scaffoldBg,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text(
          'Private Vault',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: r.sp(18),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: r.horizontalPadding),
          child: Column(
            children: [
              SizedBox(height: r.dp(18)),
              VaultHeader(
                title: 'Enter your PIN',
                subtitle: isLockedOut
                    ? 'Too many attempts. Wait ${_lockoutSeconds}s.'
                    : 'Enter your 4-digit PIN to unlock',
              ),
              SizedBox(height: r.dp(24)),
              VaultPinIndicator(
                length: VaultService.pinLength,
                filledCount: _pin.length,
                hasError: _errorText != null,
              ),
              SizedBox(
                height: r.dp(34),
                child: Center(
                  child: _verifying
                      ? SizedBox(
                          width: r.dp(20),
                          height: r.dp(20),
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primary,
                          ),
                        )
                      : _errorText != null
                      ? Text(
                          _errorText!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: const Color(0xFFDC2626),
                            fontSize: r.sp(12),
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      : null,
                ),
              ),
              const Spacer(),
              VaultNumericKeypad(
                enabled: !_verifying && !isLockedOut,
                onDigitPressed: _onDigit,
                onBackspacePressed: _onBackspace,
              ),
              TextButton(
                onPressed: _onForgotPin,
                child: Text(
                  'Forgot PIN?',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: r.sp(13),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              SizedBox(height: r.dp(8)),
            ],
          ),
        ),
      ),
    );
  }
}
