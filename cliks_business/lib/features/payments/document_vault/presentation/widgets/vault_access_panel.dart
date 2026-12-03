import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../../core/theme/app_colors.dart';
import 'vault_theme.dart';

/// UI-only **Vault Privacy & Access** panel for demonstrating session lock/unlock
/// and future security integration points without claiming real encryption or saving credentials.
class VaultAccessPanel extends StatelessWidget {
  final bool isVaultLocked;
  final int autoLockMinutes;
  final bool biometricPreference;
  final VoidCallback onToggleLock;
  final ValueChanged<int> onAutoLockChanged;
  final ValueChanged<bool> onBiometricChanged;

  const VaultAccessPanel({
    super.key,
    required this.isVaultLocked,
    required this.autoLockMinutes,
    required this.biometricPreference,
    required this.onToggleLock,
    required this.onAutoLockChanged,
    required this.onBiometricChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: VaultTheme.cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 10,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color:
                          (isVaultLocked
                                  ? const Color(0xFFD97706)
                                  : AppColors.primaryGreen)
                              .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      isVaultLocked ? LucideIcons.lock : LucideIcons.unlock,
                      size: 18,
                      color: isVaultLocked
                          ? const Color(0xFFD97706)
                          : AppColors.primaryGreen,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Vault Privacy & Access',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: VaultTheme.textPrimary(context),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Your Personal Document Vault · ${isVaultLocked ? 'Session Locked' : 'Session Unlocked'}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isVaultLocked
                              ? const Color(0xFFB45309)
                              : AppColors.primaryGreen,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: onToggleLock,
                icon: Icon(
                  isVaultLocked ? LucideIcons.unlock : LucideIcons.lock,
                  size: 15,
                ),
                label: Text(isVaultLocked ? 'Unlock Vault' : 'Lock Vault'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isVaultLocked
                      ? AppColors.primaryGreen
                      : AppColors.darkText,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Future security integration preference placeholders (in-memory UI preview only)
          Wrap(
            spacing: 12,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 180, maxWidth: 230),
                child: DropdownButtonFormField<int>(
                  initialValue: autoLockMinutes,
                  isDense: true,
                  decoration: InputDecoration(
                    labelText: 'Auto-Lock Timer (Preview)',
                    isDense: true,
                    filled: true,
                    fillColor: VaultTheme.subtleBg(context),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: VaultTheme.borderColor(context),
                      ),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: 5, child: Text('5 minutes')),
                    DropdownMenuItem(value: 10, child: Text('10 minutes')),
                    DropdownMenuItem(value: 15, child: Text('15 minutes')),
                    DropdownMenuItem(value: 30, child: Text('30 minutes')),
                  ],
                  onChanged: (v) {
                    if (v != null) onAutoLockChanged(v);
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: VaultTheme.subtleBg(context),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: VaultTheme.borderColor(context)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      LucideIcons.fingerprint,
                      size: 15,
                      color: VaultTheme.textSecondary(context),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Biometric Access Preference (Preview Only)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Switch(
                      value: biometricPreference,
                      activeThumbColor: AppColors.primaryGreen,
                      onChanged: onBiometricChanged,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFFDE68A)),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(LucideIcons.info, size: 15, color: Color(0xFF92400E)),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Security preview only. Authentication, encryption, and protected document storage are not enabled in this version.',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF92400E),
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Displayed instead of the document collection when [isVaultLocked] is true.
class LockedVaultScreenPanel extends StatelessWidget {
  final VoidCallback onUnlock;

  const LockedVaultScreenPanel({super.key, required this.onUnlock});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      decoration: VaultTheme.cardDecoration(context),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: AppColors.primaryGreen.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              LucideIcons.lock,
              size: 28,
              color: AppColors.primaryGreen,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Your Personal Document Vault is Locked',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: VaultTheme.textPrimary(context),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Security preview only. Authentication, encryption, and protected document storage are not enabled in this version.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: VaultTheme.textSecondary(context),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: onUnlock,
            icon: const Icon(LucideIcons.unlock, size: 16),
            label: const Text('Unlock Vault'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
