part of '../profile_page.dart';

class _ProfileEditorCard extends StatefulWidget {
  const _ProfileEditorCard({
    required this.controller,
    required this.authState,
    required this.profile,
  });

  final AuthController controller;
  final AuthState authState;
  final UserProfile profile;

  @override
  State<_ProfileEditorCard> createState() => _ProfileEditorCardState();
}

class _ProfileEditorCardState extends State<_ProfileEditorCard> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final ValueNotifier<AutovalidateMode> _autovalidateMode;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.name);
    _emailController = TextEditingController(text: widget.profile.email);
    _autovalidateMode = ValueNotifier<AutovalidateMode>(
      AutovalidateMode.disabled,
    );
  }

  @override
  void didUpdateWidget(covariant _ProfileEditorCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.profile.name != widget.profile.name) {
      _nameController.text = widget.profile.name;
    }
    if (oldWidget.profile.email != widget.profile.email) {
      _emailController.text = widget.profile.email;
    }
  }

  @override
  void dispose() {
    _autovalidateMode.dispose();
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isProcessing = widget.authState.status == AuthStatus.processing;

    return PaddedCard(
      child: ValueListenableBuilder<AutovalidateMode>(
        valueListenable: _autovalidateMode,
        builder: (context, mode, _) {
          return Form(
            key: _formKey,
            autovalidateMode: mode,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Update your info',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Name',
                  controller: _nameController,
                  validator: _validateName,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Email',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: _validateEmail,
                ),
                if (widget.authState.errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    widget.authState.errorMessage!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                PrimaryButton(
                  label: isProcessing ? 'Saving...' : 'Save profile',
                  onPressed: isProcessing ? null : _submit,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }
    if (RegExp(r'[0-9]').hasMatch(value)) {
      return 'Name cannot contain digits';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    final emailPattern = RegExp(
      r'^[\w-]+(\.[\w-]+)*@([\w-]+\.)+[a-zA-Z]{2,7}$',
    );
    if (!emailPattern.hasMatch(value.trim().toLowerCase())) {
      return 'Enter a valid email';
    }
    return null;
  }

  Future<void> _submit() async {
    final form = _formKey.currentState;
    if (form == null) {
      return;
    }

    if (!form.validate()) {
      _autovalidateMode.value = AutovalidateMode.onUserInteraction;
      return;
    }

    final result = await widget.controller.updateUser(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
    );

    if (!mounted) {
      return;
    }

    if (result.isSuccess) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Profile updated.')));
    } else if (result.message != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(result.message!)));
    }
  }
}
