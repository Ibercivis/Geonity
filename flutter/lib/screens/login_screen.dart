import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/app_localizations.dart';
import '../services/auth_service.dart';
import '../services/ibercivis_account.dart';
import '../services/sync_service.dart';
import '../widgets/ibercivis_account_link_dialog.dart';
import 'consent_screen.dart';
import 'forgot_password_screen.dart';
import 'home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  bool _isLoading = false;
  bool _obscurePassword = true;

  /// The ways in the API reports open, or null until it answers. While it is
  /// null the screen shows none, so nobody starts one that the API then refuses.
  SignInOptions? _options;

  /// Whether the hidden gesture has added the Ibercivis button to the other
  /// ways in.
  bool _showIbercivisTest = false;
  final _ibercivisTestKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _authService.signInOptions().then((options) {
      // The hidden gesture may have had its answer first.
      if (mounted && _options == null) {
        setState(() => _options = options ?? SignInOptions.ownWaysIn);
      }
    });
  }

  /// The hidden gesture: pressing and holding the logo. The people who test the
  /// sign-in with an Ibercivis account use it while the other ways in are open.
  /// Nothing on the screen mentions it.
  Future<void> _addIbercivisButton() async {
    final options = await _authService.signInOptions();
    if (!mounted) return;
    if (options?.ibercivisAccount == null) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(options == null ? l10n.noConnectionMessage : l10n.ibercivisNotAvailable),
        ),
      );
      return;
    }
    setState(() {
      _options = options;
      _showIbercivisTest = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final added = _ibercivisTestKey.currentContext;
      if (added != null) Scrollable.ensureVisible(added);
    });
  }

  /// The ways in may have changed since the screen asked, or the screen may
  /// never have had its answer. So the screen asks again after a refusal, and on
  /// the way back from another screen. Without an answer, it keeps what it shows.
  Future<void> _askWaysInAgain() async {
    final options = await _authService.signInOptions();
    if (options != null && mounted) setState(() => _options = options);
  }

  Future<void> _openScreen(Widget screen) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    await _askWaysInAgain();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _navigateAfterLogin() async {
    // A second sign-in now could change the wait for the terms after this one
    // has opened the next screen.
    setState(() => _isLoading = true);
    final sync = SyncService();
    await sync.setWaitsForTerms(true);
    final userInfo = await _authService.getUserInfo();
    final needsConsent = userInfo == null || userInfo['terms_accepted_at'] == null;
    await sync.setWaitsForTerms(needsConsent);
    if (!mounted) return;
    // The observations kept on the phone waited for somebody to sign in. If the
    // user has not accepted the terms, ConsentScreen sends them afterwards.
    if (!needsConsent) unawaited(sync.syncPendingObservations(afterSignIn: true));
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => needsConsent ? const ConsentScreen() : const HomeScreen(),
      ),
    );
  }

  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final success = await _authService.login(
        _emailController.text,
        _passwordController.text,
      );

      setState(() => _isLoading = false);

      if (success && mounted) {
        TextInput.finishAutofillContext();
        await _navigateAfterLogin();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.loginErrorMessage),
            backgroundColor: Colors.red,
          ),
        );
        await _askWaysInAgain();
      }
    }
  }

  Future<void> _handleGoogleLogin() async {
    setState(() => _isLoading = true);

    final error = await _authService.loginWithGoogle();

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (error == null) {
      await _navigateAfterLogin();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red),
      );
      await _askWaysInAgain();
    }
  }

  Future<void> _handleIbercivisLogin() async {
    final service = _options!.ibercivisAccount!;
    setState(() => _isLoading = true);

    final error = await _authService.loginWithIbercivis(
      service,
      confirmLink: (offer) async =>
          mounted && await showIbercivisAccountLinkDialog(context, offer),
    );

    // Guarded, unlike the handlers above: this one waits on the system browser,
    // so the screen may be gone by the time it answers.
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error == null) {
      await _navigateAfterLogin();
    } else {
      // Long enough to be read: this is where somebody who already has a Geonity
      // account with that address is told so, and told what to do instead.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 8),
        ),
      );
      await _askWaysInAgain();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: Form(
              key: _formKey,
              child: AutofillGroup(
               child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Logo
                  Center(
                    child: GestureDetector(
                      onLongPress: _addIbercivisButton,
                      excludeFromSemantics: true,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Image.asset(
                          'Icon-geonity.png',
                          width: 110,
                          height: 110,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l10n.appTitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.appSubtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 48),

                  if (_options == null)
                    const Center(child: CircularProgressIndicator())
                  else if (_options!.ibercivisAccountOnly) ...[
                    _ibercivisButton(l10n),
                    const SizedBox(height: 8),
                    _note(l10n.ibercivisOnlyWayIn),
                  ] else ...[
                    ..._ownWaysIn(l10n, colorScheme),
                    if (_showIbercivisTest && _options!.ibercivisAccount != null)
                      Column(
                        key: _ibercivisTestKey,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 24),
                          _note(l10n.ibercivisTestNote),
                          const SizedBox(height: 8),
                          _ibercivisButton(l10n),
                        ],
                      ),
                  ],
                ],
              ),
             ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _ibercivisButton(AppLocalizations l10n) {
    return SizedBox(
      height: 52,
      child: OutlinedButton(
        onPressed: _isLoading ? null : _handleIbercivisLogin,
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: Theme.of(context).colorScheme.outline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(l10n.ibercivisSignIn, style: const TextStyle(fontSize: 15)),
      ),
    );
  }

  Widget _note(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 12,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }

  /// The password form, Google and sign-up: what the screen shows while the API
  /// still accepts them.
  List<Widget> _ownWaysIn(AppLocalizations l10n, ColorScheme colorScheme) {
    return [
      // Email field
      TextFormField(
        controller: _emailController,
        keyboardType: TextInputType.emailAddress,
        autofillHints: const [AutofillHints.email],
        decoration: InputDecoration(
          labelText: l10n.loginEmailLabel,
          hintText: l10n.loginEmailHint,
          prefixIcon: const Icon(Icons.email_outlined),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          filled: true,
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return AppLocalizations.of(context)!.loginEmailRequired;
          }
          return null;
        },
      ),
      const SizedBox(height: 16),

      // Password field
      TextFormField(
        controller: _passwordController,
        obscureText: _obscurePassword,
        autofillHints: const [AutofillHints.password],
        decoration: InputDecoration(
          labelText: l10n.loginPasswordLabel,
          prefixIcon: const Icon(Icons.lock_outline),
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
            onPressed: () =>
                setState(() => _obscurePassword = !_obscurePassword),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          filled: true,
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return AppLocalizations.of(context)!.loginPasswordRequired;
          }
          if (value.length < 6) {
            return AppLocalizations.of(context)!.loginPasswordMinLength;
          }
          return null;
        },
      ),
      Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          onPressed: _isLoading
              ? null
              : () => _openScreen(const ForgotPasswordScreen()),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            l10n.loginForgotPassword,
            style: TextStyle(
              color: colorScheme.primary,
              fontSize: 13,
            ),
          ),
        ),
      ),
      const SizedBox(height: 16),

      // Login button
      SizedBox(
        height: 52,
        child: ElevatedButton(
          onPressed: _isLoading ? null : _handleLogin,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2B4CE0),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
          child: _isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : Text(
                  l10n.loginTitle,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ),
      const SizedBox(height: 12),

      if (!Platform.isIOS) ...[
        Row(
          children: [
            const Expanded(child: Divider()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'o',
                style: TextStyle(color: colorScheme.onSurfaceVariant),
              ),
            ),
            const Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: 12),
      ],

      if (!Platform.isIOS) ...[
        SizedBox(
          height: 52,
          child: OutlinedButton.icon(
            onPressed: _isLoading ? null : _handleGoogleLogin,
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: colorScheme.outline),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Text(
              'G',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            label: const Text(
              'Continuar con Google',
              style: TextStyle(fontSize: 15),
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],

      // Link to register
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            l10n.loginNoAccount,
            style: TextStyle(color: colorScheme.onSurfaceVariant),
          ),
          GestureDetector(
            onTap: () => _openScreen(const RegisterScreen()),
            child: Text(
              l10n.loginRegister,
              style: TextStyle(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    ];
  }
}
