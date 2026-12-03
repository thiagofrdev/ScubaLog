import 'package:flutter/material.dart';

import '../authenticator.dart';
import '../components/main_scaffold.dart';
import '../services.dart';
import '../state_manager.dart';
import '../translations.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  // Message shown under the fields (wrong password or server down)
  String? _errorKey;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() {
      _loading = true;
      _errorKey = null;
    });

    try {
      final user = await Authenticator.login(
        _emailController.text,
        _passwordController.text,
      );
      if (user == null) {
        _showError('invalidCredentials');
        return;
      }
      // The hearts of the cards need the user's favorites, kept by the
      // favorites service
      final favoriteIds = await Api.favorites(user.id);
      if (!mounted) return;
      appState.login(user, favoriteIds);
    } catch (_) {
      _showError('serverError');
    }
  }

  void _showError(String key) {
    if (!mounted) return;
    setState(() {
      _loading = false;
      _errorKey = key;
    });
  }

  // Tapping a test account fills the fields (handy for the demo)
  void _fillAccount(String email) {
    setState(() {
      _emailController.text = email;
      _passwordController.text = '123456';
      _errorKey = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return MainScaffold(
      title: tr('login'),
      onBack: appState.showExplore,
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Icon(Icons.scuba_diving, size: 72, color: colors.primary),
          const SizedBox(height: 16),
          Text(
            tr('loginWelcome'),
            textAlign: TextAlign.center,
            style: textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            tr('loginSubtitle'),
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: tr('email'),
              prefixIcon: const Icon(Icons.email_outlined),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _passwordController,
            obscureText: true,
            onSubmitted: (_) => _login(),
            decoration: InputDecoration(
              labelText: tr('password'),
              prefixIcon: const Icon(Icons.lock_outline),
              border: const OutlineInputBorder(),
            ),
          ),
          if (_errorKey != null) ...[
            const SizedBox(height: 12),
            Text(
              tr(_errorKey!),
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
                : Text(tr('login')),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _loading ? null : appState.showExplore,
            child: Text(tr('continueAsGuest')),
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
                    tr('testAccounts'),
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
