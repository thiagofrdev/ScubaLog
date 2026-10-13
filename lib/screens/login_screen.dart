import 'package:flutter/material.dart';

import '../authenticator.dart';
import '../components/main_scaffold.dart';
import '../state_manager.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  bool _invalidCredentials = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() {
      _loading = true;
      _invalidCredentials = false;
    });

    final user = await Authenticator.login(
      _emailController.text,
      _passwordController.text,
    );
    if (!mounted) return;

    if (user == null) {
      setState(() {
        _loading = false;
        _invalidCredentials = true;
      });
    } else {
      appState.login(user);
    }
  }

  // Tapping a test account fills the fields (handy for the demo)
  void _fillAccount(String email) {
    setState(() {
      _emailController.text = email;
      _passwordController.text = '123456';
      _invalidCredentials = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return MainScaffold(
      title: 'Entrar',
      onBack: appState.showExplore,
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Icon(Icons.scuba_diving, size: 72, color: colors.primary),
          const SizedBox(height: 16),
          Text(
            'Bem-vindo de volta!',
            textAlign: TextAlign.center,
            style: textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Entre para ter seu próprio logbook e favoritar mergulhos.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'E-mail',
              prefixIcon: Icon(Icons.email_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _passwordController,
            obscureText: true,
            onSubmitted: (_) => _login(),
            decoration: const InputDecoration(
              labelText: 'Senha',
              prefixIcon: Icon(Icons.lock_outline),
              border: OutlineInputBorder(),
            ),
          ),
          if (_invalidCredentials) ...[
            const SizedBox(height: 12),
            Text(
              'E-mail ou senha inválidos.',
              style: TextStyle(color: colors.error),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _loading ? null : _login,
            child: _loading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Entrar'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _loading ? null : appState.showExplore,
            child: const Text('Continuar como visitante'),
          ),
          const SizedBox(height: 24),
          Card(
            color: colors.secondaryContainer,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Text(
                    'Contas de teste (senha 123456) — toque para preencher',
                    style: textTheme.labelLarge?.copyWith(
                      color: colors.onSecondaryContainer,
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text('ana@scubalog.com'),
                  onTap: () => _fillAccount('ana@scubalog.com'),
                ),
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text('bruno@scubalog.com'),
                  onTap: () => _fillAccount('bruno@scubalog.com'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
