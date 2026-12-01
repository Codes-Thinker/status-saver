import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/services/vault_services.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';
import 'package:watsapp_status_sever/utils/responsive.dart';
import 'package:watsapp_status_sever/widgets/vault_header.dart';
import 'package:watsapp_status_sever/widgets/vault_indicator_pin.dart';
import 'package:watsapp_status_sever/widgets/vault_numeric_keyboard.dart';

class SetupPinScreen extends StatefulWidget {
  final VaultService vaultService;

  const SetupPinScreen({super.key, required this.vaultService});

  @override
  State<SetupPinScreen> createState() => _SetupPinScreenState();
}

class _SetupPinScreenState extends State<SetupPinScreen> {
  String? _firstPin;
  String _currentPin = '';
  String? _errorText;
  bool _saving = false;

  bool get _isConfirmStep => _firstPin != null;

  void _onDigit(String digit) {
    if (_saving || _currentPin.length >= VaultService.pinLength) return;
    final nextPin = '$_currentPin$digit';
    setState(() {
      _errorText = null;
      _currentPin = nextPin;
    });

    if (nextPin.length == VaultService.pinLength) {
      if (!_isConfirmStep) {
        _moveToConfirmStep(nextPin);
      } else {
        _confirmAndSavePin(nextPin);
      }
    }
  }

  void _onBackspace() {
    if (_saving || _currentPin.isEmpty) return;
    setState(() {
      _errorText = null;
      _currentPin = _currentPin.substring(0, _currentPin.length - 1);
    });
  }

  void _moveToConfirmStep(String enteredPin) {
    if (!VaultService.isValidFourDigitPin(enteredPin)) {
      setState(() {
        _errorText = 'Please enter a 4-digit PIN.';
        _currentPin = '';
      });
      return;
    }

    setState(() {
      _firstPin = enteredPin;
      _currentPin = '';
      _errorText = null;
    });
  }

  Future<void> _confirmAndSavePin(String confirmedPin) async {
    if (confirmedPin != _firstPin) {
      setState(() {
        _errorText = 'PINs do not match. Enter confirm PIN again.';
        _currentPin = '';
      });
      return;
    }

    setState(() {
      _saving = true;
      _errorText = null;
    });

    try {
      await widget.vaultService.savePin(confirmedPin);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _currentPin = '';
        _errorText = 'Could not save PIN. Please try again.';
      });
    }
  }

  Future<void> _handleBackPress() async {
    if (_saving) return;
    if (_isConfirmStep) {
      setState(() {
        _firstPin = null;
        _currentPin = '';
        _errorText = null;
      });
      return;
    }
    Navigator.of(context).pop(false);
  }

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);

    return PopScope(
      canPop: !_isConfirmStep && !_saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleBackPress();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        appBar: AppBar(
          backgroundColor: AppColors.scaffoldBg,
          elevation: 0,
          leading: IconButton(
            onPressed: _handleBackPress,
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          ),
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
                  title: _isConfirmStep
                      ? 'Confirm your PIN'
                      : 'Create your PIN',
                  subtitle: _isConfirmStep
                      ? 'Enter your 4-digit PIN again to save'
                      : 'Set a 4-digit PIN to protect your vault',
                ),
                SizedBox(height: r.dp(24)),
                VaultPinIndicator(
                  length: VaultService.pinLength,
                  filledCount: _currentPin.length,
                  hasError: _errorText != null,
                ),
                SizedBox(
                  height: r.dp(34),
                  child: Center(
                    child: _saving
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
                  enabled: !_saving,
                  onDigitPressed: _onDigit,
                  onBackspacePressed: _onBackspace,
                ),
                SizedBox(height: r.dp(24)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
