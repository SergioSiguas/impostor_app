// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../../../../core/util/colors.dart';
import '../../../../core/util/responsive.dart';

class GameRoundResultPage extends StatefulWidget {
  final String message;
  final bool isElimination;
  final VoidCallback onContinue;

  const GameRoundResultPage({
    super.key,
    required this.message,
    required this.isElimination,
    required this.onContinue,
  });

  @override
  State<GameRoundResultPage> createState() => _GameRoundResultPageState();
}

class _GameRoundResultPageState extends State<GameRoundResultPage> {
  int _countdown = 3;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  void _startCountdown() async {
    while (_countdown > 0) {
      if (!mounted) return;
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        setState(() {
          _countdown--;
        });
      }
    }
    if (mounted) {
      widget.onContinue();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(Responsive.wp(6)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                widget.isElimination
                    ? Icons.cancel_outlined
                    : Icons.info_outline,
                size: Responsive.dp(100),
                color: widget.isElimination
                    ? Colors.redAccent
                    : Colors.blueAccent,
              ),
              SizedBox(height: Responsive.hp(3)),
              Text(
                "RESULTADO",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: Responsive.dp(20),
                  letterSpacing: 2,
                ),
              ),
              SizedBox(height: Responsive.hp(2)),
              Text(
                widget.message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: Responsive.dp(28),
                  fontWeight: FontWeight.bold,
                  height: 1.3,
                ),
              ),
              SizedBox(height: Responsive.hp(8)),
              SizedBox(
                width: Responsive.wp(60),
                height: Responsive.hp(6),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Responsive.dp(25)),
                    ),
                  ),
                  onPressed: widget.onContinue,
                  child: Text(
                    "CONTINUAR ($_countdown)",
                    style: TextStyle(
                      fontSize: Responsive.dp(16),
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
