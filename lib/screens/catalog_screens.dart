import 'package:material_ui/material_ui.dart';

import '../api/api_client.dart';
import '../main.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'scan_screen.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key, this.initialCatId});
  final String? initialCatId;
  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  String? catId;
  List<ProductItem> products = [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _boot());
  }

  Future<void> _boot() async {
    final state = AppScope.of(context);
    try {
      if (state.categories.isEmpty) {
        state.categories = await state.api.getCategories();
      }
    } catch (e) {
      error = e.toString();
    }
    if (state.categories.isEmpty) {
      state.categories = _fallbackCategories;
    }
    catId = widget.initialCatId ?? (state.categories.isNotEmpty ? state.categories.first.id : null);
    await _load();
  }

  Future<void> _load() async {
    if (catId == null || catId!.isEmpty) {
      setState(() {
        products = [];
        loading = false;
      });
      return;
    }
    setState(() {
      loading = true;
      error = null;
    });
    try {
      products = await AppScope.of(context).api.getProducts(catId!);
    } catch (e) {
      error = e.toString();
      products = [];
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final cat = state.categories.cast<CategoryItem?>().firstWhere((c) => c?.id == catId, orElse: () => null);
    return Scaffold(
      body: PageGround(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PageHeader(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
              child: Text(state.t('Find the right paint for every surface'), style: const TextStyle(fontSize: 24, height: 1.3)),
            ),
            SizedBox(
              height: 52,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: state.categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final c = state.categories[i];
                  final on = c.id == catId;
                  return ChoiceChip(
                    label: Text(c.name),
                    selected: on,
                    onSelected: (_) {
                      setState(() => catId = c.id);
                      _load();
                    },
                    selectedColor: AppColors.brown,
                    labelStyle: TextStyle(color: on ? Colors.white : const Color(0xFF604E45)),
                    backgroundColor: Colors.white,
                  );
                },
              ),
            ),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(26),
                              child: AspectRatio(
                                aspectRatio: 2.05,
                                child: AppImage(categoryArt(cat?.name ?? '')),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(4, 16, 4, 18),
                              child: Row(
                                children: [
                                  Expanded(child: Text(cat?.name ?? '', style: const TextStyle(color: AppColors.mute))),
                                  Text('${products.length} Products', style: const TextStyle(color: AppColors.mute)),
                                ],
                              ),
                            ),
                            if (error != null)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
                                child: Text(error!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.mute)),
                              ),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: products.length,
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 14,
                                crossAxisSpacing: 14,
                                childAspectRatio: 0.78,
                              ),
                              itemBuilder: (_, i) {
                                final p = products[i];
                                return GestureDetector(
                                  onTap: () => _openProduct(p),
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(26), boxShadow: AppTheme.cardShadow),
                                    child: Column(
                                      children: [
                                        Expanded(
                                          child: Container(
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(18),
                                              gradient: const LinearGradient(colors: [Color(0xFFFBF6F2), Color(0xFFF3E4DA)]),
                                            ),
                                            padding: const EdgeInsets.all(10),
                                            child: AppImage(p.image, fallback: 'assets/img/p${i % 35}.webp', fit: BoxFit.contain),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
                                          child: Text(p.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openProduct(ProductItem p) async {
    ProductItem details = p;
    try {
      details = await AppScope.of(context).api.getProductById(p.id);
    } catch (_) {}
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 38, height: 4, decoration: BoxDecoration(color: const Color(0xFFE3D3C9), borderRadius: BorderRadius.circular(9)))),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: AspectRatio(aspectRatio: 1.2, child: AppImage(details.image.isEmpty ? p.image : details.image, fallback: 'assets/img/p0.webp', fit: BoxFit.contain)),
            ),
            const SizedBox(height: 16),
            Text(details.title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w500)),
            const SizedBox(height: 6),
            Text(details.details, style: const TextStyle(color: AppColors.mute, height: 1.5)),
            if (details.features.isNotEmpty) ...[
              const SizedBox(height: 12),
              ...details.features.map((f) => Text('• $f')),
            ],
            const SizedBox(height: 12),
            const Text('Each pack carries a QR code. Scan it to add points and cash to your wallet.', style: TextStyle(color: Color(0xFF604E45), height: 1.6)),
            const SizedBox(height: 18),
            PrimaryButton(
              label: 'Scan its QR to earn',
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ScanScreen()));
              },
            ),
          ],
        ),
      ),
    );
  }
}

final _fallbackCategories = [
  CategoryItem(id: 'interior', name: 'Interior Emulsion'),
  CategoryItem(id: 'exterior', name: 'Exterior Emulsion'),
  CategoryItem(id: 'specialty', name: 'Specialty Products'),
  CategoryItem(id: 'wood', name: 'Wood Coat'),
  CategoryItem(id: 'metal', name: 'Metal Coat'),
  CategoryItem(id: 'construction', name: 'Construction Chemicals'),
  CategoryItem(id: 'primer', name: 'Putty and Primer'),
];

class OffersScreen extends StatelessWidget {
  const OffersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final offers = state.offers;
    return Scaffold(
      body: PageGround(
        child: Column(
          children: [
            PageHeader(title: state.t('Grand Offers')),
            Expanded(
              child: offers.isEmpty
                  ? const EmptyState(title: 'Nothing here yet', body: 'Offers will show here when they are available.')
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                      itemCount: offers.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 14,
                        childAspectRatio: 0.62,
                      ),
                      itemBuilder: (_, i) {
                        final o = offers[i];
                        return GestureDetector(
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OfferDetailScreen(offerId: o.id))),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(26), boxShadow: AppTheme.cardShadow),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(18),
                                    child: AppImage(o.image, fallback: offerArt(o.name), width: double.infinity),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(8, 12, 8, 6),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(o.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14.5)),
                                      const SizedBox(height: 4),
                                      Text('${nf(o.points)} Points', style: const TextStyle(color: AppColors.vmt, fontSize: 13.5)),
                                      Text(o.validity, style: const TextStyle(color: AppColors.mute, fontSize: 12.5)),
                                      const SizedBox(height: 8),
                                      const Row(
                                        children: [
                                          Expanded(child: Text('View Details', style: TextStyle(color: Color(0xFF5A3323), fontWeight: FontWeight.w500, fontSize: 13))),
                                          Icon(Icons.arrow_forward_rounded, size: 17, color: Color(0xFF5A3323)),
                                        ],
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
          ],
        ),
      ),
    );
  }
}

class OfferDetailScreen extends StatefulWidget {
  const OfferDetailScreen({super.key, required this.offerId});
  final String offerId;
  @override
  State<OfferDetailScreen> createState() => _OfferDetailScreenState();
}

class _OfferDetailScreenState extends State<OfferDetailScreen> {
  OfferItem? offer;
  bool loading = true;
  bool joining = false;
  String? error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    try {
      offer = await AppScope.of(context).api.offerDetails(widget.offerId);
    } catch (e) {
      error = e.toString();
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> _join() async {
    setState(() => joining = true);
    try {
      final json = await AppScope.of(context).api.selectTask(widget.offerId);
      if (!apiOk(json) && !apiMsg(json).toLowerCase().contains('already')) {
        if (mounted) showToast(context, apiMsg(json));
        return;
      }
      await AppScope.of(context).loadHome();
      if (!mounted) return;
      await showWinDialog(context, title: 'Success!', body: 'Offer task added.');
    } catch (e) {
      if (mounted) showToast(context, e.toString());
    } finally {
      if (mounted) setState(() => joining = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final joined = state.tasks.any((t) => t.id == widget.offerId);
    final points = state.user?.points ?? 0;
    return Scaffold(
      body: PageGround(
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : error != null
                ? Center(child: Text(error!))
                : Column(
                    children: [
                      Expanded(
                        child: ListView(
                          padding: EdgeInsets.zero,
                          children: [
                            Stack(
                              children: [
                                AspectRatio(
                                  aspectRatio: 1.12,
                                  child: AppImage(offer!.image, fallback: offerArt(offer!.name)),
                                ),
                                Positioned(
                                  top: MediaQuery.paddingOf(context).top + 6,
                                  left: 14,
                                  child: CircleIconButton(icon: Icons.arrow_back_rounded, onTap: () => Navigator.pop(context)),
                                ),
                              ],
                            ),
                            Transform.translate(
                              offset: const Offset(0, -28),
                              child: Container(
                                padding: const EdgeInsets.fromLTRB(20, 26, 20, 24),
                                decoration: const BoxDecoration(
                                  color: AppColors.ground,
                                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(offer!.name, style: const TextStyle(fontSize: 23)),
                                    const SizedBox(height: 4),
                                    Text('${nf(offer!.points)} Points', style: const TextStyle(color: AppColors.vmt)),
                                    const SizedBox(height: 16),
                                    ProgressBar(value: offer!.points <= 0 ? 0 : (points / offer!.points * 100).clamp(0, 100)),
                                    const SizedBox(height: 9),
                                    Row(
                                      children: [
                                        Text('${nf(points.clamp(0, offer!.points))} / ${nf(offer!.points)} Points', style: const TextStyle(color: AppColors.mute, fontSize: 13)),
                                        const Spacer(),
                                        Text(points >= offer!.points ? 'Target reached' : '${nf(offer!.points - points)} to go', style: const TextStyle(color: AppColors.mute, fontSize: 13)),
                                      ],
                                    ),
                                    const SizedBox(height: 20),
                                    SoftCard(
                                      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 4),
                                      child: Row(
                                        children: [
                                          _stat('Points Required', nf(offer!.points)),
                                          _stat('Instant Cash', inr(offer!.instaCash)),
                                          _stat('Offer Amount', inr(offer!.offerAmount)),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 30),
                                    const Text('About This Offer', style: TextStyle(fontSize: 16.5)),
                                    const SizedBox(height: 12),
                                    Text(offer!.details.isEmpty ? 'Applicable on Dark Brown products. Grab the offer now.' : offer!.details, style: const TextStyle(color: Color(0xFF604E45), height: 1.6)),
                                    const SizedBox(height: 30),
                                    const Text('Offer Details', style: TextStyle(fontSize: 16.5)),
                                    const SizedBox(height: 12),
                                    SoftCard(
                                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                                      child: Column(
                                        children: [
                                          _row('Offer Validity', offer!.validity),
                                          _row('Offer Name', offer!.name),
                                          _row('Other Offer', offer!.otherOffer.isEmpty ? 'None' : offer!.otherOffer),
                                          _row('Product', offer!.productTitle.isEmpty ? 'All Products' : offer!.productTitle),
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
                      Padding(
                        padding: EdgeInsets.fromLTRB(20, 12, 20, 16 + MediaQuery.paddingOf(context).bottom),
                        child: joined
                            ? PrimaryButton(label: 'See my task', outlined: true, onTap: () => Navigator.pop(context))
                            : PrimaryButton(label: 'Join This Offer', busy: joining, onTap: _join),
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

  Widget _row(String a, String b) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.line))),
      child: Row(
        children: [
          Expanded(child: Text(a, style: const TextStyle(color: AppColors.mute, fontSize: 13.5))),
          Flexible(child: Text(b, textAlign: TextAlign.right)),
        ],
      ),
    );
  }
}
