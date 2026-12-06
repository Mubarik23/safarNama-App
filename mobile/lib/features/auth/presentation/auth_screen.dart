import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/supabase_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/editorial_widgets.dart';
import '../data/auth_provider.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  bool _isRegisterTab = false;
  bool _obscurePassword = true;

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final notifier = ref.read(authProvider.notifier);
    bool success;
    if (_isRegisterTab) {
      success = await notifier.signUp(
        fullName: _nameCtrl.text,
        phone: _phoneCtrl.text,
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
      );
    } else {
      success = await notifier.signIn(
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
      );
    }

    if (success && mounted) {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/');
      }
    }
  }

  void _openForgotPasswordDialog() {
    final resetEmailCtrl = TextEditingController(text: _emailCtrl.text);
    showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Reset Password'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Enter your registered email address to receive a password reset link.'),
              const SizedBox(height: 12),
              TextField(
                controller: resetEmailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  hintText: 'traveler@safarnama.pk',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                ref.read(authProvider.notifier).sendPasswordReset(resetEmailCtrl.text);
                Navigator.of(ctx).pop();
              },
              child: const Text('Send Link'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Traveler Account'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: authState.pendingVerificationEmail != null
                    ? _buildVerificationView(authState, p, textTheme)
                    : _buildAuthForm(authState, p, textTheme),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVerificationView(
    AuthViewState authState,
    EditorialPalette p,
    TextTheme textTheme,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.mark_email_read_outlined, size: 46, color: p.primary),
        const SizedBox(height: 14),
        Text('Verify Your Email', style: textTheme.headlineLarge),
        const SizedBox(height: 8),
        Text(
          'We sent a confirmation link to ${authState.pendingVerificationEmail}. Click the link in your inbox, then return here to sign in.',
          textAlign: TextAlign.center,
          style: textTheme.bodyMedium,
        ),
        if (authState.infoMessage != null) ...[
          const SizedBox(height: 12),
          Text(
            authState.infoMessage!,
            style: TextStyle(color: p.primary, fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
        ],
        const SizedBox(height: 18),
        PrimaryButton(
          label: 'Resend Verification Email',
          icon: Icons.send_outlined,
          isLoading: authState.isLoading,
          fullWidth: true,
          onPressed: () => ref.read(authProvider.notifier).resendVerificationEmail(),
        ),
        const SizedBox(height: 10),
        EditorialOutlineButton(
          label: 'Back to Sign In',
          onPressed: () {
            ref.read(authProvider.notifier).dismissVerificationView();
            setState(() => _isRegisterTab = false);
          },
        ),
      ],
    );
  }

  Widget _buildAuthForm(
    AuthViewState authState,
    EditorialPalette p,
    TextTheme textTheme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const SafarLogo(size: 42),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('SafarNama PK', style: textTheme.headlineMedium),
                  Text(
                    SupabaseService.isConfigured
                        ? 'Supabase Cloud Authentication'
                        : 'Traveler Session (Offline / Demo Mode)',
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: p.bgElevated,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: p.borderSubtle),
          ),
          child: Row(
            children: [
              Expanded(
                child: _TabButton(
                  label: 'Sign In',
                  selected: !_isRegisterTab,
                  onTap: () {
                    ref.read(authProvider.notifier).clearMessages();
                    setState(() => _isRegisterTab = false);
                  },
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: _TabButton(
                  label: 'Create Account',
                  selected: _isRegisterTab,
                  onTap: () {
                    ref.read(authProvider.notifier).clearMessages();
                    setState(() => _isRegisterTab = true);
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        if (_isRegisterTab) ...[
          TextField(
            key: const Key('auth_fullname_field'),
            controller: _nameCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Full Name',
              hintText: 'Muhammad Hamza Khan',
              prefixIcon: Icon(Icons.person_outline, size: 19),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('auth_phone_field'),
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Mobile Number (PK)',
              hintText: '+92 300 1234567',
              prefixIcon: Icon(Icons.phone_outlined, size: 19),
            ),
          ),
          const SizedBox(height: 12),
        ],
        TextField(
          key: const Key('auth_email_field'),
          controller: _emailCtrl,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Email Address',
            hintText: 'traveler@safarnama.pk',
            prefixIcon: Icon(Icons.mail_outline, size: 19),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('auth_password_field'),
          controller: _passwordCtrl,
          obscureText: _obscurePassword,
          decoration: InputDecoration(
            labelText: 'Password',
            hintText: 'Minimum 6 characters',
            prefixIcon: const Icon(Icons.lock_outline, size: 19),
            suffixIcon: IconButton(
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              tooltip: _obscurePassword ? 'Show password' : 'Hide password',
              icon: Icon(
                _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                size: 19,
              ),
            ),
          ),
        ),
        if (!_isRegisterTab)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _openForgotPasswordDialog,
              child: Text(
                'Forgot password?',
                style: TextStyle(color: p.primary, fontSize: 12.5),
              ),
            ),
          )
        else
          const SizedBox(height: 16),
        if (authState.errorMessage != null) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: p.rubyTint,
              border: Border.all(color: p.ruby.withValues(alpha: 0.5)),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              authState.errorMessage!,
              style: TextStyle(color: p.ruby, fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
          ),
        ],
        if (authState.infoMessage != null) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: p.primarySubtle,
              border: Border.all(color: p.primary.withValues(alpha: 0.45)),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              authState.infoMessage!,
              style: TextStyle(color: p.primary, fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
          ),
        ],
        PrimaryButton(
          label: _isRegisterTab ? 'Create Traveler Account' : 'Sign In',
          icon: _isRegisterTab ? Icons.person_add_alt_1 : Icons.login,
          isLoading: authState.isLoading,
          fullWidth: true,
          onPressed: _submit,
        ),
        const SizedBox(height: 12),
        Center(
          child: TextButton(
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/');
              }
            },
            child: Text(
              'Continue browsing as Guest',
              style: TextStyle(color: p.textSecondary, fontSize: 12.5),
            ),
          ),
        ),
      ],
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(2),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: selected ? p.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(2),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? const Color(0xFFF6F4EE) : p.textSecondary,
          ),
        ),
      ),
    );
  }
}
