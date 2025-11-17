import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/pointage_provider.dart';
import 'home_screen.dart';
import 'admin/admin_home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _useEmail = true;
  bool _obscurePassword = true;
  bool _isLoadingData = false;

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    print('🔐 [LoginScreen] _handleLogin() appelé');
    
    if (!_formKey.currentState!.validate()) {
      print('❌ [LoginScreen] Validation du formulaire échouée');
      return;
    }

    // Vérifier qu'au moins email ou téléphone est rempli
    final email = _useEmail ? _emailController.text.trim() : null;
    final phone = _useEmail ? null : _phoneController.text.trim();
    
    print('🔐 [LoginScreen] Email: ${email ?? "null"}');
    print('🔐 [LoginScreen] Phone: ${phone ?? "null"}');
    print('🔐 [LoginScreen] Password: ${_passwordController.text.isNotEmpty ? "***" : "vide"}');
    
    if ((email == null || email.isEmpty) && (phone == null || phone.isEmpty)) {
      print('❌ [LoginScreen] Email et téléphone vides');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez remplir l\'email ou le téléphone'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    print('✅ [LoginScreen] Validation OK, appel de authProvider.login()...');
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.login(
      email?.isNotEmpty == true ? email : null,
      phone?.isNotEmpty == true ? phone : null,
      _passwordController.text,
    );
    
    print('✅ [LoginScreen] authProvider.login() terminé, success: $success');

    if (success && mounted) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final user = authProvider.user;
      
      // Vérifier le rôle pour rediriger vers la bonne interface
      if (user?.role == 'admin') {
        // Admin : rediriger vers AdminHomeScreen
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const AdminHomeScreen()),
        );
      } else {
        // Manager/Employee : charger les données et rediriger vers HomeScreen
        setState(() => _isLoadingData = true);
        
        final pointageProvider = Provider.of<PointageProvider>(context, listen: false);
        // Attendre que les données soient chargées avant de naviguer
        // Cela garantit que l'employé voit ses propres pointages dès l'arrivée sur la page d'accueil
        try {
          // Charger toutes les données en parallèle
          await Future.wait([
            pointageProvider.loadTodayPointages(),
            pointageProvider.loadSites(),
            pointageProvider.loadHistorique(),
          ]);
          
          // S'assurer que les notifications sont bien propagées
          if (mounted) {
            // Attendre un frame pour que les listeners soient notifiés
            await Future.delayed(Duration.zero);
            
            setState(() => _isLoadingData = false);
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const HomeScreen()),
            );
          }
        } catch (e) {
          // En cas d'erreur, naviguer quand même mais les données se chargeront dans initState
          if (mounted) {
            setState(() => _isLoadingData = false);
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const HomeScreen()),
            );
          }
        }
      }
    } else if (mounted) {
      // Afficher l'erreur de manière plus visible
      final errorMessage = authProvider.error ?? 'Erreur de connexion';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            errorMessage,
            style: const TextStyle(fontSize: 14),
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: 'OK',
            textColor: Colors.white,
            onPressed: () {},
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.access_time,
                    size: 80,
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'WorkTimeTrack',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 48),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('Email'),
                          selected: _useEmail,
                          onSelected: (selected) {
                            setState(() => _useEmail = selected);
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('Téléphone'),
                          selected: !_useEmail,
                          onSelected: (selected) {
                            setState(() => _useEmail = !selected);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (_useEmail)
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez entrer votre email';
                        }
                        if (!value.contains('@')) {
                          return 'Email invalide';
                        }
                        return null;
                      },
                    )
                  else
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Téléphone',
                        prefixIcon: Icon(Icons.phone),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez entrer votre numéro';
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
                      prefixIcon: const Icon(Icons.lock),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword ? Icons.visibility : Icons.visibility_off,
                        ),
                        onPressed: () {
                          setState(() => _obscurePassword = !_obscurePassword);
                        },
                      ),
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer votre mot de passe';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 32),
                  Consumer<AuthProvider>(
                    builder: (context, authProvider, _) {
                      final isLoading = authProvider.isLoading || _isLoadingData;
                      return ElevatedButton(
                        onPressed: isLoading ? null : _handleLogin,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: isLoading
                            ? const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Text(
                                    'Chargement...',
                                    style: TextStyle(fontSize: 16),
                                  ),
                                ],
                              )
                            : const Text(
                                'Se connecter',
                                style: TextStyle(fontSize: 16),
                              ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const RegisterScreen()),
                      );
                    },
                    child: const Text('Pas encore de compte ? S\'inscrire'),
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

