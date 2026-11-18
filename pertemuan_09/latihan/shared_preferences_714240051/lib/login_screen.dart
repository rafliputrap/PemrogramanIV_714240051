import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey =
      GlobalKey<FormState>();

  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  late SharedPreferences loginData;

  bool newUser = true;
  bool rememberMe = false;

  String? _validateUsername(String? value) {
    if (value == null || value.length < 4) {
      return 'Masukkan minimal 4 karakter';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.length < 3) {
      return 'Masukkan minimal 3 karakter';
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    initializeLogin();
  }

  Future<void> initializeLogin() async {
    loginData = await SharedPreferences.getInstance();

    // Mengambil username yang sebelumnya diingat.
    final savedUsername =
        loginData.getString('remembered_username');

    final savedLogin = loginData.getBool('login') ?? true;

    if (!mounted) return;

    setState(() {
      if (savedUsername != null) {
        _usernameController.text = savedUsername;
        rememberMe = true;
      }
    });

    // Jika status login masih aktif, langsung masuk Home.
    if (savedLogin == false) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const MyHome(),
        ),
        (route) => false,
      );
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Shared Preference'),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextFormField(
                      controller: _usernameController,
                      validator: _validateUsername,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(
                          Icons.account_circle_rounded,
                        ),
                        hintText: 'Write username here...',
                        labelText: 'Username',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(
                            Radius.circular(10),
                          ),
                        ),
                        fillColor: Color.fromARGB(
                          255, 242, 254, 255,
                        ),
                        filled: true,
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      validator: _validatePassword,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(
                          Icons.password_rounded,
                        ),
                        hintText: 'Write your password here...',
                        labelText: 'Password',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(
                            Radius.circular(10),
                          ),
                        ),
                        fillColor: Color.fromARGB(
                          255, 242, 254, 255,
                        ),
                        filled: true,
                      ),
                    ),
                  ),

                  // Checkbox Remember Me.
                  CheckboxListTile(
                    title: const Text('Remember Me'),
                    value: rememberMe,
                    controlAffinity:
                        ListTileControlAffinity.leading,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 8),
                    onChanged: (value) {
                      setState(() {
                        rememberMe = value ?? false;
                      });
                    },
                  ),

                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: ElevatedButton(
                      onPressed: () async {
                        final isValidForm =
                            _formKey.currentState!.validate();

                        if (!isValidForm) return;

                        final username =
                            _usernameController.text.trim();

                        loginData =
                            await SharedPreferences.getInstance();

                        // Menyimpan status login.
                        await loginData.setBool('login', false);

                        // Menyimpan username untuk halaman Home.
                        await loginData.setString(
                          'username',
                          username,
                        );

                        // Mengatur fitur Remember Me.
                        if (rememberMe) {
                          await loginData.setString(
                            'remembered_username',
                            username,
                          );
                        } else {
                          await loginData.remove(
                            'remembered_username',
                          );
                        }

                        if (!context.mounted) return;

                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const MyHome(),
                          ),
                          (route) => false,
                        );
                      },
                      child: const Text('Login'),
                    ),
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
