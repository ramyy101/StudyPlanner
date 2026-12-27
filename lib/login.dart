part of 'main.dart';

class Login extends StatefulWidget {
  const Login({super.key});
  @override
  State<Login> createState() => _Login();
}

class _Login extends State<Login> {
  String email = '', password = '', error = '';
  bool submitting = false;
  Future<void> submit(bool signup) async {
    if (submitting) return;
    if (email.trim().isEmpty || !email.contains('@') || password.isEmpty) {
      setState(() => error = 'Enter your email and password.');
      return;
    }
    setState(() {
      submitting = true;
      error = '';
    });
    try {
      if (signup) {
        await auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
      } else {
        await auth.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
      }
    } catch (_) {
      if (mounted)
        setState(
          () => error = 'Could not sign in or register. Check your details and connection.',
        );
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Study planner')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        TextField(
          onChanged: (s) => email = s,
          decoration: const InputDecoration(labelText: 'Email'),
        ),
        TextField(
          onChanged: (s) => password = s,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Password'),
        ),
        Text(error),
        FilledButton(
          onPressed: submitting ? null : () => submit(false),
          child: const Text('Sign in'),
        ),
        TextButton(
          onPressed: submitting ? null : () => submit(true),
          child: const Text('Create account'),
        ),
      ],
    ),
  );
}
