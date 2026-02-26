import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum AuthMode { signIn, signUp }

class AuthScreen extends StatefulWidget {
  final AuthMode initialMode;
  AuthScreen({Key? key, this.initialMode = AuthMode.signIn}) : super(key: key);

  @override
  _AuthScreenState createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _supabase = SupabaseService();
  bool _isLoading = false;
  late bool _isSignUp;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _isSignUp = widget.initialMode == AuthMode.signUp;
  }

  void _toggleMode() {
    setState(() {
      _isSignUp = !_isSignUp;
      _errorMessage = null;
    });
  }

  // --- Logique métier inchangée selon ta demande ---
  Future<void> _authenticate() async {
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      print(
          'AuthScreen: tentative de ${_isSignUp ? 'inscription' : 'connexion'} pour $email');
      bool success;
      if (_isSignUp) {
        success = await _supabase.signUp(email, password);
        if (success) {
          print(
              'AuthScreen: inscription réussie, tentative de connexion pour $email');
          try {
            bool s2 = await _supabase.signIn(email, password);
            if (s2) {
              print(
                  'AuthScreen: connexion réussie après inscription pour $email');
              Navigator.pushReplacementNamed(context, '/');
              return;
            }
          } catch (e) {
            if (e is AuthApiException &&
                e.message.contains('Email not confirmed')) {
              _showSnackBar('Inscription réussie ! Vérifiez vos emails.');
            }
          }
          setState(() => _isSignUp = false);
        } else {
          setState(() => _errorMessage = 'Erreur lors de l\'inscription.');
        }
      } else {
        success = await _supabase.signIn(email, password);
        if (success) {
          print('AuthScreen: connexion réussie pour $email');
          Navigator.pushReplacementNamed(context, '/');
        } else {
          setState(() => _errorMessage = 'Identifiants incorrects.');
        }
      }
    } catch (e) {
      setState(() => _errorMessage = 'Une erreur est survenue.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 30, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                icon: Icon(Icons.arrow_back_ios, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
              SizedBox(height: 20),
              Text(
                _isSignUp ? "Créer un compte" : "Bon retour parmi nous",
                style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A237E)),
              ),
              Text(
                _isSignUp
                    ? "Rejoignez AeroRoad pour sauvegarder vos trajets."
                    : "Connectez-vous pour retrouver vos analyses.",
                style: TextStyle(fontSize: 15, color: Colors.grey[600]),
              ),
              SizedBox(height: 40),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildTextField(
                      controller: _emailController,
                      label: "Email professionnel ou perso",
                      icon: Icons.alternate_email,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    SizedBox(height: 20),
                    _buildTextField(
                      controller: _passwordController,
                      label: "Mot de passe",
                      icon: Icons.lock_outline,
                      isPassword: true,
                    ),
                  ],
                ),
              ),
              if (_errorMessage != null) _buildErrorCard(),
              SizedBox(height: 40),
              _buildSubmitButton(),
              SizedBox(height: 20),
              _buildToggleText(),
            ],
          ),
        ),
      ),
    );
  }

  // --- Éléments de design (Widgets Helper) ---

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword ? _obscurePassword : false,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Color(0xFF1A237E)),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                    _obscurePassword ? Icons.visibility_off : Icons.visibility),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              )
            : null,
        filled: true,
        fillColor: Colors.grey[50],
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none),
      ),
      validator: (v) => (v == null || v.isEmpty) ? 'Champ requis' : null,
    );
  }

  Widget _buildErrorCard() {
    return Container(
      margin: EdgeInsets.only(top: 20),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: Colors.red[50], borderRadius: BorderRadius.circular(8)),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red, size: 20),
          SizedBox(width: 10),
          Expanded(
              child: Text(_errorMessage!,
                  style: TextStyle(color: Colors.red[700], fontSize: 13))),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return ElevatedButton(
      onPressed: _isLoading ? null : _authenticate,
      style: ElevatedButton.styleFrom(
        backgroundColor: Color(0xFF1A237E),
        minimumSize: Size(double.infinity, 55),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 0,
      ),
      child: _isLoading
          ? CircularProgressIndicator(color: Colors.white)
          : Text(_isSignUp ? "COMMENCER L'AVENTURE" : "ME CONNECTER",
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.white)),
    );
  }

  Widget _buildToggleText() {
    return Center(
      child: GestureDetector(
        onTap: _isLoading ? null : _toggleMode,
        child: RichText(
          text: TextSpan(
            text: _isSignUp ? "Déjà un compte ? " : "Nouveau ici ? ",
            style: TextStyle(color: Colors.grey[600]),
            children: [
              TextSpan(
                text: _isSignUp ? "Se connecter" : "Créer un profil",
                style: TextStyle(
                    color: Color(0xFF1A237E), fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
