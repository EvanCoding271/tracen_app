import 'package:flutter/material.dart';

import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hidden = true;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_loading || !_form.currentState!.validate()) return;
    setState(() => _loading = true);
    // Simulate a short sign-in request so the user can see a loading state.
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    AppScope.of(context).signIn(_email.text.trim(), name: _name.text.trim());
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => const Shell()));
  }

  InputDecoration _decoration(Palette p, String hint, IconData icon, {Widget? suffix}) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color),
    );
    return InputDecoration(
      hintText: hint,
      hintStyle: inter(13, color: p.muted),
      prefixIcon: Icon(icon, size: 18, color: p.muted),
      suffixIcon: suffix,
      filled: true,
      fillColor: p.surface,
      enabledBorder: border(p.border),
      focusedBorder: border(Palette.pink),
      errorBorder: border(Theme.of(context).colorScheme.error),
      focusedErrorBorder: border(Theme.of(context).colorScheme.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text, style: inter(12, weight: 600, color: p.text)),
    );
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Art('login_hero', height: (MediaQuery.sizeOf(context).width * 0.60).clamp(220.0, 390.0)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Welcome back!', style: inter(25, weight: 500, color: p.text)),
                      const SizedBox(height: 6),
                      Text(
                        'Sign in to manage reservations, rewards, and pre-orders.',
                        style: inter(12, color: p.muted, height: 1.4),
                      ),
                      const SizedBox(height: 14),
                      label('Full name'),
                      TextFormField(
                        controller: _name,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        style: inter(13, color: p.text),
                        decoration: _decoration(p, 'Your full name', Icons.person_outline),
                        validator: (v) => (v ?? '').trim().length < 2
                            ? 'Enter your full name'
                            : null,
                      ),
                      const SizedBox(height: 10),
                      label('Email'),
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        style: inter(13, color: p.text),
                        decoration: _decoration(p, 'YourEmail@.com', Icons.mail_outline),
                        validator: (v) => RegExp(r'^\S+@\S+\.\S+$').hasMatch((v ?? '').trim())
                            ? null
                            : 'Enter a valid email address',
                      ),
                      const SizedBox(height: 10),
                      label('Password'),
                      TextFormField(
                        controller: _password,
                        obscureText: _hidden,
                        onFieldSubmitted: (_) => _signIn(),
                        style: inter(13, color: p.text),
                        decoration: _decoration(
                          p,
                          'Enter your password',
                          Icons.lock_outline,
                          suffix: IconButton(
                            tooltip: _hidden ? 'Show password' : 'Hide password',
                            icon: Icon(
                              _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                              size: 18,
                              color: p.muted,
                            ),
                            onPressed: () => setState(() => _hidden = !_hidden),
                          ),
                        ),
                        validator: (v) => (v ?? '').isEmpty ? 'Enter your password' : null,
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () =>
                              showMessage(context, 'Password reset is not available in this demo.'),
                          child: Text('Forgot password?', style: inter(12, weight: 700, color: Palette.pink)),
                        ),
                      ),
                      SizedBox(
                        width: 182,
                        child: PinkButton(
                          label: _loading ? 'Signing in...' : 'Sign in',
                          icon: _loading ? null : Icons.arrow_forward,
                          iconAfter: true,
                          height: 52,
                          onTap: _loading ? null : _signIn,
                        ),
                      ),
                      if (_loading) ...[
                        const SizedBox(height: 12),
                        const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Palette.pink,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Center(
                        child: TextButton(
                          onPressed: () =>
                              showMessage(context, 'Account creation is not available in this demo.'),
                          child: Text.rich(
                            TextSpan(
                              text: 'New to Tracen? ',
                              style: inter(12, color: p.muted),
                              children: [
                                TextSpan(
                                  text: 'Create account',
                                  style: inter(12, weight: 700, color: Palette.pink),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Center(
                        child: Text(
                          'By continuing, you agree to our Terms & Privacy Policy.',
                          style: inter(8, color: p.faint),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
