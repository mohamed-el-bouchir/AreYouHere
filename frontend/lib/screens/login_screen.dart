import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/app_repository.dart';
import '../theme/one_dark_theme.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onLoginSuccess;

  const LoginScreen({super.key, required this.onLoginSuccess});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController(text: 'prof.alami@uca.ac.ma');
  final _passwordController = TextEditingController(text: '123456');

  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin([String? customEmail]) async {
    final email = customEmail ?? _emailController.text;
    final password = _passwordController.text;

    if (customEmail == null && !_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await AppRepository().login(email, password);
      if (mounted) {
        widget.onLoginSuccess();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceAll('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // App Branding Header
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: OneDarkColors.blue.withOpacity(0.12),
                        shape: BoxShape.circle,
                        border: Border.all(color: OneDarkColors.blue, width: 2),
                      ),
                      child: const Icon(
                        Icons.face_retouching_natural,
                        size: 48,
                        color: OneDarkColors.blue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'AreYouHere',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                      fontFamily: 'monospace',
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Gestion des absences par reconnaissance faciale',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? OneDarkColors.darkTextMuted : OneDarkColors.lightTextMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Université Cadi Ayyad - FST Marrakech',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: OneDarkColors.blue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Login Form Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isDark ? OneDarkColors.darkCard : OneDarkColors.lightSurface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isDark ? OneDarkColors.darkBorder : OneDarkColors.lightBorder,
                      ),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Connexion',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'monospace',
                            ),
                          ),
                          const SizedBox(height: 16),

                          if (_errorMessage != null) ...[
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: OneDarkColors.red.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: OneDarkColors.red),
                              ),
                              child: Text(
                                _errorMessage!,
                                style: const TextStyle(
                                  color: OneDarkColors.red,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],

                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              labelText: 'Adresse Email',
                              hintText: 'exemple@uca.ac.ma',
                              prefixIcon: Icon(Icons.email_outlined),
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Veuillez saisir votre email';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            decoration: InputDecoration(
                              labelText: 'Mot de passe',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                                onPressed: () {
                                  setState(() => _obscurePassword = !_obscurePassword);
                                },
                              ),
                            ),
                            validator: (val) {
                              if (val == null || val.isEmpty) {
                                return 'Veuillez saisir votre mot de passe';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 24),

                          ElevatedButton(
                            onPressed: _isLoading ? null : () => _handleLogin(),
                            child: _isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                                  )
                                : const Text('SE CONNECTER'),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Quick Role Selector for Demo
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? OneDarkColors.darkSurface : OneDarkColors.lightCard,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isDark ? OneDarkColors.darkBorder : OneDarkColors.lightBorder,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: const [
                            Icon(Icons.bolt, color: OneDarkColors.yellow, size: 16),
                            SizedBox(width: 6),
                            Text(
                              'Accès rapide (Démo)',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: OneDarkColors.yellow,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () {
                                _emailController.text = 'admin@uca.ac.ma';
                                _handleLogin('admin@uca.ac.ma');
                              },
                              icon: const Icon(Icons.admin_panel_settings, size: 14),
                              label: const Text('Admin'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: OneDarkColors.purple,
                                side: const BorderSide(color: OneDarkColors.purple),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: () {
                                _emailController.text = 'prof.alami@uca.ac.ma';
                                _handleLogin('prof.alami@uca.ac.ma');
                              },
                              icon: const Icon(Icons.school, size: 14),
                              label: const Text('Prof. ALAMI'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: OneDarkColors.cyan,
                                side: const BorderSide(color: OneDarkColors.cyan),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: () {
                                _emailController.text = 'etudiant.zarmouni@uca.ac.ma';
                                _handleLogin('etudiant.zarmouni@uca.ac.ma');
                              },
                              icon: const Icon(Icons.person, size: 14),
                              label: const Text('Étudiant'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: OneDarkColors.orange,
                                side: const BorderSide(color: OneDarkColors.orange),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Thème: '),
                      ValueListenableBuilder<ThemeMode>(
                        valueListenable: themeNotifier,
                        builder: (context, mode, child) {
                          return Switch(
                            value: mode == ThemeMode.dark,
                            onChanged: (val) {
                              themeNotifier.toggleTheme();
                            },
                            activeColor: OneDarkColors.blue,
                          );
                        },
                      ),
                      Text(themeNotifier.value == ThemeMode.dark ? 'Dark (One Dark)' : 'Light (One Light)'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
