import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';
import 'home_screen.dart';
import '../services/auth_service.dart'; // Ajout de l'import pour Home

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose(); // Bonne pratique d'ajouter super.dispose()
  }

  // --- LOGIQUE DE NAVIGATION ---

  void _navigateToAdmin() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  void _navigateToUser() {
    AuthService().loginAsGuest();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgBeige,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    _buildLogo(),
                    const SizedBox(height: 32),
                    // Petit ajout visuel pour le style
                    Text(
                      "Welcome to",
                      style: GoogleFonts.poppins(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryGold,
                      ),
                    ),
                    Text(
                      "ROBOCUP 9.0",
                      style: GoogleFonts.poppins(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryGold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Please select your role",
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: AppTheme.textGrey,
                      ),
                    ),
                    const SizedBox(height: 48),

                    // BOUTON ADMIN
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _navigateToAdmin,
                        child: const Text('Admin'),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // BOUTON USER
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton( // Utilisation d'un OutlinedButton pour varier le style
                        onPressed: _navigateToUser,
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: AppTheme.primaryGold),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text(
                          'User / Guest',
                          style: TextStyle(color: AppTheme.primaryGold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _buildLogo() {
  return Container(
    width: 90,
    height: 90,
    decoration: BoxDecoration(
      color: AppTheme.cardWhite,
      shape: BoxShape.circle,
      boxShadow: [
        BoxShadow(
          color: AppTheme.primaryGold.withOpacity(0.3),
          blurRadius: 20,
          spreadRadius: 4,
        ),
      ],
    ),
    child: Center(
      child: ClipOval(
        child: SizedBox(
          width: 85,
          height: 85,
          child: Image.asset(
            'assets/logo.png', // Replace with your actual path
            fit: BoxFit.contain,           // Ensures the image doesn't distort
          ),
        ),
      ),
    ),
  );
}
