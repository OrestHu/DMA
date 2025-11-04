import 'package:flutter/material.dart';
import 'package:my_project/core/navigation/app_router.dart';
import 'package:my_project/core/widgets/app_page_layout.dart';
import 'package:my_project/core/widgets/app_text_field.dart';
import 'package:my_project/core/widgets/padded_card.dart';
import 'package:my_project/core/widgets/primary_button.dart';
import 'package:my_project/features/auth/state/auth_controller.dart';
import 'package:provider/provider.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPageLayout(
      title: 'Create account',
      showBack: true,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Join Toilet Tracker',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Share ratings and keep track of favorite spots.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 32),
            const _RegisterForm(),
          ],
        ),
      ),
    );
  }
}

class _RegisterForm extends StatelessWidget {
  const _RegisterForm();

  @override
  Widget build(BuildContext context) {
    return const _RegisterFormBody();
  }
}

class _RegisterFormBody extends StatefulWidget {
  const _RegisterFormBody();

  @override
  State<_RegisterFormBody> createState() => _RegisterFormBodyState();
}

class _RegisterFormBodyState extends State<_RegisterFormBody> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final TextEditingController _confirmController;
  late final ValueNotifier<AutovalidateMode> _autovalidateMode;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _confirmController = TextEditingController();
    _autovalidateMode =
        ValueNotifier<AutovalidateMode>(AutovalidateMode.disabled);
  }

  @override
  void dispose() {
    _autovalidateMode.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthController>(
      builder: (context, controller, _) {
        final isProcessing = controller.state.status == AuthStatus.processing;
        final errorMessage = controller.state.errorMessage;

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
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Password',
                      controller: _passwordController,
                      obscureText: true,
                      validator: _validatePassword,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Confirm password',
                      controller: _confirmController,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      validator: _validateConfirmation,
                      onFieldSubmitted: (_) => _submit(controller),
                    ),
                    if (errorMessage != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        errorMessage,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label:
                          isProcessing ? 'Creating account...' : 'Sign up',
                      onPressed:
                          isProcessing ? null : () => _submit(controller),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: isProcessing
                          ? null
                          : () => Navigator.popAndPushNamed(
                                context,
                                AppRouter.login,
                              ),
                      child: const Text('Already have an account? Log in'),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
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
    final emailPattern =
        RegExp(r'^[\w-]+(\.[\w-]+)*@([\w-]+\.)+[a-zA-Z]{2,7}$');
    if (!emailPattern.hasMatch(value.trim().toLowerCase())) {
      return 'Enter a valid email';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    if (!RegExp(r'[A-Za-z]').hasMatch(value) ||
        !RegExp(r'\d').hasMatch(value)) {
      return 'Password must contain letters and numbers';
    }
    return null;
  }

  String? _validateConfirmation(String? value) {
    if (value == null || value.isEmpty) {
      return 'Confirm your password';
    }
    if (value != _passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  Future<void> _submit(AuthController controller) async {
    final form = _formKey.currentState;
    if (form == null) {
      return;
    }

    if (!form.validate()) {
      _autovalidateMode.value = AutovalidateMode.onUserInteraction;
      return;
    }

    FocusScope.of(context).unfocus();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final result = await controller.register(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!context.mounted) {
      return;
    }

    if (result.isSuccess) {
      await navigator.pushNamedAndRemoveUntil(
        AppRouter.home,
        (route) => false,
      );
    } else if (result.message != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(result.message!)),
        );
    }
  }
}
