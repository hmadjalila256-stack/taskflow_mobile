
import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final fullName = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirm = TextEditingController();

  final auth = AuthService();

  bool loading = false;
  bool obscurePassword = true;
  bool obscureConfirm = true;

  // ================= REGISTER =================

  Future<void> register() async {
    if (fullName.text.trim().isEmpty ||
        email.text.trim().isEmpty ||
        password.text.isEmpty ||
        confirm.text.isEmpty) {
      showMessage('Tous les champs sont obligatoires');
      return;
    }

    if (!RegExp(
      r'^[\w\.-]+@[\w\.-]+\.\w+$',
    ).hasMatch(email.text.trim())) {
      showMessage('Adresse email invalide');
      return;
    }

    if (password.text.length < 8) {
      showMessage(
        'Le mot de passe doit contenir au moins 8 caractères',
      );
      return;
    }

    if (password.text != confirm.text) {
      showMessage('Les mots de passe ne correspondent pas');
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      final success = await auth.register(
        fullName.text.trim(),
        email.text.trim(),
        password.text,
      );

      if (!mounted) return;

      if (success) {
        showMessage('Compte créé avec succès !');

        Navigator.pop(context);
      } else {
        showMessage(
          auth.errorMessage ?? 'Erreur lors de l inscription',
        );
      }
    } catch (e) {
      if (mounted) {
        showMessage('Erreur : $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  // ================= MESSAGE =================

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ================= DISPOSE =================

  @override
  void dispose() {
    fullName.dispose();
    email.dispose();
    password.dispose();
    confirm.dispose();
    super.dispose();
  }

  // ================= INPUT DECORATION =================

  InputDecoration inputDecoration({
    required String label,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      suffixIcon: suffix,
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 18,
      ),
    );
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Créer un compte'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,

          children: [
            const SizedBox(height: 15),

            const Icon(
              Icons.person_add_alt_1,
              size: 85,
              color: Colors.indigo,
            ),

            const SizedBox(height: 15),

            const Text(
              'Bienvenue sur TaskFlow',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Créez votre compte pour gérer vos tâches',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 30),

            // FULL NAME

            TextField(
              controller: fullName,
              textCapitalization: TextCapitalization.words,
              decoration: inputDecoration(
                label: 'Nom complet',
                icon: Icons.person,
              ),
            ),

            const SizedBox(height: 18),

            // EMAIL

            TextField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              decoration: inputDecoration(
                label: 'Email',
                icon: Icons.email,
              ),
            ),

            const SizedBox(height: 18),

            // PASSWORD

            TextField(
              controller: password,
              obscureText: obscurePassword,
              decoration: inputDecoration(
                label: 'Mot de passe',
                icon: Icons.lock,
                suffix: IconButton(
                  icon: Icon(
                    obscurePassword
                        ? Icons.visibility_off
                        : Icons.visibility,
                  ),
                  onPressed: () {
                    setState(() {
                      obscurePassword = !obscurePassword;
                    });
                  },
                ),
              ),
            ),

            const SizedBox(height: 18),

            // CONFIRM PASSWORD

            TextField(
              controller: confirm,
              obscureText: obscureConfirm,
              decoration: inputDecoration(
                label: 'Confirmer le mot de passe',
                icon: Icons.lock_outline,
                suffix: IconButton(
                  icon: Icon(
                    obscureConfirm
                        ? Icons.visibility_off
                        : Icons.visibility,
                  ),
                  onPressed: () {
                    setState(() {
                      obscureConfirm = !obscureConfirm;
                    });
                  },
                ),
              ),
            ),

            const SizedBox(height: 28),

            // CREATE ACCOUNT BUTTON

            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: loading ? null : register,

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),

                child: loading
                    ? const SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
                    : const Text(
                  'CREATE ACCOUNT',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            TextButton(
              onPressed: loading
                  ? null
                  : () => Navigator.pop(context),
              child: const Text(
                'Déjà un compte ? Connectez-vous',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
