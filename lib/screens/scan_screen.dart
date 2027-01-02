import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../api/api_client.dart';
import '../main.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});
  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final controller = MobileScannerController(
    autoStart: false,
    facing: CameraFacing.back,
    detectionSpeed: DetectionSpeed.normal,
    formats: const [BarcodeFormat.qrCode],
  );
  late final AnimationController sweep;
  bool handling = false;
  bool torch = false;
  bool starting = true;
  String? cameraError;
  String hint = 'Hold the code inside the frame';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    sweep = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..repeat(reverse: true);
    WidgetsBinding.instance.addPostFrameCallback((_) => _openCamera());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!controller.value.isInitialized) return;
    if (state == AppLifecycleState.resumed) {
      _openCamera();
    } else if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      controller.stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    sweep.dispose();
    controller.dispose();
    super.dispose();
  }

  Future<void> _openCamera() async {
    if (!mounted) return;
    setState(() {
      starting = true;
      cameraError = null;
      hint = 'Opening camera';
    });
    try {
      await controller.start();
      if (!mounted) return;
      setState(() {
        starting = false;
        hint = 'Hold the code inside the frame';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        starting = false;
        cameraError = 'Allow camera access to scan the QR code.';
        hint = 'Camera is closed';
      });
    }
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (handling || starting) return;
    final raw = capture.barcodes.isEmpty ? '' : (capture.barcodes.first.rawValue ?? '');
    if (raw.trim().isEmpty) return;
    await _submit(raw, manual: false);
  }

  Future<void> _submit(String code, {required bool manual, String? redeemId}) async {
    final clean = code.trim().toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    if (clean.length < 4) {
      showToast(context, 'Enter at least 4 characters');
      return;
    }
    setState(() {
      handling = true;
      hint = 'Reading the code';
    });
    try {
      await controller.stop();
    } catch (_) {}
    var delegated = false;
    try {
      if (!mounted) return;
      final json = await AppScope.of(context).api.scanQr(code: clean, manual: manual, redeemId: redeemId);
      if ('${json['status']}' == '2') {
        final tasks = apiList(json['tasks']);
        if (!mounted) return;
        final state = AppScope.of(context);
        final chosen = await showModalBottomSheet<String>(
          context: context,
          backgroundColor: Colors.white,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          builder: (ctx) => SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3D3C9),
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Choose a task', style: TextStyle(fontSize: 19)),
                  const SizedBox(height: 12),
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: tasks.length,
                      separatorBuilder: (_, __) => const Divider(color: AppColors.line, height: 1),
                      itemBuilder: (_, i) {
                        final t = tasks[i];
                        final id = s(t['redeem_id'], s(t['id']));
                        final name = s(t['redeem_name'], s(t['name']));
                        final img = _taskPreviewImage(t, id, state.tasks, state.offers);
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: AppImage(
                              img,
                              fallback: offerArt(name),
                              width: 52,
                              height: 52,
                              fit: BoxFit.cover,
                            ),
                          ),
                          title: Text(name, style: const TextStyle(fontSize: 15)),
                          trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.mute),
                          onTap: () => Navigator.pop(ctx, id),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        if (chosen != null) {
          delegated = true;
          await _submit(clean, manual: manual, redeemId: chosen);
        }
        return;
      }
      if (!apiOk(json)) {
        if (mounted) showToast(context, apiMsg(json));
        return;
      }
      await AppScope.of(context).refreshProfile();
      if (!mounted) return;
      await showWinDialog(
        context,
        title: 'Added to your wallet',
        body: '+${s(json['points'], '0')} Points\n+₹${s(json['cash'], '0')} Instant Cash',
        button: 'Done',
      );
    } catch (e) {
      if (mounted) showToast(context, e.toString());
    } finally {
      if (!delegated && mounted) {
        setState(() {
          handling = false;
          hint = 'Hold the code inside the frame';
        });
        if (ModalRoute.of(context)?.isCurrent ?? true) {
          await _openCamera();
        }
      }
    }
  }

  Future<void> _manual() async {
    final entered = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (_) => const _ManualCodeSheet(),
    );
    if (entered != null && mounted) await _submit(entered, manual: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF160D09),
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (cameraError == null)
            MobileScanner(
              controller: controller,
              onDetect: _onDetect,
              fit: BoxFit.cover,
              errorBuilder: (context, error, child) => _cameraMessage(error.errorDetails?.message ?? 'Camera could not start'),
            )
          else
            _cameraMessage(cameraError!),
          const IgnorePointer(child: CustomPaint(painter: _ScanShade(), child: SizedBox.expand())),
          Center(
            child: SizedBox(
              width: 220,
              height: 220,
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                  ),
                  AnimatedBuilder(
                    animation: sweep,
                    builder: (context, _) => Align(
                      alignment: Alignment(0, -0.84 + sweep.value * 1.68),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 14),
                        height: 2,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFB48F),
                          borderRadius: BorderRadius.circular(2),
                          boxShadow: const [BoxShadow(color: Color(0x80FF9D70), blurRadius: 16, spreadRadius: 2)],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.paddingOf(context).top + 6,
            left: 14,
            right: 14,
            child: Row(
              children: [
                CircleIconButton(icon: Icons.arrow_back_rounded, onTap: () => Navigator.pop(context)),
                const SizedBox(width: 12),
                const Expanded(child: Text('QR Code Scanner', style: TextStyle(color: Colors.white, fontSize: 16))),
                CircleIconButton(
                  icon: torch ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                  onTap: () async {
                    await controller.toggleTorch();
                    setState(() => torch = !torch);
                  },
                ),
                const SizedBox(width: 8),
                CircleIconButton(icon: Icons.edit_rounded, onTap: _manual),
              ],
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 28 + MediaQuery.paddingOf(context).bottom,
            child: Column(
              children: [
                Text(hint, style: const TextStyle(color: Colors.white)),
                const SizedBox(height: 16),
                PrimaryButton(
                  label: cameraError == null ? 'Scan QR Code' : 'Open camera',
                  busy: handling || starting,
                  onTap: _openCamera,
                ),
                TextButton(
                  onPressed: _manual,
                  child: const Text('QR not scanning? Enter code', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cameraMessage(String message) {
    return ColoredBox(
      color: const Color(0xFF160D09),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, height: 1.5)),
        ),
      ),
    );
  }
}

class _ScanShade extends CustomPainter {
  const _ScanShade();

  @override
  void paint(Canvas canvas, Size size) {
    final hole = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(size.width / 2, size.height / 2), width: 220, height: 220),
      const Radius.circular(30),
    );
    final path = Path()
      ..addRect(Offset.zero & size)
      ..addRRect(hole)
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(path, Paint()..color = const Color(0x85160D09));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ManualCodeSheet extends StatefulWidget {
  const _ManualCodeSheet();

  @override
  State<_ManualCodeSheet> createState() => _ManualCodeSheetState();
}

class _ManualCodeSheetState extends State<_ManualCodeSheet> {
  final code = TextEditingController();

  @override
  void dispose() {
    code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Enter code', style: TextStyle(fontSize: 19)),
          const SizedBox(height: 6),
          const Text('Type the code printed under the QR.', style: TextStyle(color: AppColors.mute)),
          AppField(label: 'Batch code', controller: code, hint: 'NL123'),
          const SizedBox(height: 16),
          PrimaryButton(label: 'Add points', onTap: () => Navigator.pop(context, code.text)),
        ],
      ),
    );
  }
}

String _taskPreviewImage(
  Map<String, dynamic> task,
  String id,
  List<OfferItem> activeTasks,
  List<OfferItem> offers,
) {
  final direct = s(task['img'], s(task['prodimg'], s(task['image'])));
  if (direct.isNotEmpty) return direct;
  for (final item in activeTasks) {
    if (item.id == id && item.image.isNotEmpty) return item.image;
  }
  for (final item in offers) {
    if (item.id == id && item.image.isNotEmpty) return item.image;
  }
  return '';
}
