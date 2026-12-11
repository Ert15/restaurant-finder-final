import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_finder/core/routes.dart';
import 'package:restaurant_finder/core/widgets/error_message.dart';
import 'package:restaurant_finder/features/auth/auth_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  // Demo account of dummyjson.com so you can sign in right away.
  final _username = TextEditingController(text: 'emilys');
  final _password = TextEditingController(text: 'emilyspass');

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final auth = context.read<AuthController>();
    final navigator = Navigator.of(context);
    final ok = await auth.login(_username.text.trim(), _password.text);
    if (!mounted) return;
    if (ok) unawaited(navigator.pushReplacementNamed(Routes.home));
  }

  List<Widget> _fields() => [
    TextFormField(
      controller: _username,
      decoration: const InputDecoration(labelText: 'Логин'),
      textInputAction: TextInputAction.next,
      validator: (value) =>
          (value == null || value.trim().isEmpty) ? 'Введите логин' : null,
    ),
    const SizedBox(height: 12),
    TextFormField(
      controller: _password,
      decoration: const InputDecoration(labelText: 'Пароль'),
      obscureText: true,
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => _submit(),
      validator: (value) =>
          (value == null || value.length < 4) ? 'Минимум 4 символа' : null,
    ),
  ];

  Widget _submitButton(AuthController auth) => SizedBox(
    width: double.infinity,
    child: FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: const Color.fromRGBO(210, 49, 49, 1),
      ),
      onPressed: auth.busy ? null : _submit,
      child: auth.busy
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Text('Войти'),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final problem = auth.error;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.restaurant, size: 64),
                    const SizedBox(height: 8),
                    Text(
                      'Авторизация',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 24),
                    ..._fields(),
                    const SizedBox(height: 16),
                    if (problem != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          messageFor(problem),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    _submitButton(auth),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
