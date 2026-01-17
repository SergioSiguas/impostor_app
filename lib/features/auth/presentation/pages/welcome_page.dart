import 'package:flutter/material.dart';

import '../../../../core/util/responsive.dart';

import '../../../lobby/presentation/pages/lobby_page.dart';
import '../../data/repositories/auth_repository_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  final TextEditingController _nameController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSavedName();
  }

  Future<void> _loadSavedName() async {
    final prefs = await SharedPreferences.getInstance();
    final repo = AuthRepositoryImpl(sharedPreferences: prefs);
    final name = await repo.getUserName();
    if (name != null) {
      _nameController.text = name;
    }
  }

  Future<void> _continue() async {
    if (_nameController.text.trim().isEmpty) return;

    setState(() => _isLoading = true);

    final prefs = await SharedPreferences.getInstance();
    final repo = AuthRepositoryImpl(sharedPreferences: prefs);
    await repo.saveUserName(_nameController.text.trim());

    if (!mounted) return;

    // Navigate to Lobby Selection (To be implemented)
    // For now, we can just print debug or move to next step placeholder
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LobbySelectionPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F111A), // Darker background
      body: Stack(
        children: [
          // Starfield Background
          Positioned.fill(child: CustomPaint(painter: StarfieldPainter())),

          Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(Responsive.wp(6)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Title with Glow Effect
                  Text(
                    'IMPOSTOR',
                    style: TextStyle(
                      fontSize: Responsive.dp(48),
                      fontWeight: FontWeight.w900, // Extra Bold
                      color: const Color(0xFFFF4D6D), // Slightly more vibrant
                      letterSpacing: Responsive.dp(4),
                      shadows: [
                        BoxShadow(
                          color: const Color(0xFFFF4D6D).withOpacity(0.6),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                        BoxShadow(
                          color: const Color(0xFFFF4D6D).withOpacity(0.3),
                          blurRadius: 60,
                          spreadRadius: 20,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: Responsive.hp(1)),
                  Text(
                    "ENCUENTRA AL TRAIDOR",
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: Responsive.dp(14),
                      letterSpacing: 4,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: Responsive.hp(8)),

                  // Login Card
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(Responsive.wp(6)),
                    decoration: BoxDecoration(
                      color: const Color(0xFF151725), // Very dark blue/grey
                      borderRadius: BorderRadius.circular(Responsive.dp(24)),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.08),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(left: Responsive.wp(2)),
                          child: Text(
                            "TU NOMBRE",
                            style: TextStyle(
                              color: Colors.white38,
                              fontSize: Responsive.dp(12),
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                        SizedBox(height: Responsive.hp(1.5)),
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF1E2030,
                            ), // Slightly lighter than card
                            borderRadius: BorderRadius.circular(
                              Responsive.dp(16),
                            ),
                            border: Border.all(
                              color: Colors.white24,
                              width: 1.5,
                            ),
                          ),
                          child: TextField(
                            controller: _nameController,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: Responsive.dp(16),
                              fontWeight: FontWeight.bold,
                            ),
                            decoration: InputDecoration(
                              hintText: "escribe tu nombre",
                              hintStyle: TextStyle(
                                color: Colors.white24,
                                fontSize: Responsive.dp(16),
                                fontWeight: FontWeight.normal,
                              ),
                              prefixIcon: Padding(
                                padding: EdgeInsets.all(Responsive.dp(12)),
                                child: Icon(
                                  Icons.person,
                                  color: Colors.white54,
                                  size: Responsive.dp(24),
                                ),
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: Responsive.wp(4),
                                vertical: Responsive.hp(2),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: Responsive.hp(4)),
                        InkWell(
                          onTap: _isLoading ? null : _continue,
                          borderRadius: BorderRadius.circular(
                            Responsive.dp(16),
                          ),
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              vertical: Responsive.hp(2),
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFFFF4D6D),
                                  Color(0xFFFF8E72),
                                ], // Pink -> Peach/Orange
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              borderRadius: BorderRadius.circular(
                                Responsive.dp(16),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFFFF4D6D,
                                  ).withOpacity(0.4),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: _isLoading
                                ? const Center(
                                    child: SizedBox(
                                      height: 24,
                                      width: 24,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        "CONTINUAR",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: Responsive.dp(18),
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1,
                                        ),
                                      ),
                                      SizedBox(width: Responsive.wp(2)),
                                      Icon(
                                        Icons.arrow_forward,
                                        color: Colors.white,
                                        size: Responsive.dp(24),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: Responsive.hp(8)),
                  Text(
                    "v2.4.1",
                    style: TextStyle(
                      color: Colors.white24,
                      fontSize: Responsive.dp(12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class StarfieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.1);

    // Top section
    canvas.drawCircle(Offset(size.width * 0.2, size.height * 0.15), 1.5, paint);
    canvas.drawCircle(Offset(size.width * 0.8, size.height * 0.1), 1.2, paint);
    canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.05), 1.0, paint);

    // Middle section
    canvas.drawCircle(Offset(size.width * 0.1, size.height * 0.4), 1.0, paint);
    canvas.drawCircle(Offset(size.width * 0.9, size.height * 0.5), 1.3, paint);

    // Bottom section
    canvas.drawCircle(Offset(size.width * 0.3, size.height * 0.8), 1.4, paint);
    canvas.drawCircle(Offset(size.width * 0.7, size.height * 0.9), 1.1, paint);

    // More dust
    final paintFaint = Paint()..color = Colors.white.withOpacity(0.05);
    for (int i = 0; i < 30; i++) {
      double x = (i * 37) % size.width;
      double y = (i * 91) % size.height;
      canvas.drawCircle(Offset(x, y), 0.8, paintFaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
