import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../widgets/auth_layout.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../widgets/auth_text_field.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _displayNameController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _displayNameController.dispose();
    super.dispose();
  }

  void _onRegisterPressed() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<AuthBloc>().add(
        AuthRegisterRequested(
          username: _usernameController.text,
          email: _emailController.text,
          password: _passwordController.text,
          displayName: _displayNameController.text.isNotEmpty
              ? _displayNameController.text
              : null,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is Unauthenticated && _usernameController.text.isNotEmpty) {
            // Unauthenticated here means register succeeded and it is waiting for login
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Registrasi berhasil! Silakan login.'),
                backgroundColor: AppColors.success,
              ),
            );
            context.go('/login');
          } else if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        child: AuthLayout(
          heroColor: AppColors.accent,
          onHeroColor: AppColors.textPrimary,
          waveColor: AppColors.textPrimary,
          heroTitle: 'Teman Baru!',
          heroSubtitle: 'Buat profil barumu sekarang!',
          formMaxWidth: 520,
          form: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                const Text(
                  'Daftar Akun',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.displayMedium,
                ),
                _fieldRow(
                  AuthTextField(
                    controller: _usernameController,
                    label: 'Nama Panggilan',
                    hintText: 'Misal: Sam',
                    prefixIcon: Icons.person_outline_rounded,
                    validator: (value) {
                      if (value == null || value.length < 3) {
                        return 'Minimal 3 karakter';
                      }
                      if (value.length > 50) {
                        return 'Maksimal 50 karakter';
                      }
                      return null;
                    },
                  ),
                  AuthTextField(
                    controller: _emailController,
                    label: 'Email',
                    hintText: 'nama@email.com',
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null ||
                          !RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                        return 'Format email tidak valid';
                      }
                      return null;
                    },
                  ),
                ),
                _fieldRow(
                  AuthTextField(
                    controller: _passwordController,
                    label: 'Kata Sandi Rahasia',
                    hintText: 'Rahasia',
                    prefixIcon: Icons.lock_outline_rounded,
                    obscureText: _obscurePassword,
                    suffixIcon: IconButton(
                      tooltip: _obscurePassword
                          ? 'Tampilkan kata sandi'
                          : 'Sembunyikan kata sandi',
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_rounded
                            : Icons.visibility_off_rounded,
                        color: AppColors.textSecondary,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                    validator: (value) {
                      if (value == null || value.length < 6) {
                        return 'Minimal 6 karakter';
                      }
                      return null;
                    },
                  ),
                  AuthTextField(
                    controller: _displayNameController,
                    label: 'Nama Tampilan (opsional)',
                    hintText: 'Boleh kosong',
                    prefixIcon: Icons.badge_outlined,
                  ),
                ),
                const Text(
                  'Minta bantuan Ayah atau Bunda untuk mengisi email, ya!',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium,
                ),
                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    return AppButton(
                      label: 'Daftar',
                      expand: true,
                      isLoading: state is AuthLoading,
                      onPressed: _onRegisterPressed,
                    );
                  },
                ),
                AuthSwitchLink(
                  question: 'Sudah punya akun?',
                  action: 'Masuk',
                  onPressed: () => context.push('/login'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _fieldRow(Widget first, Widget second) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppSpacing.md,
    children: [
      Expanded(child: first),
      Expanded(child: second),
    ],
  );
}
