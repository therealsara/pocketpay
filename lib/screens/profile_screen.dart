import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/wallet_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'login_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _push(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Log out?',
            style: TextStyle(fontWeight: FontWeight.w800)),
        content: const Text(
          'You will need your mobile number and PIN to log in again.',
          style: TextStyle(color: AppColors.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );

    if (yes == true && context.mounted) {
      context.read<WalletProvider>().logout();
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final wallet = context.watch<WalletProvider>();
    final user = wallet.user;
    final topPad = MediaQuery.of(context).padding.top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            // ---------- Header ----------
            Container(
              padding: EdgeInsets.only(top: topPad + 24, bottom: 30),
              decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(36)),
              ),
              child: Column(
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.5), width: 4),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      user?.initial ?? 'U',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 38,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    user?.name ?? '',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.phone ?? '',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.verified_rounded,
                            color: Colors.white, size: 15),
                        SizedBox(width: 6),
                        Text('Verified Account',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ---------- Account info ----------
            const SizedBox(height: 20),
            const _Heading('Account Information'),
            _Card(children: [
              _InfoRow(Icons.person_rounded, 'Full Name', user?.name ?? ''),
              _InfoRow(
                  Icons.phone_android_rounded, 'Mobile Number', user?.phone ?? ''),
              _InfoRow(
                Icons.account_balance_wallet_rounded,
                'Wallet Balance',
                wallet.hideBalance
                    ? '৳ ••••••'
                    : Formatters.currency(wallet.balance),
              ),
              _InfoRow(
                Icons.calendar_month_rounded,
                'Member Since',
                user == null ? '' : Formatters.date(user.createdAt),
                last: true,
              ),
            ]),

            // ---------- Menu ----------
            const SizedBox(height: 20),
            const _Heading('More'),
            _Card(children: [
              _MenuTile(
                icon: Icons.settings_rounded,
                label: 'Account Settings',
                onTap: () => _push(context, const SettingsScreen()),
              ),
              _MenuTile(
                icon: Icons.lock_reset_rounded,
                label: 'Change PIN',
                onTap: () => _push(context, const ChangePinScreen()),
              ),
              _MenuTile(
                icon: Icons.support_agent_rounded,
                label: 'Help & Support',
                onTap: () => _push(context, const HelpSupportScreen()),
              ),
              _MenuTile(
                icon: Icons.info_rounded,
                label: 'About PocketPay',
                onTap: () => _push(context, const AboutScreen()),
                last: true,
              ),
            ]),

            // ---------- Logout ----------
            const SizedBox(height: 20),
            _Card(children: [
              _MenuTile(
                icon: Icons.logout_rounded,
                label: 'Log Out',
                color: AppColors.error,
                showArrow: false,
                onTap: () => _confirmLogout(context),
                last: true,
              ),
            ]),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  final String text;
  const _Heading(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
        child: Text(
          text,
          style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
        ),
      );
}

class _Card extends StatelessWidget {
  final List<Widget> children;
  const _Card({required this.children});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppTheme.softShadow,
        ),
        child: Column(children: children),
      );
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool last;
  const _InfoRow(this.icon, this.label, this.value, {this.last = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(icon, color: AppColors.secondary, size: 22),
              const SizedBox(width: 14),
              Text(label,
                  style: const TextStyle(
                      color: AppColors.textMuted, fontSize: 13.5)),
              const Spacer(),
              Text(value,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13.5)),
            ],
          ),
        ),
        if (!last)
          const Divider(
              height: 1, indent: 52, endIndent: 16, color: AppColors.border),
      ],
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;
  final bool showArrow;
  final bool last;

  const _MenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AppColors.primary,
    this.showArrow = true,
    this.last = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                      color: color == AppColors.error
                          ? AppColors.error
                          : AppColors.textMain,
                    ),
                  ),
                ),
                if (showArrow)
                  const Icon(Icons.chevron_right_rounded,
                      color: AppColors.textMuted),
              ],
            ),
          ),
        ),
        if (!last)
          const Divider(
              height: 1, indent: 68, endIndent: 16, color: AppColors.border),
      ],
    );
  }
}