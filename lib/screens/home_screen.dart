import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/wallet_provider.dart';
import '../theme/app_theme.dart';
import '../utils/service_launcher.dart';
import '../widgets/balance_card.dart';
import '../widgets/service_button.dart';
import '../widgets/transaction_tile.dart';

class HomeScreen extends StatelessWidget {
  /// Lets the home screen switch bottom-bar tabs
  /// (0 = Home, 1 = History, 2 = Inbox, 3 = Profile).
  final ValueChanged<int> onNavigate;

  const HomeScreen({super.key, required this.onNavigate});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    final wallet = context.watch<WalletProvider>();
    final user = wallet.user;
    final topPad = MediaQuery.of(context).padding.top;
    final recent = wallet.recentTransactions;

    void open(ServiceId id) => ServiceLauncher.open(context, id);

    final services = <_Service>[
      _Service(Icons.send_rounded, 'Send Money', () => open(ServiceId.sendMoney)),
      _Service(Icons.add_card_rounded, 'Add Money', () => open(ServiceId.addMoney)),
      _Service(Icons.payments_rounded, 'Cash Out', () => open(ServiceId.cashOut)),
      _Service(Icons.phone_android_rounded, 'Mobile Recharge', () => open(ServiceId.recharge)),
      _Service(Icons.storefront_rounded, 'Payment', () => open(ServiceId.payment)),
      _Service(Icons.receipt_long_rounded, 'Pay Bill', () => open(ServiceId.payBill)),
      _Service(Icons.qr_code_scanner_rounded, 'QR Payment', () => open(ServiceId.qrPayment)),
      _Service(Icons.history_rounded, 'Transaction History', () => onNavigate(1)),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            // ---------- Header + overlapping balance card ----------
            Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: topPad + 150,
                  child: Container(
                    padding: EdgeInsets.fromLTRB(16, topPad + 12, 8, 0),
                    decoration: const BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius:
                          BorderRadius.vertical(bottom: Radius.circular(32)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: () => onNavigate(3),
                          child: Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.6),
                                  width: 2),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              user?.initial ?? 'U',
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _greeting(),
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.8),
                                    fontSize: 12.5,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  user?.name ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Stack(
                          children: [
                            IconButton(
                              onPressed: () => onNavigate(2),
                              icon: const Icon(Icons.notifications_rounded,
                                  color: Colors.white, size: 26),
                            ),
                            if (wallet.transactions.isNotEmpty)
                              Positioned(
                                right: 11,
                                top: 10,
                                child: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFC857),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: AppColors.primary, width: 1.5),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(16, topPad + 82, 16, 0),
                  child: BalanceCard(
                    balance: wallet.balance,
                    hidden: wallet.hideBalance,
                    phone: user?.phone ?? '',
                    onToggle: wallet.toggleHideBalance,
                  ),
                ),
              ],
            ),

            // ---------- Services grid ----------
            const SizedBox(height: 22),
            const _SectionTitle(title: 'Services'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: services.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisExtent: 108,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 6,
                ),
                itemBuilder: (_, i) => ServiceButton(
                  icon: services[i].icon,
                  label: services[i].label,
                  onTap: services[i].onTap,
                ),
              ),
            ),

            // ---------- Promo carousel ----------
            const SizedBox(height: 8),
            const _SectionTitle(title: 'Offers for you'),
            const _PromoCarousel(),

            // ---------- Recent transactions ----------
            const SizedBox(height: 22),
            _SectionTitle(
              title: 'Recent Transactions',
              actionLabel: 'See all',
              onAction: () => onNavigate(1),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppTheme.softShadow,
              ),
              child: recent.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(28),
                      child: Center(
                        child: Text(
                          'No transactions yet',
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                      ),
                    )
                  : Column(
                      children: [
                        for (int i = 0; i < recent.length; i++) ...[
                          TransactionTile(tx: recent[i]),
                          if (i != recent.length - 1)
                            const Divider(
                              height: 1,
                              indent: 72,
                              endIndent: 14,
                              color: AppColors.border,
                            ),
                        ],
                      ],
                    ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _Service {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  _Service(this.icon, this.label, this.onTap);
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _SectionTitle({required this.title, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 12, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
                color: AppColors.textMain,
              ),
            ),
          ),
          if (actionLabel != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                minimumSize: Size.zero,
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              ),
              child: Text(actionLabel!),
            ),
        ],
      ),
    );
  }
}

// ======================================================================
//  Promo carousel (auto-slides every 4 seconds)
// ======================================================================
class _PromoData {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;
  const _PromoData(this.title, this.subtitle, this.icon, this.colors);
}

class _PromoCarousel extends StatefulWidget {
  const _PromoCarousel();

  @override
  State<_PromoCarousel> createState() => _PromoCarouselState();
}

class _PromoCarouselState extends State<_PromoCarousel> {
  static const _promos = [
    _PromoData(
      '5% Cashback',
      'Add money from your bank card\nand get cashback up to ৳100',
      Icons.savings_rounded,
      [Color(0xFF7046B8), Color(0xFF9274CF)],
    ),
    _PromoData(
      'Recharge & Win',
      'Top up any operator and enter\nthe weekly lucky draw',
      Icons.card_giftcard_rounded,
      [Color(0xFF3F3FA8), Color(0xFF6E6FD8)],
    ),
    _PromoData(
      'Pay Bills Free',
      'Zero service charge on electricity,\ngas and water bills this month',
      Icons.bolt_rounded,
      [Color(0xFF5B3AA0), Color(0xFFB38AE8)],
    ),
  ];

  final PageController _controller = PageController(viewportFraction: 0.92);
  Timer? _timer;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_controller.hasClients) return;
      final next = (_page + 1) % _promos.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 126,
          child: PageView.builder(
            controller: _controller,
            itemCount: _promos.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, i) {
              final p = _promos[i];
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: p.colors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: AppTheme.softShadow,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -14,
                        bottom: -16,
                        child: Icon(p.icon,
                            size: 110, color: Colors.white.withValues(alpha: 0.2)),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              p.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              p.subtitle,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 12.5,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_promos.length, (i) {
            final active = i == _page;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: active ? 20 : 7,
              height: 7,
              decoration: BoxDecoration(
                color: active ? AppColors.primary : AppColors.border,
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        ),
      ],
    );
  }
}