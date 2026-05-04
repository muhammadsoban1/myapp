import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../../../../core/constants/app_colors.dart';
import '../../../../../../../core/constants/app_routes.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fade,
          child: SlideTransition(
            position: _slide,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Logo ──────────────────────────
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Center(
                      child: Text('C',
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          )),
                    ),
                  ),

                  const Spacer(),

                  // ── Heading ───────────────────────
                  const Text(
                    'Cravify mein\nkush aamdeed! 👋',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: AppColors.black,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Apna favourite khana order karo ya apna\nrestaurant platform pe register karo.',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.grey600,
                      height: 1.6,
                    ),
                  ),

                  const Spacer(),

                  // ── Customer Button ───────────────
                  _RoleCard(
                    icon: Icons.person_rounded,
                    title: 'As a Customer',
                    subtitle: 'Apna favourite khana order karo',
                    color: AppColors.primary,
                    bgColor: AppColors.primaryLight,
                    onTap: () => context.push(AppRoutes.customerLogin),
                  ),
                  const SizedBox(height: 14),

                  // ── Seller Button ─────────────────
                  _RoleCard(
                    icon: Icons.store_rounded,
                    title: 'Become a Seller',
                    subtitle: 'Apna restaurant register karo',
                    color: AppColors.sellerGreen,
                    bgColor: AppColors.sellerGreenLight,
                    onTap: () => context.push(AppRoutes.restaurantLogin),
                  ),

                  const SizedBox(height: 32),

                  // ── Admin link ────────────────────
                  Center(
                    child: GestureDetector(
                      onTap: () => context.push(AppRoutes.adminLogin),
                      child: Text(
                        'Admin? Yahan login karo',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.grey400,
                          decoration: TextDecoration.underline,
                          decorationColor: AppColors.grey400,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Role Card Widget ─────────────────────────────
class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Color bgColor;
  final VoidCallback onTap;

  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withOpacity(0.2), width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: Colors.white, size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: color)),
                  const SizedBox(height: 3),
                  Text(subtitle,
                      style: TextStyle(
                          fontSize: 12, color: color.withOpacity(0.65))),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, color: color, size: 16),
          ],
        ),
      ),
    );
  }
}
