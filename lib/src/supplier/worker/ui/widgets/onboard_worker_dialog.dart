import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ponte_glam/di/get_it_instance.dart';
import 'package:ponte_glam/l10n/app_localizations.dart';
import 'package:ponte_glam/src/supplier/worker/ui/cubit/worker_management_cubit.dart';
import 'package:ponte_glam/shared/widgets/modern_form_elements.dart';
import 'package:ponte_glam/config/theme/theme.dart';

final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

class OnboardWorkerDialog extends StatefulWidget {
  const OnboardWorkerDialog({super.key});

  @override
  State<OnboardWorkerDialog> createState() => _OnboardWorkerDialogState();
}

class _OnboardWorkerDialogState extends State<OnboardWorkerDialog> {
  bool _isAnonymous = false;
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final AppLocalizations _l10n = getIt<AppLocalizations>();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final email = (value ?? '').trim();
    if (email.isEmpty) return _l10n.inviteEmailRequired;
    if (!_emailPattern.hasMatch(email)) return _l10n.inviteEmailInvalid;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Agregar Trabajador', style: TextStyle(fontWeight: FontWeight.bold, color: primaryColorTheme)),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SwitchListTile(
                title: const Text('Trabajador Anónimo'),
                subtitle: const Text('No requiere vinculación de usuario'),
                value: _isAnonymous,
                onChanged: (val) => setState(() => _isAnonymous = val),
              ),
              const SizedBox(height: 16),
              if (_isAnonymous)
                ModernTextField(
                  controller: _nameController,
                  label: 'Nombre del Trabajador',
                  icon: Icons.person_outline,
                )
              else ...[
                ModernTextField(
                  controller: _emailController,
                  label: 'Correo Electrónico',
                  keyboardType: TextInputType.emailAddress,
                  icon: Icons.email_outlined,
                  validator: _validateEmail,
                ),
                const SizedBox(height: 8),
                Text(
                  _l10n.inviteEmailHelp,
                  style: const TextStyle(fontSize: 12, color: grayTextColorTheme),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar', style: TextStyle(color: grayTextColorTheme)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColorTheme,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          ),
          onPressed: _submit,
          child: const Text('Agregar', style: TextStyle(color: whiteColorTheme)),
        ),
      ],
    );
  }

  void _submit() {
    final String name = _nameController.text.trim();
    if (_isAnonymous && name.isEmpty) return;
    if (!_isAnonymous && !_formKey.currentState!.validate()) return;

    context.read<WorkerManagementCubit>().onboardWorker(
      isAnonymous: _isAnonymous,
      name: _isAnonymous ? name : null,
      email: _isAnonymous ? null : _emailController.text.trim(),
    );
    Navigator.pop(context);
  }
}
