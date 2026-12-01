import 'package:flutter/material.dart';
import 'package:watsapp_status_sever/services/vault_services.dart';
import 'package:watsapp_status_sever/utils/app_colors.dart';

Future<bool> showForgotPinResetDialog({
  required BuildContext context,
  required VaultService vaultService,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.surfaceCard,
      title: const Text(
        'Forgot PIN?',
        style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
      ),
      content: const Text(
        'Resetting the PIN removes the current PIN so you can create a new 4-digit PIN locally. Uninstalling or clearing app data may also remove local vault items.',
        style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text(
            'Cancel',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text(
            'Reset PIN',
            style: TextStyle(
              color: Color(0xFFDC2626),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );

  if (confirmed != true) return false;
  await vaultService.resetPin();
  return true;
}