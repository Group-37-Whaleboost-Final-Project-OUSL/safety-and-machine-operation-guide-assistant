import 'package:material_ui/material_ui.dart';

import 'widgets/auth_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _login() {
    if (!_formKey.currentState!.validate()) return;
    // TODO: call the auth API and open the home screen on success.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Login is not connected yet.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Login',
      children: [
        Form(
          key: _formKey,
          child: Column(
            children: [
              AuthField(
                controller: _email,
                hint: 'Email Address',
                icon: Icons.mail,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                validator: validateEmail,
              ),
              AuthField(
                controller: _password,
                hint: 'Password',
                icon: Icons.lock,
                obscure: true,
                autofillHints: const [AutofillHints.password],
                validator: (v) =>
                    (v ?? '').isEmpty ? 'Invalid Password' : null,
              ),
            ],
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: AuthLink(
            label: 'Forgot Password?',
            color: Colors.white,
            // TODO: open ForgotPasswordScreen once that file is added.
            onPressed: () {},
          ),
        ),
        AuthButton(label: 'Login', onPressed: _login),
      ],
    );
  }
}
