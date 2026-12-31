import 'package:material_ui/material_ui.dart';

import '../api/api_client.dart';
import '../main.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});
  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final amount = TextEditingController();
  final message = TextEditingController();
  bool busy = false;
  String? error;

  @override
  void dispose() {
    amount.dispose();
    message.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final state = AppScope.of(context);
    final cash = state.user?.cash ?? 0;
    final n = double.tryParse(amount.text.trim()) ?? 0;
    if (n <= 0) {
      setState(() => error = 'Enter amount');
      return;
    }
    if (n > cash) {
      setState(() => error = 'That is more than your balance');
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final json = await state.api.cashWithdrawal(n.toStringAsFixed(2), message.text.trim());
      if (!apiOk(json)) {
        setState(() => error = apiMsg(json));
        return;
      }
      await state.refreshProfile();
      if (!mounted) return;
      await showWinDialog(context, title: 'Withdrawal requested', body: '${inr(n)}\nYou can follow it in History.');
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.user;
    final t = state.t;
    return Scaffold(
      body: PageGround(
        child: Column(
          children: [
            PageHeader(title: t('My Wallet')),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  WalletCard(cash: user?.cash ?? 0, points: user?.points ?? 0, big: true, pointsLabel: t('Points')),
                  SoftCard(
                    margin: const EdgeInsets.only(top: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(13),
                                gradient: const LinearGradient(colors: [Color(0xFFFBEFE6), Color(0xFFF2DDCF)]),
                              ),
                              child: const Icon(Icons.south_west_rounded, color: Color(0xFF5A3323)),
                            ),
                            const SizedBox(width: 14),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(t('Cash Withdrawal'), style: const TextStyle(fontSize: 16)),
                                const Text('Withdraw your cash balance', style: TextStyle(color: AppColors.mute, fontSize: 12.5)),
                              ],
                            ),
                          ],
                        ),
                        Container(
                          margin: const EdgeInsets.only(top: 18),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: const LinearGradient(colors: [Color(0xFFFBEFE6), Color(0xFFF2DDCF)]),
                          ),
                          child: Row(
                            children: [
                              const Expanded(child: Text('Available Balance', style: TextStyle(color: Color(0xFF5A3323)))),
                              Text(inr(user?.cash ?? 0), style: const TextStyle(fontSize: 17)),
                            ],
                          ),
                        ),
                        AppField(label: 'Amount to Withdraw', controller: amount, keyboardType: TextInputType.number, hint: '0'),
                        if (error != null) Text(error!, style: const TextStyle(color: AppColors.bad, fontSize: 13)),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          children: [
                            for (final n in [100, 200])
                              ActionChip(label: Text('₹$n'), onPressed: () => setState(() => amount.text = '$n')),
                            ActionChip(label: const Text('All'), onPressed: () => setState(() => amount.text = (user?.cash ?? 0).toStringAsFixed(0))),
                          ],
                        ),
                        AppField(label: 'Message (Optional)', controller: message, maxLines: 2),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            const Icon(Icons.account_balance_rounded, size: 18, color: AppColors.mute),
                            const SizedBox(width: 11),
                            const Text('Bank Details', style: TextStyle(color: AppColors.mute)),
                            const Spacer(),
                            Text(
                              user?.bank.isNotEmpty == true ? '${user!.bank}  ${user.maskedAccount}' : 'Add bank details in KYC',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        PrimaryButton(label: t('Request Withdrawal'), busy: busy, onTap: submit),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
