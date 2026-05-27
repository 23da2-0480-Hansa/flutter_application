import 'package:flutter/material.dart';

class LogoAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBackButton;
  
  const LogoAppBar({
    super.key,
    this.title = "",
    this.showBackButton = true,
  });

  @override
  Widget build(BuildContext context) {
    const Color primaryGold = Color(0xFFB69B7C);
    const Color secondaryGold = Color(0xFFD4B595);
    const Color darkBrown = Color(0xFF2C1810);

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 2,
      centerTitle: true,
      leading: showBackButton
          ? IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF2C1810)),
              onPressed: () => Navigator.pop(context),
            )
          : null,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 3D Royal Crown Logo
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [primaryGold, secondaryGold],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: primaryGold.withOpacity(0.4),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.workspace_premium,
              size: 22,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
          // 3D ROYAL MART Text
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Color(0xFFD4B595), Color(0xFFB69B7C), Color(0xFF8B6914)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ).createShader(bounds),
            child: Text(
              "ROYAL MART",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 2,
                shadows: [
                  Shadow(
                    blurRadius: 4,
                    color: darkBrown.withOpacity(0.3),
                    offset: const Offset(1, 2),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}