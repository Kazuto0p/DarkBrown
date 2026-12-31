import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../main.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'catalog_screens.dart';
import 'more_screens.dart';
import 'profile_screen.dart';
import 'scan_screen.dart';
import 'wallet_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final t = state.t;
    final user = state.user;
    return RefreshIndicator(
      onRefresh: state.loadHome,
      child: ListView(
        padding: EdgeInsets.only(bottom: 120 + MediaQuery.paddingOf(context).bottom),
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 12, 20, 0),
            child: Row(
              children: [
                SvgPicture.asset('assets/img/logo-s.svg', height: 36),
                const Spacer(),
                CircleIconButton(
                  icon: Icons.history_rounded,
                  tooltip: t('History'),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen())),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (routeContext) => Scaffold(
                        body: PageGround(
                          child: Stack(
                            children: [
                              const ProfileScreen(),
                              Positioned(
                                top: MediaQuery.paddingOf(routeContext).top + 6,
                                left: 14,
                                child: CircleIconButton(
                                  icon: Icons.arrow_back_rounded,
                                  tooltip: 'Back',
                                  onTap: () => Navigator.maybePop(routeContext),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  child: Avatar(url: user?.profileImage),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 26, 20, 16),
            child: Text('${t('Hello')}, ${user?.firstName ?? ''}', style: const TextStyle(fontSize: 24)),
          ),
          if (!state.kycVerified)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: SoftCard(
                child: Text(
                  user?.message.isNotEmpty == true ? user!.message : 'Please update your KYC details.',
                  style: const TextStyle(color: Color(0xFF5A3323), height: 1.5),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: WalletCard(
              cash: user?.cash ?? 0,
              points: user?.points ?? 0,
              walletLabel: t('My Wallet'),
              cashLabel: t('Instant Cash'),
              pointsLabel: t('Points'),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletScreen())),
              onWithdraw: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletScreen())),
              onEarn: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ScanScreen())),
            ),
          ),
          SectionTitle(t('Paint for every surface'), action: t('View All'), onAction: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const ProductsScreen()));
          }),
          SizedBox(
            height: 148,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: _surfaces(state.categories).length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) {
                final c = _surfaces(state.categories)[i];
                return GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductsScreen(initialCatId: c.id.isEmpty ? null : c.id))),
                  child: SizedBox(
                    width: 104,
                    child: Column(
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              gradient: const LinearGradient(colors: [Color(0xFFFBF6F2), Color(0xFFF3E4DA)]),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: AppImage(surfaceArt(c.name), fit: BoxFit.contain),
                            ),
                          ),
                        ),
                        const SizedBox(height: 9),
                        Text(c.name, textAlign: TextAlign.center, maxLines: 2, style: const TextStyle(fontSize: 13.5)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (state.tasks.isNotEmpty) ...[
            SectionTitle(t('Active Tasks'), action: t('View All'), onAction: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const TasksScreen()));
            }),
            ...state.tasks.take(3).map((task) => Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: _taskTile(context, task),
                )),
          ],
          SectionTitle(t('Grand Offers'), action: t('View All'), onAction: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const OffersScreen()));
          }),
          if (state.offers.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: SoftCard(
                child: Text(
                  'No offers available right now.',
                  style: TextStyle(color: AppColors.mute),
                ),
              ),
            )
          else
            SizedBox(
              height: 250,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: state.offers.length,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (_, i) {
                  final o = state.offers[i];
                  return GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OfferDetailScreen(offerId: o.id))),
                    child: Container(
                      width: MediaQuery.sizeOf(context).width - 60,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(26), boxShadow: AppTheme.cardShadow),
                      child: Column(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: AppImage(o.image, fallback: offerArt(o.name), width: double.infinity),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(10, 12, 10, 8),
                            child: Row(
                              children: [
                                Expanded(child: Text(o.name, style: const TextStyle(fontSize: 14.5))),
                                Text('${nf(o.points)} ${t('Points')}', style: const TextStyle(color: AppColors.vmt, fontSize: 13)),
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
          const SectionTitle('Purchase Simplified'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: _duo(context, 'assets/img/p0.webp', t('Products'), () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const ProductsScreen()));
                  }),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _duo(context, 'assets/img/watch.webp', t('Get Offer'), () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const OffersScreen()));
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _taskTile(BuildContext context, OfferItem task) {
    final pct = (task.percent > 0
            ? task.percent
            : (task.points <= 0 ? 0.0 : task.collected / task.points * 100))
        .clamp(0.0, 100.0);
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 18, 14),
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TasksScreen())),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: AppImage(task.image, fallback: offerArt(task.name), width: 56, height: 56),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(task.name, style: const TextStyle(fontSize: 14.5)),
                  const SizedBox(height: 9),
                  ProgressBar(value: pct.toDouble()),
                  const SizedBox(height: 7),
                  Text('${nf(task.collected)} / ${nf(task.points)} Points', style: const TextStyle(color: AppColors.mute, fontSize: 12.5)),
                ],
              ),
            ),
            Text('${pct.round()}%', style: const TextStyle(fontSize: 15)),
          ],
        ),
      ),
    );
  }

  Widget _duo(BuildContext context, String img, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(26), boxShadow: AppTheme.cardShadow),
        child: Column(
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: ClipRRect(borderRadius: BorderRadius.circular(18), child: AppImage(img)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 12, 10, 8),
              child: Row(
                children: [
                  Expanded(child: Text(label, style: const TextStyle(fontSize: 14.5))),
                  const Icon(Icons.arrow_forward_rounded, size: 18, color: AppColors.mute),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

List<CategoryItem> _surfaces(List<CategoryItem> categories) {
  if (categories.isNotEmpty) return categories;
  return [
    CategoryItem(id: '', name: 'Interior walls'),
    CategoryItem(id: '', name: 'Exterior walls'),
    CategoryItem(id: '', name: 'Wood'),
    CategoryItem(id: '', name: 'Metal'),
    CategoryItem(id: '', name: 'Waterproofing'),
    CategoryItem(id: '', name: 'Putty and Primer'),
    CategoryItem(id: '', name: 'Specialty'),
  ];
}
