import 'package:flutter/material.dart';
import 'package:my_project/core/connectivity_controller.dart';
import 'package:my_project/core/navigation/app_router.dart';
import 'package:my_project/core/widgets/app_page_layout.dart';
import 'package:my_project/core/widgets/app_text_field.dart';
import 'package:my_project/core/widgets/padded_card.dart';
import 'package:my_project/core/widgets/primary_button.dart';
import 'package:my_project/features/auth/state/auth_controller.dart';
import 'package:provider/provider.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPageLayout(
      title: 'Toilet Tracker',
      trailingAction: TextButton(
        onPressed: () => Navigator.pushNamed(context, AppRouter.register),
        child: const Text('Sign up'),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Welcome back',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Find a nearby restroom any time.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 32),
          const _LoginForm(),
        ],
      ),
    );
  }
}

class _LoginForm extends StatelessWidget {
  const _LoginForm();

  @override
  Widget build(BuildContext context) {
    return const _LoginFormBody();
  }
}

class _LoginFormBody extends StatefulWidget {
  const _LoginFormBody();

  @override
  State<_LoginFormBody> createState() => _LoginFormBodyState();
}

class _LoginFormBodyState extends State<_LoginFormBody> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final ValueNotifier<AutovalidateMode> _autovalidateMode;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _autovalidateMode =
        ValueNotifier<AutovalidateMode>(AutovalidateMode.disabled);
  }

  @override
  void dispose() {
    _autovalidateMode.dispose();
    _emailController.dispose();
    _passwordController.dispose();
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
                      textInputAction: TextInputAction.done,
                      validator: _validatePassword,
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
                      label: isProcessing ? 'Logging in...' : 'Log in',
                      onPressed:
                          isProcessing ? null : () => _submit(controller),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: isProcessing
                          ? null
                          : () => Navigator.pushNamed(
                                context,
                                AppRouter.register,
                              ),
                      child: const Text('Create an account'),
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

    final connectivity = context.read<ConnectivityController>();
    final hasConnection = await connectivity.refreshStatus();

    if (!hasConnection) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('No internet connection. Please try again later.'),
          ),
        );
      return;
    }

    final result = await controller.logIn(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!context.mounted) {
      return;
    }

    if (result.isSuccess) {
      if (navigator.canPop()) {
        navigator.pop(true);
      } else {
        await navigator.pushReplacementNamed(AppRouter.home);
      }
    } else if (result.message != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(result.message!)),
        );
    }
  }
}
