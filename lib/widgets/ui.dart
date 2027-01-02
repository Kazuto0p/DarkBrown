import 'package:flutter/foundation.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'file_image_stub.dart'
    if (dart.library.io) 'file_image_io.dart';

String mediaUrl(String raw) {
  final src = raw.trim();
  if (src.isEmpty || src == 'null') return '';
  if (src.startsWith('assets/') || src.startsWith('http://') || src.startsWith('https://') || src.startsWith('blob:') || src.startsWith('data:') || src.startsWith('file:')) {
    return src;
  }
  if (src.startsWith('//')) return 'https:$src';
  final path = src.startsWith('/') ? src : '/$src';
  return 'https://admin.naturelitepaints.com$path';
}

bool _isAsset(String src) => src.startsWith('assets/');

bool _isRemote(String src) => src.startsWith('http://') || src.startsWith('https://') || src.startsWith('blob:') || src.startsWith('data:');

bool _isLocalFile(String src) {
  if (kIsWeb || _isAsset(src) || _isRemote(src)) return false;
  return src.startsWith('file:') || src.startsWith('/') || src.contains('\\') || src.contains(':');
}

String categoryArt(String name) {
  final n = name.toLowerCase();
  if (n.contains('interior')) return 'assets/img/interior.webp';
  if (n.contains('exterior')) return 'assets/img/exterior.webp';
  if (n.contains('wood')) return 'assets/img/wood.webp';
  if (n.contains('metal')) return 'assets/img/metal.webp';
  if (n.contains('construct') || n.contains('water')) return 'assets/img/construction.webp';
  if (n.contains('primer') || n.contains('putty')) return 'assets/img/primer.webp';
  if (n.contains('special')) return 'assets/img/specialty.webp';
  return 'assets/img/interior.webp';
}

String surfaceArt(String name) {
  final n = name.toLowerCase();
  if (n.contains('interior')) return 'assets/img/p2.webp';
  if (n.contains('exterior')) return 'assets/img/p6.webp';
  if (n.contains('wood')) return 'assets/img/p21.webp';
  if (n.contains('metal')) return 'assets/img/p23.webp';
  if (n.contains('construct') || n.contains('water')) return 'assets/img/p28.webp';
  if (n.contains('primer') || n.contains('putty')) return 'assets/img/p34.webp';
  if (n.contains('special')) return 'assets/img/p15.webp';
  return 'assets/img/p0.webp';
}

String offerArt(String name) {
  final n = name.toLowerCase();
  if (n.contains('wash')) return 'assets/img/washer.webp';
  if (n.contains('fridge')) return 'assets/img/fridge.webp';
  if (n.contains('tv')) return 'assets/img/tv.webp';
  if ((n.contains('mixi') || n.contains('mixer')) && !n.contains('putty')) return 'assets/img/mixer.webp';
  if (n.contains('fan')) return 'assets/img/fan.webp';
  if (n.contains('watch')) return 'assets/img/watch.webp';
  if (n.contains('glass')) return 'assets/img/glasses.webp';
  if (n.contains('ear')) return 'assets/img/earbuds.webp';
  if (n.contains('putty mix')) return 'assets/img/pmix.webp';
  if (n.contains('sand')) return 'assets/img/sander.webp';
  if (n.contains('laser') || n.contains('measur')) return 'assets/img/laser.webp';
  if (n.contains('moist')) return 'assets/img/moist.webp';
  if (n.contains('iphone')) return 'assets/img/iphone.webp';
  if (n.contains('galaxy') || n.contains('samsung')) return 'assets/img/galaxy.webp';
  if (n.contains('insur')) return 'assets/img/insure.webp';
  return 'assets/img/watch.webp';
}

class AppImage extends StatelessWidget {
  const AppImage(this.src, {super.key, this.fit = BoxFit.cover, this.width, this.height, this.fallback});
  final String src;
  final BoxFit fit;
  final double? width;
  final double? height;
  final String? fallback;

  @override
  Widget build(BuildContext context) {
    final resolved = mediaUrl(src);
    if (resolved.isEmpty) return _box(fallback);
    if (_isRemote(resolved)) {
      return Image.network(
        resolved,
        fit: fit,
        width: width,
        height: height,
        webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
        errorBuilder: (_, __, ___) => _box(fallback),
      );
    }
    if (resolved.endsWith('.svg')) {
      return SvgPicture.asset(resolved, fit: fit, width: width, height: height);
    }
    if (_isLocalFile(resolved)) {
      return fileImage(resolved, fit: fit, width: width, height: height);
    }
    return Image.asset(
      resolved,
      fit: fit,
      width: width,
      height: height,
      errorBuilder: (_, __, ___) => _box(fallback),
    );
  }

  Widget _box(String? next) {
    if (next != null && next.isNotEmpty && next != src) {
      return AppImage(next, fit: fit, width: width, height: height);
    }
    return ColoredBox(color: AppColors.tint, child: SizedBox(width: width, height: height));
  }
}

class CircleIconButton extends StatelessWidget {
  const CircleIconButton({super.key, required this.icon, required this.onTap, this.tooltip});
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip ?? '',
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: AppTheme.cardShadow,
          ),
          child: Icon(icon, size: 20, color: AppColors.ink),
        ),
      ),
    );
  }
}

class PageHeader extends StatelessWidget {
  const PageHeader({super.key, this.title, this.actions = const []});
  final String? title;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(14, MediaQuery.paddingOf(context).top + 6, 14, 8),
      child: Row(
        children: [
          CircleIconButton(
            icon: Icons.arrow_back_rounded,
            onTap: () => Navigator.maybePop(context),
            tooltip: 'Back',
          ),
          Expanded(
            child: Text(
              title ?? '',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
          SizedBox(
            width: 88,
            child: Row(mainAxisAlignment: MainAxisAlignment.end, children: actions),
          ),
        ],
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.busy = false,
    this.outlined = false,
    this.danger = false,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onTap;
  final bool busy;
  final bool outlined;
  final bool danger;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final disabled = !enabled || busy || onTap == null;
    return Opacity(
      opacity: disabled && !busy ? 0.55 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: outlined
              ? null
              : (danger
                  ? const LinearGradient(colors: [Color(0xFFC9382F), Color(0xFF96201A)])
                  : AppTheme.gradient),
          color: outlined ? Colors.white : null,
          borderRadius: BorderRadius.circular(17),
          border: outlined ? Border.all(color: const Color(0xFFE6D9D1)) : null,
          boxShadow: outlined
              ? null
              : const [BoxShadow(color: Color(0xCC43281D), blurRadius: 22, offset: Offset(0, 12), spreadRadius: -14)],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: disabled ? null : onTap,
            borderRadius: BorderRadius.circular(17),
            child: SizedBox(
              height: 52,
              child: Center(
                child: busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text(
                        label,
                        style: TextStyle(
                          color: outlined ? AppColors.ink : Colors.white,
                          fontWeight: FontWeight.w500,
                          fontSize: 14.5,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AppField extends StatelessWidget {
  const AppField({
    super.key,
    required this.label,
    required this.controller,
    this.keyboardType,
    this.maxLength,
    this.enabled = true,
    this.obscure = false,
    this.hint,
    this.prefix,
    this.maxLines = 1,
  });

  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final int? maxLength;
  final bool enabled;
  final bool obscure;
  final String? hint;
  final Widget? prefix;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppColors.mute)),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            enabled: enabled,
            obscureText: obscure,
            keyboardType: keyboardType,
            maxLength: maxLength,
            maxLines: maxLines,
            decoration: InputDecoration(
              counterText: '',
              hintText: hint,
              prefixIcon: prefix,
              suffixIcon: !enabled
                  ? const Icon(Icons.lock_outline_rounded, size: 18, color: AppColors.mute)
                  : null,
              filled: true,
              fillColor: enabled ? const Color(0xFFFCF9F7) : const Color(0xFFF3EEEA),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFFEBDFD8)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFFEBDFD8)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.warm, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SoftCard extends StatelessWidget {
  const SoftCard({super.key, required this.child, this.padding = const EdgeInsets.all(20), this.margin});
  final Widget child;
  final EdgeInsets padding;
  final EdgeInsets? margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: AppTheme.cardShadow,
      ),
      child: child,
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 10),
      child: Row(
        children: [
          Expanded(child: Text(title, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w500))),
          if (action != null)
            TextButton(
              onPressed: onAction,
              child: Text(action!, style: const TextStyle(color: AppColors.mute, fontSize: 13)),
            ),
        ],
      ),
    );
  }
}

class WalletCard extends StatelessWidget {
  const WalletCard({
    super.key,
    required this.cash,
    required this.points,
    this.big = false,
    this.onTap,
    this.onWithdraw,
    this.onEarn,
    this.cashLabel = 'Instant Cash',
    this.pointsLabel = 'Points',
    this.walletLabel = 'My Wallet',
  });

  final double cash;
  final double points;
  final bool big;
  final VoidCallback? onTap;
  final VoidCallback? onWithdraw;
  final VoidCallback? onEarn;
  final String cashLabel;
  final String pointsLabel;
  final String walletLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [BoxShadow(color: Color(0xE643281D), blurRadius: 40, offset: Offset(0, 26), spreadRadius: -26)],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(child: Image.asset('assets/img/paint-wallet.webp', fit: BoxFit.cover)),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0x661C0D07), Color(0x001C0D07)],
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              big ? 'Total Balance' : walletLabel,
                              style: const TextStyle(color: Color(0xFFF3E3D9), fontSize: 13.5),
                            ),
                          ),
                          SvgPicture.asset(
                            'assets/img/mark.svg',
                            height: 26,
                            colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                          ),
                        ],
                      ),
                      if (big) ...[
                        const SizedBox(height: 26),
                        Text(inr(cash), style: const TextStyle(color: Colors.white, fontSize: 40, height: 1.2)),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.fromLTRB(9, 6, 12, 6),
                          decoration: BoxDecoration(
                            color: const Color(0x24FFFFFF),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text('${nf(points)} $pointsLabel', style: const TextStyle(color: Colors.white, fontSize: 13)),
                        ),
                      ] else ...[
                        const SizedBox(height: 26),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(cashLabel, style: const TextStyle(color: Color(0xFFE9D3C6), fontSize: 12.5)),
                                  Text(inr(cash), style: const TextStyle(color: Colors.white, fontSize: 32, height: 1.2)),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(pointsLabel, style: const TextStyle(color: Color(0xFFE9D3C6), fontSize: 12.5)),
                                Text(nf(points), style: const TextStyle(color: Colors.white, fontSize: 22, height: 1.6)),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (!big)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Row(
                    children: [
                      Expanded(child: _glassBtn(Icons.south_west_rounded, 'Withdraw', onWithdraw)),
                      const SizedBox(width: 10),
                      Expanded(child: _glassBtn(Icons.qr_code_scanner_rounded, 'Earn points', onEarn)),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _glassBtn(IconData icon, String label, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          color: const Color(0x802A140C),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0x2EFFFFFF)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 13.5)),
          ],
        ),
      ),
    );
  }
}

class ProgressBar extends StatelessWidget {
  const ProgressBar({super.key, required this.value});
  final double value;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(5),
      child: LinearProgressIndicator(
        value: (value / 100).clamp(0, 1),
        minHeight: 5,
        backgroundColor: const Color(0xFFF3E7DF),
        color: AppColors.vm,
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, required this.body, this.action, this.onAction});
  final String title;
  final String body;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 52, horizontal: 30),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(colors: [Color(0xFFFBEFE6), Color(0xFFF2DDCF)]),
            ),
            child: const Icon(Icons.card_giftcard_rounded, color: Color(0xFF5A3323)),
          ),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          const SizedBox(height: 5),
          Text(body, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.mute)),
          if (action != null) ...[
            const SizedBox(height: 20),
            SizedBox(width: 180, child: PrimaryButton(label: action!, onTap: onAction)),
          ],
        ],
      ),
    );
  }
}

void showToast(BuildContext context, String msg) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(msg),
      backgroundColor: const Color(0xFF2A1710),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}

Future<void> showWinDialog(BuildContext context, {required String title, required String body, String button = 'Continue'}) {
  return showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(color: Color(0xFFE9F2EC), shape: BoxShape.circle),
            child: const Icon(Icons.check_rounded, color: AppColors.ok, size: 32),
          ),
          const SizedBox(height: 18),
          Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w500)),
          const SizedBox(height: 7),
          Text(body, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.mute, height: 1.55)),
          const SizedBox(height: 24),
          PrimaryButton(label: button, onTap: () => Navigator.pop(ctx)),
        ],
      ),
    ),
  );
}

class Avatar extends StatelessWidget {
  const Avatar({super.key, this.url, this.size = 42});
  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final image = (url != null && url!.isNotEmpty)
        ? AppImage(url!, fit: BoxFit.cover, width: size, height: size)
        : Image.asset('assets/img/avatar.webp', fit: BoxFit.cover, width: size, height: size);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: const [BoxShadow(color: Color(0x8043281D), blurRadius: 14, offset: Offset(0, 6), spreadRadius: -6)],
        border: Border.all(color: Colors.white, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: image,
    );
  }
}

class PageGround extends StatelessWidget {
  const PageGround({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.ground,
        gradient: RadialGradient(
          center: Alignment(0.76, -1.1),
          radius: 1.2,
          colors: [Color(0xFFF3D9C8), AppColors.ground],
        ),
      ),
      child: child,
    );
  }
}
