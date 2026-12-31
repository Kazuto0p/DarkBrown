import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../main.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'catalog_screens.dart';
import 'scan_screen.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});
  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  bool loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final state = AppScope.of(context);
      try {
        state.tasks = await state.api.myTasks();
      } catch (_) {}
      if (mounted) setState(() => loading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      body: PageGround(
        child: Column(
          children: [
            PageHeader(title: state.t('My Task')),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : state.tasks.isEmpty
                      ? EmptyState(
                          title: 'Nothing here yet',
                          body: 'Join an offer and your progress shows here.',
                          action: 'Grand Offers',
                          onAction: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OffersScreen())),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                          itemCount: state.tasks.length,
                          itemBuilder: (_, i) {
                            final task = state.tasks[i];
                            final pct = task.percent > 0
                                ? task.percent
                                : (task.points <= 0 ? 0 : task.collected / task.points * 100);
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: GestureDetector(
                                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OfferDetailScreen(offerId: task.id))),
                                child: SoftCard(
                                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 18),
                                  child: Column(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(21),
                                        child: AspectRatio(
                                          aspectRatio: 4 / 3,
                                          child: AppImage(task.image.isEmpty ? 'assets/img/mixer.webp' : task.image),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.fromLTRB(10, 14, 10, 12),
                                        child: Row(
                                          children: [
                                            Expanded(child: Text(task.name, style: const TextStyle(fontSize: 16))),
                                            Text('${pct.round()}%', style: const TextStyle(fontSize: 16)),
                                          ],
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 10),
                                        child: ProgressBar(value: pct.toDouble()),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.fromLTRB(10, 11, 10, 0),
                                        child: Row(
                                          children: [
                                            Text('${nf(task.collected)} / ${nf(task.points)} Points', style: const TextStyle(color: AppColors.mute, fontSize: 13)),
                                            const Spacer(),
                                            Text(task.completed || pct >= 100 ? 'Target reached' : '${nf((task.points - task.collected).clamp(0, task.points))} to go', style: const TextStyle(color: AppColors.mute, fontSize: 13)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
            ),
            if (state.tasks.isNotEmpty)
              Padding(
                padding: EdgeInsets.fromLTRB(20, 8, 20, 16 + MediaQuery.paddingOf(context).bottom),
                child: PrimaryButton(
                  label: 'Scan QR Code',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ScanScreen())),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final query = TextEditingController();
  String filter = 'All';
  bool reverse = false;
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      await AppScope.of(context).loadHistory();
      await AppScope.of(context).refreshProfile();
    } catch (e) {
      error = e.toString();
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  void dispose() {
    query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.user;
    var list = state.history.where((h) {
      if (filter == 'Scans' && !h.isScan) return false;
      if (filter == 'Withdrawals' && !h.isWithdrawal) return false;
      final q = query.text.trim().toLowerCase();
      if (q.isEmpty) return true;
      return '${h.title} ${h.batchCode} ${h.message}'.toLowerCase().contains(q);
    }).toList();
    if (reverse) list = list.reversed.toList();
    final totalCredited = state.history.fold<double>(0, (p, h) => p + (h.isWithdrawal ? 0 : h.credited));
    final withdrawn = state.history.fold<double>(0, (p, h) => p + (h.isWithdrawal ? h.deducted : 0));

    return Scaffold(
      body: PageGround(
        child: Column(
          children: [
            PageHeader(
              title: state.t('History'),
              actions: [
                CircleIconButton(
                  icon: Icons.filter_list_rounded,
                  onTap: () async {
                    final next = await showModalBottomSheet<String>(
                      context: context,
                      builder: (ctx) => Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final f in ['All', 'Scans', 'Withdrawals'])
                            ListTile(title: Text(f), onTap: () => Navigator.pop(ctx, f)),
                        ],
                      ),
                    );
                    if (next != null) setState(() => filter = next);
                  },
                ),
                const SizedBox(width: 8),
                CircleIconButton(icon: Icons.refresh_rounded, onTap: _load),
              ],
            ),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                      children: [
                        SoftCard(
                          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 4),
                          child: Row(
                            children: [
                              _stat('Total Points', nf(user?.points ?? 0)),
                              _stat('Total Credited', nf(totalCredited)),
                              _stat('Withdrawn', '₹${nf(withdrawn)}'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: query,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: 'Search by product or batch code',
                            prefixIcon: const Icon(Icons.search_rounded),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, 10, 4, 8),
                          child: Row(
                            children: [
                              Text('${list.length} Transactions', style: const TextStyle(color: AppColors.mute)),
                              const Spacer(),
                              TextButton(
                                onPressed: () => setState(() => reverse = !reverse),
                                child: const Text('Reverse'),
                              ),
                            ],
                          ),
                        ),
                        if (error != null) Text(error!, style: const TextStyle(color: AppColors.bad)),
                        if (list.isEmpty)
                          EmptyState(title: 'No transactions found', body: 'Try changing your filters', action: 'Refresh', onAction: _load)
                        else
                          SoftCard(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            child: Column(
                              children: [
                                for (var i = 0; i < list.length; i++) _row(list[i], i == 0),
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

  Widget _stat(String label, String value) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(left: 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 12.5, color: AppColors.mute)),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(fontSize: 17)),
          ],
        ),
      ),
    );
  }

  Widget _row(TxnItem h, bool first) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15),
      decoration: BoxDecoration(border: first ? null : const Border(top: BorderSide(color: AppColors.line))),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: SizedBox(
              width: 48,
              height: 48,
              child: h.isWithdrawal
                  ? const ColoredBox(color: Color(0xFFF5F2F0), child: Icon(Icons.account_balance_rounded, color: Color(0xFF5A3323)))
                  : AppImage(h.image.isEmpty ? 'assets/img/p0.webp' : h.image, fit: BoxFit.contain),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(h.isWithdrawal ? 'Cash Withdrawal' : (h.title.isEmpty ? (h.inviteCode.isEmpty ? 'Wallet credit' : 'Referral reward') : h.title)),
                Text(
                  h.isWithdrawal ? '${h.status == '1' ? 'Paid' : 'Requested'}, ${h.date}' : '${h.batchCode}${h.batchCode.isEmpty ? '' : ', '}${h.date}',
                  style: const TextStyle(color: AppColors.mute, fontSize: 12.5),
                ),
              ],
            ),
          ),
          Text(
            h.isWithdrawal ? '−${inr(h.deducted)}' : '+${nf(h.credited)}',
            style: const TextStyle(fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class ReferScreen extends StatefulWidget {
  const ReferScreen({super.key});
  @override
  State<ReferScreen> createState() => _ReferScreenState();
}

class _ReferScreenState extends State<ReferScreen> {
  String points = '1';
  String cash = '1';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final state = AppScope.of(context);
      try {
        await state.loadInvite();
        final rewards = await state.api.getReferralRewards();
        if ('${rewards['status']}' == '1') {
          points = '${rewards['points'] ?? points}';
          cash = '${rewards['cash'] ?? cash}';
        } else if (state.inviteOffers.isNotEmpty) {
          points = state.inviteOffers.first.points.toString();
          cash = state.inviteOffers.first.cash.toString();
        }
      } catch (_) {}
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final code = state.user?.invitationCode ?? '';
    return Scaffold(
      body: PageGround(
        child: Column(
          children: [
            PageHeader(title: state.t('Refer & Earn')),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: AspectRatio(aspectRatio: 1.6, child: Image.asset('assets/img/painter.webp', fit: BoxFit.cover)),
                  ),
                  const SizedBox(height: 24),
                  const Text('Invite Friends & Earn', style: TextStyle(fontSize: 23)),
                  const SizedBox(height: 6),
                  const Text('Share your referral code with friends and earn rewards when they join!', style: TextStyle(color: Color(0xFF604E45), height: 1.6)),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
                    decoration: BoxDecoration(gradient: AppTheme.gradient, borderRadius: BorderRadius.circular(22)),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Your Referral Code', style: TextStyle(color: Color(0xFFEBD6CA), fontSize: 12.5)),
                              Text(code.isEmpty ? '—' : code, style: const TextStyle(color: Colors.white, fontSize: 21, letterSpacing: 1.2)),
                            ],
                          ),
                        ),
                        CircleIconButton(
                          icon: Icons.copy_rounded,
                          onTap: () async {
                            await Clipboard.setData(ClipboardData(text: code));
                            if (context.mounted) showToast(context, 'Copied');
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _shareBtn(Icons.chat_rounded, 'WhatsApp', () => _whatsapp(code))),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _shareBtn(Icons.copy_rounded, 'Copy', () async {
                          await Clipboard.setData(ClipboardData(text: code));
                          if (context.mounted) showToast(context, 'Copied');
                        }),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: _shareBtn(Icons.share_rounded, 'Share', () => _whatsapp(code))),
                    ],
                  ),
                  const SizedBox(height: 30),
                  const Text('Referral Rewards', style: TextStyle(fontSize: 16.5)),
                  const SizedBox(height: 12),
                  SoftCard(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                    child: Column(
                      children: [
                        _kv('Each Referral', '₹$cash Cash'),
                        _kv('Referral Bonus', '$points Points'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  const Text('How It Works', style: TextStyle(fontSize: 16.5)),
                  const SizedBox(height: 12),
                  SoftCard(
                    child: Column(
                      children: [
                        _step(Icons.share_rounded, 'Share Your Code', 'Share your unique referral code with friends via WhatsApp or other apps.'),
                        _step(Icons.person_add_alt_1_rounded, 'Friend Joins', 'Your friend downloads the app and enters your referral code during signup.'),
                        _step(Icons.stars_rounded, 'Earn Rewards', 'You earn points and cash rewards for every successful referral!'),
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

  Widget _shareBtn(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: SoftCard(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF5A3323)),
            const SizedBox(height: 9),
            Text(label, style: const TextStyle(fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _kv(String a, String b) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(children: [Expanded(child: Text(a, style: const TextStyle(color: AppColors.mute))), Text(b)]),
    );
  }

  Widget _step(IconData icon, String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(13), gradient: const LinearGradient(colors: [Color(0xFFFBEFE6), Color(0xFFF2DDCF)])),
            child: Icon(icon, color: const Color(0xFF5A3323), size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
                Text(body, style: const TextStyle(color: AppColors.mute, fontSize: 13.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _whatsapp(String code) async {
    final text = Uri.encodeComponent('Join me on the Dark Brown app. My code is $code');
    final uri = Uri.parse('https://wa.me/?text=$text');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageGround(
        child: Column(
          children: [
            const PageHeader(title: 'Privacy & Security'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: const [
                  SoftCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Welcome to Dark Brown. We value your privacy and are committed to protecting the personal information shared with us. By using this app, you agree to the collection and use of information in accordance with this policy.'),
                        SizedBox(height: 22),
                        Text('Information we collect', style: TextStyle(fontSize: 16)),
                        SizedBox(height: 6),
                        Text('Your name, mobile number, email, address, KYC documents, bank details, the product codes you scan, and the location of each scan.'),
                        SizedBox(height: 22),
                        Text('How we use it', style: TextStyle(fontSize: 16)),
                        SizedBox(height: 6),
                        Text('To verify your account, add points and cash to your wallet, process withdrawals, deliver rewards, and check where product codes are used.'),
                        SizedBox(height: 22),
                        Text('Your choices', style: TextStyle(fontSize: 16)),
                        SizedBox(height: 6),
                        Text('You can delete your account at any time from your profile.'),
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
