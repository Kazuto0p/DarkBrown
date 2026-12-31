import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../main.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'kyc_screen.dart';
import 'more_screens.dart';
import 'wallet_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final u = state.user;
    final t = state.t;
    return ListView(
      padding: EdgeInsets.only(bottom: 120 + MediaQuery.paddingOf(context).bottom),
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 250),
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset('assets/img/sun.webp', fit: BoxFit.cover, alignment: Alignment.topCenter),
              ),
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00FAF6F3), AppColors.ground],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 30, 20, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Avatar(url: u?.profileImage, size: 92),
                      const SizedBox(height: 14),
                      Text(
                        u?.name.isNotEmpty == true ? u!.name : 'Painter',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 20),
                      ),
                      const SizedBox(height: 3),
                      Text('+91 ${u?.phone ?? state.phone}', style: const TextStyle(color: AppColors.mute)),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.fromLTRB(8, 5, 12, 5),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(99), boxShadow: AppTheme.cardShadow),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(state.kycVerified ? Icons.verified_rounded : Icons.hourglass_bottom_rounded, size: 16, color: const Color(0xFF5A3323)),
                            const SizedBox(width: 5),
                            Text(
                              state.kycVerified
                                  ? t('KYC verified')
                                  : (u?.kycPending == '1' ? 'KYC pending' : 'KYC not submitted'),
                              style: const TextStyle(fontSize: 12.5, color: Color(0xFF5A3323)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        _menu(context, [
          (Icons.edit_rounded, t('Edit Profile'), null, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const KycScreen(edit: true)))),
          (Icons.shield_rounded, t('KYC Update'), null, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const KycScreen()))),
          (Icons.list_alt_rounded, t('My Task'), state.tasks.isEmpty ? null : '${state.tasks.length}', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TasksScreen()))),
          (Icons.account_balance_wallet_rounded, t('My Wallet'), inr(u?.cash ?? 0), () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletScreen()))),
        ]),
        _menu(context, [
          (Icons.public_rounded, t('Language'), L10n.langs.firstWhere((l) => l.$1 == state.lang).$2, () => _lang(context)),
          (Icons.history_rounded, t('History'), null, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen()))),
          (Icons.person_add_alt_1_rounded, t('Invite Friends'), null, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReferScreen()))),
        ]),
        _menu(context, [
          (Icons.lock_rounded, t('Privacy & Security'), null, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyScreen()))),
          (Icons.logout_rounded, t('Sign Out'), null, () => _signOut(context)),
          (Icons.delete_outline_rounded, t('Delete Account'), null, () => _delete(context)),
        ], dangerLast: true),
      ],
    );
  }

  Widget _menu(BuildContext context, List<(IconData, String, String?, VoidCallback)> rows, {bool dangerLast = false}) {
    return SoftCard(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++)
            InkWell(
              onTap: rows[i].$4,
              child: Container(
                constraints: const BoxConstraints(minHeight: 62),
                decoration: BoxDecoration(border: i == 0 ? null : const Border(top: BorderSide(color: AppColors.line))),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(13),
                        gradient: const LinearGradient(colors: [Color(0xFFFBEFE6), Color(0xFFF2DDCF)]),
                      ),
                      child: Icon(rows[i].$1, color: dangerLast && i == rows.length - 1 ? AppColors.bad : const Color(0xFF5A3323)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        rows[i].$2,
                        style: TextStyle(fontSize: 14.5, color: dangerLast && i == rows.length - 1 ? AppColors.bad : AppColors.ink),
                      ),
                    ),
                    if (rows[i].$3 != null) Text(rows[i].$3!, style: const TextStyle(color: AppColors.mute, fontSize: 13)),
                    const Icon(Icons.chevron_right_rounded, color: Color(0xFFB19C90)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _lang(BuildContext context) async {
    final state = AppScope.of(context);
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Select Language', style: TextStyle(fontSize: 19)),
            const SizedBox(height: 8),
            ...L10n.langs.map((l) {
              final on = l.$1 == state.lang;
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: ListTile(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  tileColor: on ? AppColors.brown : const Color(0xFFFBF6F2),
                  title: Text(l.$2, style: TextStyle(color: on ? Colors.white : AppColors.ink)),
                  subtitle: l.$1 == 'en' ? null : Text(l.$3, style: TextStyle(color: on ? const Color(0xFFF0DDD2) : AppColors.mute)),
                  onTap: () {
                    state.setLang(l.$1);
                    Navigator.pop(ctx);
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Do you want to sign out of this account?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sign Out')),
        ],
      ),
    );
    if (ok == true && context.mounted) await AppScope.of(context).signOut();
  }

  Future<void> _delete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text('Are you sure you want to delete your account? This action is permanent and cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final state = AppScope.of(context);
    try {
      final json = await state.api.deleteAccount();
      if ('${json['status']}' != '1') {
        showToast(context, '${json['msg'] ?? 'Could not delete account'}');
        return;
      }
      await state.signOut(remote: false);
    } catch (e) {
      if (context.mounted) showToast(context, e.toString());
    }
  }
}
