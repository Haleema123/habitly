import 'package:habitly/core/constants/app_colors.dart';
import 'package:habitly/core/widgets/my_text_field_widget.dart';
import 'package:material_ui/material_ui.dart';

/// Pops with the typed password, or null if cancelled.
class DeleteAccountDialog extends StatefulWidget {
  const DeleteAccountDialog({super.key});

  @override
  State<DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<DeleteAccountDialog> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _confirm() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: const Text('Delete your account?'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'This permanently deletes your account and all your habits. '
              'It cannot be undone.\n\nEnter your password to confirm.',
            ),
            const SizedBox(height: 16),
            MyTextField(
              hint: 'Your password',
              isFloating: false,
              isObSecure: true,
              haveLabel: false,
              marginBottom: 0,
              controller: _controller,
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Enter your password' : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _confirm,
          child: const Text(
            'Delete forever',
            style: TextStyle(color: Color(0xFFF2A6A0)),
          ),
        ),
      ],
    );
  }
}