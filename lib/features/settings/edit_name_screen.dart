import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers/user_provider.dart';
import '../auth/widgets/auth_form.dart';

class EditNameScreen extends ConsumerStatefulWidget {
  const EditNameScreen({super.key, this.currentName});

  final String? currentName;

  @override
  ConsumerState<EditNameScreen> createState() => _EditNameScreenState();
}

class _EditNameScreenState extends ConsumerState<EditNameScreen> {
  late final _name = TextEditingController(text: widget.currentName);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthForm(
      title: 'Change your name',
      fields: [NameField(_name)],
      submitLabel: 'Save',
      onSubmit: () => ref
          .read(userProvider.notifier)
          .updateProfile(displayName: _name.text.trim()),
      onDone: () => Navigator.of(context).pop(),
    );
  }
}
