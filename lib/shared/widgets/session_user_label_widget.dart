import 'package:flutter/material.dart';
import 'package:ponte_glam/config/constant/assets_constant.dart';
import 'package:ponte_glam/config/theme/theme.dart';
import 'package:ponte_glam/di/shared_imports.dart';

class SessionUserLabel extends StatelessWidget {
  const SessionUserLabel({super.key, required this.role});

  final SessionRole role;

  @override
  Widget build(BuildContext context) {
    final l10n = getIt<AppLocalizations>();
    final user = getIt<SettingBloc>().user;
    final name = (user?.fullName?.trim().isNotEmpty ?? false)
        ? user!.fullName!.trim()
        : (user?.email ?? '');
    final isSupplier = role != SessionRole.client;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            name.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              letterSpacing: 1.0,
              fontFamily: fontFamilyMontserrat,
              fontWeight: FontWeight.bold,
              color: whiteColorTheme,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: isSupplier ? whiteColorTheme : secondaryColorTheme,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: whiteColorTheme.withValues(alpha: 0.35),
              width: 0.5,
            ),
          ),
          child: Text(
            switch (role) {
              SessionRole.client => l10n.titleSessionClient,
              SessionRole.supplier => l10n.titleSessionSupplier,
              SessionRole.worker => l10n.titleSessionWorker,
            }
                .toUpperCase(),
            style: TextStyle(
              fontSize: 8,
              letterSpacing: 0.8,
              fontFamily: fontFamilyMontserrat,
              fontWeight: FontWeight.bold,
              color: isSupplier ? supplierColorTheme : whiteColorTheme,
            ),
          ),
        ),
      ],
    );
  }
}
