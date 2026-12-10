import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:movies/features/auth/data/data_sources/auth_data_source.dart';
import 'package:movies/shared/widgets/default_elevated_button.dart';
import 'package:movies/shared/widgets/default_text_form_field.dart';

class ForgetPasswordScreen extends StatefulWidget {
  static const String routeName = '/forgetpass';
  final String initialEmail;

  const ForgetPasswordScreen({super.key, this.initialEmail = ''});

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _emailController = TextEditingController(
    text: widget.initialEmail,
  );
  bool _sending = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendResetLink() async {
    if (_sending || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _sending = true);

    var message =
        'If the account exists, a password reset email will arrive shortly.';
    try {
      await AuthDataSource().sendPasswordResetEmail(
        _emailController.text.trim(),
      );
    } on FirebaseAuthException catch (error) {
      if (error.code != 'user-not-found') {
        message = error.message ?? 'Unable to send the reset email.';
      }
    } catch (_) {
      message = 'Unable to send the reset email. Try again.';
    }

    if (!mounted) return;
    setState(() => _sending = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Forgot Password')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                SvgPicture.asset(
                  'assets/images/Forgot password-bro 1.svg',
                  height: MediaQuery.sizeOf(context).height * .42,
                ),
                const SizedBox(height: 24),
                DefaultTextFormField(
                  hintText: 'Email',
                  prefixIconImageName: 'email_icon',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) => value?.contains('@') == true
                      ? null
                      : 'Enter a valid email address',
                ),
                const SizedBox(height: 24),
                DefaultElevatedButton(
                  label: _sending ? 'Sending…' : 'Verify Email',
                  onPressed: _sending ? null : _sendResetLink,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
