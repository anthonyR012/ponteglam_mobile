import 'package:flutter/material.dart';
import 'package:ponte_glam/config/theme/theme.dart';
import 'package:ponte_glam/di/get_it_instance.dart';
import 'package:ponte_glam/l10n/app_localizations.dart';
import 'package:ponte_glam/shared/widgets/modern_form_elements.dart';

const int minCancelReasonLength = 5;
const int maxCancelReasonLength = 500;

Future<String?> showCancelReasonDialog(BuildContext context) {
  return showDialog<String>(
    context: context,
    builder: (_) => const _CancelReasonDialog(),
  );
}

class _CancelReasonDialog extends StatefulWidget {
  const _CancelReasonDialog();

  @override
  State<_CancelReasonDialog> createState() => _CancelReasonDialogState();
}

class _CancelReasonDialogState extends State<_CancelReasonDialog> {
  final TextEditingController _reasonController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final AppLocalizations _l10n = getIt<AppLocalizations>();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    final text = (value ?? '').trim();
    if (text.length < minCancelReasonLength) {
      return _l10n.cancelReasonTooShort(minCancelReasonLength);
    }
    if (text.length > maxCancelReasonLength) {
      return _l10n.cancelReasonTooLong(maxCancelReasonLength);
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, _reasonController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(_l10n.cancelReasonDialogTitle),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_l10n.cancelReasonDialogMessage),
            const SizedBox(height: 16),
            ModernTextField(
              controller: _reasonController,
              label: _l10n.cancelReasonLabel,
              maxLines: 3,
              validator: _validate,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(_l10n.cancelReasonBack,
              style: const TextStyle(color: grayTextColorTheme)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: cancelColorTheme),
          onPressed: _submit,
          child: Text(_l10n.cancelReasonConfirm,
              style: const TextStyle(color: whiteColorTheme)),
        ),
      ],
    );
  }
}
