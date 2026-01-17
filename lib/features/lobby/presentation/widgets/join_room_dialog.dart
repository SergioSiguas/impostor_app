import 'package:flutter/material.dart';
import '../../../../core/util/colors.dart';
import '../../../../core/util/responsive.dart';

class JoinRoomDialog extends StatefulWidget {
  final Function(String) onJoin;

  const JoinRoomDialog({super.key, required this.onJoin});

  @override
  State<JoinRoomDialog> createState() => _JoinRoomDialogState();
}

class _JoinRoomDialogState extends State<JoinRoomDialog> {
  final TextEditingController _codeController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Responsive.dp(24)),
      ),
      elevation: 10,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Responsive.wp(6),
          vertical: Responsive.hp(4),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Ingresa el código",
              style: TextStyle(
                color: Colors.white,
                fontSize: Responsive.dp(22),
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: Responsive.hp(1)),
            Text(
              "Únete a tus amigos",
              style: TextStyle(
                color: Colors.white54,
                fontSize: Responsive.dp(14),
              ),
            ),
            SizedBox(height: Responsive.hp(4)),
            // Pill-shaped Text Field
            Container(
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(Responsive.dp(30)),
                border: Border.all(color: Colors.white24),
              ),
              child: TextField(
                controller: _codeController,
                style: const TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  hintText: "CÓDIGO",
                  hintStyle: const TextStyle(
                    color: Colors.white24,
                    letterSpacing: 2,
                  ),
                  prefixIcon: const Icon(Icons.vpn_key, color: Colors.white54),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: Responsive.wp(4),
                    vertical: Responsive.hp(1.5),
                  ),
                ),
                onSubmitted: (value) {
                  if (value.isNotEmpty) {
                    widget.onJoin(value);
                    Navigator.pop(context);
                  }
                },
              ),
            ),
            SizedBox(height: Responsive.hp(4)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    "Cancelar",
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: Responsive.dp(16),
                    ),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary, // Pink/Red
                    padding: EdgeInsets.symmetric(
                      horizontal: Responsive.wp(8),
                      vertical: Responsive.hp(1.5),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Responsive.dp(30)),
                    ),
                    elevation: 5,
                  ),
                  onPressed: () {
                    if (_codeController.text.isNotEmpty) {
                      widget.onJoin(_codeController.text);
                      Navigator.pop(context);
                    }
                  },
                  child: Text(
                    "Entrar",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: Responsive.dp(16),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
