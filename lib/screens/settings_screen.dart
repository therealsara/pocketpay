import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/wallet_provider.dart';
import '../services/wallet_service.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/form_page.dart';
import '../widgets/pocketpay_logo.dart';
import '../widgets/primary_button.dart';

// ======================================================================
//  Small shared helpers for this file
// ======================================================================
class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
        child: Text(
          text.toUpperCase(),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: AppColors.secondary,
            letterSpacing: 0.8,
          ),
        ),
      );
}

class _Group extends StatelessWidget {
  final List<Widget> children;
  const _Group({required this.children});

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

// ======================================================================
//  1) SETTINGS
// ======================================================================
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true; // simulated

  void _msg(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final wallet = context.watch<WalletProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Account Settings')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          const _SectionLabel('Security'),
          _Group(children: [
            ListTile(
              leading: const Icon(Icons.lock_reset_rounded,
                  color: AppColors.primary),
              title: const Text('Change PIN',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('Update your 5-digit PIN'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ChangePinScreen()),
              ),
            ),
          ]),
          const _SectionLabel('Preferences'),
          _Group(children: [
            SwitchListTile(
              secondary: const Icon(Icons.visibility_off_rounded,
                  color: AppColors.primary),
              title: const Text('Hide balance',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('Hide your balance on the home screen'),
              value: wallet.hideBalance,
              activeThumbColor: AppColors.primary,
              onChanged: (_) => wallet.toggleHideBalance(),
            ),
            const Divider(height: 1, indent: 16, endIndent: 16),
            SwitchListTile(
              secondary: const Icon(Icons.notifications_active_rounded,
                  color: AppColors.primary),
              title: const Text('Transaction alerts',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('Show alerts in your Inbox (simulated)'),
              value: _notifications,
              activeThumbColor: AppColors.primary,
              onChanged: (v) {
                setState(() => _notifications = v);
                _msg(v ? 'Transaction alerts on' : 'Transaction alerts off');
              },
            ),
            const Divider(height: 1, indent: 16, endIndent: 16),
            ListTile(
              leading:
                  const Icon(Icons.language_rounded, color: AppColors.primary),
              title: const Text('Language',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('English'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _msg('Bangla language support is coming soon'),
            ),
            const Divider(height: 1, indent: 16, endIndent: 16),
            const ListTile(
              leading:
                  Icon(Icons.currency_exchange_rounded, color: AppColors.primary),
              title: Text('Currency',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('Bangladeshi Taka (BDT, ৳)'),
            ),
          ]),
          const _SectionLabel('Account'),
          _Group(children: [
            ListTile(
              leading: const Icon(Icons.phone_android_rounded,
                  color: AppColors.primary),
              title: const Text('Registered number',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(wallet.user?.phone ?? ''),
            ),
          ]),
        ],
      ),
    );
  }
}

// ======================================================================
//  2) CHANGE PIN
// ======================================================================
class ChangePinScreen extends StatefulWidget {
  const ChangePinScreen({super.key});

  @override
  State<ChangePinScreen> createState() => _ChangePinScreenState();
}

class _ChangePinScreenState extends State<ChangePinScreen> {
  final _formKey = GlobalKey<FormState>();
  final _oldCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _oldCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      await Future.delayed(const Duration(milliseconds: 700));
      if (!mounted) return;
      await context
          .read<WalletProvider>()
          .changePin(_oldCtrl.text, _newCtrl.text);
      if (!mounted) return;
      setState(() => _loading = false);
      await _successDialog();
      if (mounted) Navigator.pop(context);
    } on WalletException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: AppColors.error),
      );
    }
  }

  Future<void> _successDialog() {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 12),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_rounded,
                  size: 54, color: AppColors.success),
            ),
            const SizedBox(height: 18),
            const Text('PIN Changed',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text(
              'Your PIN has been updated successfully. '
              'Use the new PIN for your next login and transactions.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: AppColors.textMuted, fontSize: 14, height: 1.5),
            ),
          ],
        ),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        actions: [
          PrimaryButton(label: 'Done', onPressed: () => Navigator.pop(ctx)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'Change PIN',
      formKey: _formKey,
      showBalance: false,
      children: [
        const Text(
          'Choose a new 5-digit PIN. Never share your PIN with anyone.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 13.5),
        ),
        const SizedBox(height: 20),
        CustomTextField(
          label: 'Current PIN',
          hint: 'Enter current PIN',
          controller: _oldCtrl,
          keyboardType: TextInputType.number,
          isPassword: true,
          prefixIcon: Icons.lock_outline_rounded,
          maxLength: Validators.pinLength,
          textInputAction: TextInputAction.next,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          validator: Validators.pin,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'New PIN',
          hint: 'Enter new 5-digit PIN',
          controller: _newCtrl,
          keyboardType: TextInputType.number,
          isPassword: true,
          prefixIcon: Icons.lock_rounded,
          maxLength: Validators.pinLength,
          textInputAction: TextInputAction.next,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          validator: (v) {
            final basic = Validators.pin(v);
            if (basic != null) return basic;
            if (v == _oldCtrl.text) {
              return 'New PIN must be different from current PIN';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'Confirm New PIN',
          hint: 'Re-enter new PIN',
          controller: _confirmCtrl,
          keyboardType: TextInputType.number,
          isPassword: true,
          prefixIcon: Icons.lock_rounded,
          maxLength: Validators.pinLength,
          textInputAction: TextInputAction.done,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          validator: (v) => Validators.confirmPin(v, _newCtrl.text),
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          label: 'Update PIN',
          isLoading: _loading,
          onPressed: _submit,
        ),
      ],
    );
  }
}

// ======================================================================
//  3) HELP & SUPPORT
// ======================================================================
class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const _faqs = [
    [
      'How do I send money?',
      'Tap Send Money on the home screen, enter the recipient number and '
          'amount, confirm the details and enter your PIN.'
    ],
    [
      'Are there any charges?',
      'Send Money, Add Money, Recharge, Payment and Bill Pay are free. '
          'Cash Out has a 1.85% fee that is shown before you confirm.'
    ],
    [
      'What if my balance is too low?',
      'The transaction is declined and a failed record is saved in your '
          'history. Add money to your wallet and try again.'
    ],
    [
      'I entered the wrong PIN. What now?',
      'You have 3 attempts for each transaction. After that, the '
          'transaction is cancelled and you can start again.'
    ],
    [
      'How do I change my PIN?',
      'Go to Profile > Change PIN, enter your current PIN and choose a '
          'new 5-digit PIN.'
    ],
    [
      'Is this real money?',
      'No. PocketPay is an academic demo. All balances and transactions '
          'are simulated and stored only on this device.'
    ],
  ];

  void _msg(BuildContext context, String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Widget _contact(
      BuildContext context, IconData icon, String title, String value) {
    return ListTile(
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppColors.primary),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(value),
      onTap: () {
        Clipboard.setData(ClipboardData(text: value));
        _msg(context, '$title copied (demo contact)');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Help & Support')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          const _SectionLabel('Contact us'),
          _Group(children: [
            _contact(context, Icons.call_rounded, 'Helpline', '16999'),
            const Divider(height: 1, indent: 70, endIndent: 16),
            _contact(context, Icons.email_rounded, 'Email',
                'support@pocketpay.demo'),
          ]),
          const _SectionLabel('Frequently asked questions'),
          _Group(
            children: [
              for (int i = 0; i < _faqs.length; i++) ...[
                Theme(
                  data: Theme.of(context)
                      .copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                    childrenPadding:
                        const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    iconColor: AppColors.primary,
                    collapsedIconColor: AppColors.textMuted,
                    expandedAlignment: Alignment.centerLeft,
                    title: Text(_faqs[i][0],
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                    children: [
                      Text(
                        _faqs[i][1],
                        style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 13.5,
                            height: 1.5),
                      ),
                    ],
                  ),
                ),
                if (i != _faqs.length - 1)
                  const Divider(height: 1, indent: 16, endIndent: 16),
              ],
            ],
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 20, 24, 0),
            child: Text(
              'Contact details above are placeholders for the academic demo.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================================
//  4) ABOUT
// ======================================================================
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('About PocketPay')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 28, 16, 40),
        children: [
          const Center(child: PocketPayLogo(size: 96, onDark: false)),
          const SizedBox(height: 20),
          const Center(
            child: Text(
              'PocketPay',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 4),
          const Center(
            child: Text(
              'Your money, in your pocket',
              style: TextStyle(color: AppColors.textMuted),
            ),
          ),
          const SizedBox(height: 4),
          const Center(
            child: Text(
              'Version 1.0.0',
              style: TextStyle(color: AppColors.secondary, fontSize: 12.5),
            ),
          ),
          const SizedBox(height: 26),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(20),
              boxShadow: AppTheme.softShadow,
            ),
            child: const Text(
              'PocketPay is a mobile wallet application built with Flutter '
              'as a university project for the Mobile Application '
              'Development course.\n\n'
              'It demonstrates the typical flow of a mobile financial '
              'service: login, wallet balance, send money, add money, cash '
              'out, mobile recharge, merchant payment, bill payment, QR '
              'payment and transaction history.\n\n'
              'All transactions are simulated and stored locally on your '
              'device. No real money, bank account or payment gateway is '
              'involved.',
              style: TextStyle(
                  fontSize: 13.5, height: 1.55, color: AppColors.textMain),
            ),
          ),
          const SizedBox(height: 14),
          _Group(children: const [
            ListTile(
              leading: Icon(Icons.code_rounded, color: AppColors.primary),
              title: Text('Built with',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('Flutter, Dart, Provider, SharedPreferences'),
            ),
            Divider(height: 1, indent: 16, endIndent: 16),
            ListTile(
              leading: Icon(Icons.school_rounded, color: AppColors.primary),
              title: Text('Purpose',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('Academic demonstration only'),
            ),
            Divider(height: 1, indent: 16, endIndent: 16),
            ListTile(
              leading: Icon(Icons.brush_rounded, color: AppColors.primary),
              title: Text('Branding',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('Original PocketPay logo and design'),
            ),
          ]),
        ],
      ),
    );
  }
}