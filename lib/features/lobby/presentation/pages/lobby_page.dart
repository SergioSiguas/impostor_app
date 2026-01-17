import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../injection_container.dart';
import '../../../../core/util/colors.dart';
import '../../../../core/util/responsive.dart';
import '../cubit/lobby_cubit.dart';
import 'room_lobby_page.dart';

import '../widgets/pattern_painters.dart';
import '../widgets/join_room_dialog.dart';

class LobbySelectionPage extends StatelessWidget {
  const LobbySelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LobbyCubit(roomRepository: sl(), authRepository: sl()),
      child: const LobbyView(),
    );
  }
}

class LobbyView extends StatefulWidget {
  const LobbyView({super.key});

  @override
  State<LobbyView> createState() => _LobbyViewState();
}

class _LobbyViewState extends State<LobbyView> {
  void _showJoinDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => JoinRoomDialog(
        onJoin: (code) {
          context.read<LobbyCubit>().joinRoom(code);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LobbyCubit, LobbyState>(
      listener: (context, state) {
        if (state is LobbyError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        } else if (state is LobbyJoined) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  RoomLobbyPage(roomId: state.roomId, playerId: state.playerId),
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: BlocBuilder<LobbyCubit, LobbyState>(
            builder: (context, state) {
              if (state is LobbyLoading) {
                return const CircularProgressIndicator(
                  color: AppColors.primary,
                );
              }
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: Responsive.wp(6)),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _StylishButton(
                      title: "CREAR SALA",
                      subTitle: "SÉ EL ANFITRIÓN",
                      icon: Icons.add,
                      color: const Color(0xFFFF5F6D),
                      gradientColors: const [
                        Color(0xFFFF5F6D),
                        Color(0xFFFFC371),
                      ],
                      // Gradient inspired by design (Pink/Orange) but using primaryish pinks
                      // Adjusting to match image more closely: Pinkish Red
                      customGradient: const LinearGradient(
                        colors: [
                          Color(0xFFFE4F70),
                          Color(0xFFFA6B8A),
                        ], // Pinkish Red
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      patternPainter: DotsPatternPainter(
                        color: Colors.white.withOpacity(0.1),
                      ),
                      onTap: () => context.read<LobbyCubit>().createRoom(),
                    ),
                    SizedBox(height: Responsive.hp(3)),
                    _StylishButton(
                      title: "UNIRSE A SALA",
                      subTitle: "INGRESA CON CÓDIGO",
                      icon: Icons.login, // Icons.input or arrow_forward
                      iconData: Icons.arrow_forward,
                      color: const Color(0xFF654EA3),
                      customGradient: const LinearGradient(
                        colors: [
                          Color(0xFF8E2DE2),
                          Color(0xFF4A00E0),
                        ], // Purple/Blue
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      patternPainter: GridPatternPainter(
                        color: Colors.black.withOpacity(0.05),
                      ),
                      onTap: () => _showJoinDialog(context),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _StylishButton extends StatelessWidget {
  final String title;
  final String subTitle;
  final IconData? icon;
  final IconData? iconData;
  final Color color;
  final List<Color>? gradientColors;
  final Gradient? customGradient;
  final CustomPainter patternPainter;
  final VoidCallback onTap;

  const _StylishButton({
    required this.title,
    required this.subTitle,
    this.icon,
    this.iconData,
    required this.color,
    this.gradientColors,
    this.customGradient,
    required this.patternPainter,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Responsive.dp(24)),
      child: Container(
        width: double.infinity,
        height: Responsive.hp(25),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Responsive.dp(24)),
          gradient:
              customGradient ??
              LinearGradient(
                colors: gradientColors ?? [color, color.withOpacity(0.8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
          boxShadow: [
            BoxShadow(
              color: (gradientColors?.first ?? color).withOpacity(0.4),
              blurRadius: Responsive.dp(15),
              offset: Offset(0, Responsive.hp(1)),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Responsive.dp(24)),
          child: Stack(
            children: [
              // Pattern
              Positioned.fill(child: CustomPaint(painter: patternPainter)),
              // Content
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.all(Responsive.dp(12)),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon ?? iconData,
                        size: Responsive.dp(32),
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: Responsive.hp(2)),
                    Text(
                      title,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: Responsive.dp(24),
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                    SizedBox(height: Responsive.hp(1)),
                    Text(
                      subTitle,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: Responsive.dp(12),
                        fontWeight: FontWeight.w500,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
