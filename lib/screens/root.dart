import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../api/api_client.dart';
import '../main.dart';
import '../theme/app_theme.dart';
import '../widgets/opening.dart';
import '../widgets/ui.dart';
import 'home_screen.dart';
import 'kyc_screen.dart';
import 'profile_screen.dart';
import 'scan_screen.dart';

class RootGate extends StatefulWidget {
  const RootGate({super.key});
  @override
  State<RootGate> createState() => _RootGateState();
}

class _RootGateState extends State<RootGate> {
  bool splash = true;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    if (splash || !state.ready) {
      return OpeningScreen(onFinished: () {
        if (mounted) setState(() => splash = false);
      });
    }
    if (!state.loggedIn) return const SignupScreen();
    if (state.user == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Could not load your profile'),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () async {
                  try {
                    await state.refreshProfile();
                  } catch (_) {}
                },
                child: const Text('Retry'),
              ),
              TextButton(onPressed: () => state.signOut(remote: false), child: const Text('Sign Out')),
            ],
          ),
        ),
      );
    }
    if (!state.kycVerified) {
      return const KycScreen(gate: true);
    }
    return const AppShell();
  }
}

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final phone = TextEditingController();
  bool busy = false;
  String? error;

  @override
  void dispose() {
    phone.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final digits = phone.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 10) {
      setState(() => error = 'Enter a 10-digit mobile number');
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    final state = AppScope.of(context);
    try {
      var json = await state.api.genOtp(digits);
      if (!apiOk(json)) {
        json = await state.api.signup(digits);
      }
      if (!apiOk(json)) {
        setState(() => error = apiMsg(json));
        return;
      }
      final userId = s(json['user_id']);
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => OtpScreen(phone: digits, userId: userId)),
      );
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppScope.of(context).t;
    return Scaffold(
      backgroundColor: const Color(0xFF2A1710),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset('assets/img/login.webp', fit: BoxFit.cover, alignment: const Alignment(-0.36, 0)),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(0, -0.04),
                      radius: 0.9,
                      colors: [Color(0xC71C0D07), Color(0x331C0D07)],
                    ),
                  ),
                ),
                Center(child: SvgPicture.asset('assets/img/logo-light.svg', width: 176)),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(24, 32, 24, 28 + MediaQuery.paddingOf(context).bottom),
            decoration: const BoxDecoration(
              color: AppColors.ground,
              borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t('Sign up'), style: const TextStyle(fontSize: 24)),
                const SizedBox(height: 6),
                const Text('First, add your mobile number', style: TextStyle(color: AppColors.mute, height: 1.55)),
                const SizedBox(height: 22),
                TextField(
                  controller: phone,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  decoration: InputDecoration(
                    counterText: '',
                    prefixText: '+91  ',
                    hintText: '98765 43210',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFEBDFD8))),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFEBDFD8))),
                  ),
                ),
                if (error != null) ...[
                  const SizedBox(height: 8),
                  Text(error!, style: const TextStyle(color: AppColors.bad, fontSize: 13)),
                ],
                const SizedBox(height: 18),
                PrimaryButton(label: t('Generate OTP'), busy: busy, onTap: submit),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key, required this.phone, required this.userId});
  final String phone;
  final String userId;
  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final otp = TextEditingController();
  bool busy = false;
  String? error;
  int wait = 30;

  @override
  void initState() {
    super.initState();
    _tick();
  }

  void _tick() async {
    while (mounted && wait > 0) {
      await Future<void>.delayed(const Duration(seconds: 1));
      if (mounted) setState(() => wait--);
    }
  }

  @override
  void dispose() {
    otp.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (otp.text.trim().length < 4) return;
    setState(() {
      busy = true;
      error = null;
    });
    final state = AppScope.of(context);
    try {
      final json = await state.api.verifyOtp(widget.userId, otp.text.trim());
      if (!apiOk(json)) {
        setState(() => error = apiMsg(json));
        return;
      }
      final token = s(json['token'], s(json['auth_token']));
      await state.saveSession(token: token, userId: widget.userId, phone: widget.phone);
      await state.refreshProfile();
      if (!mounted) return;
      Navigator.of(context).popUntil((r) => r.isFirst);
      showToast(context, 'Login successful!');
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> resend() async {
    if (wait > 0) return;
    final state = AppScope.of(context);
    await state.api.genOtp(widget.phone);
    setState(() => wait = 30);
    _tick();
    if (mounted) showToast(context, 'OTP sent');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2A1710),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset('assets/img/login.webp', fit: BoxFit.cover),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(colors: [Color(0xC71C0D07), Color(0x331C0D07)]),
                  ),
                ),
                Center(child: SvgPicture.asset('assets/img/logo-light.svg', width: 176)),
                Positioned(
                  top: MediaQuery.paddingOf(context).top + 8,
                  left: 14,
                  child: CircleIconButton(icon: Icons.arrow_back_rounded, onTap: () => Navigator.pop(context)),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(24, 32, 24, 28 + MediaQuery.paddingOf(context).bottom),
            decoration: const BoxDecoration(
              color: AppColors.ground,
              borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Enter OTP', style: TextStyle(fontSize: 24)),
                const SizedBox(height: 6),
                Text(
                  'Enter the OTP sent to your phone number +91 ${widget.phone}',
                  style: const TextStyle(color: AppColors.mute, height: 1.55),
                ),
                const SizedBox(height: 22),
                TextField(
                  controller: otp,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 24, letterSpacing: 12),
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: '••••',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
                if (error != null) ...[
                  const SizedBox(height: 8),
                  Text(error!, style: const TextStyle(color: AppColors.bad, fontSize: 13)),
                ],
                const SizedBox(height: 18),
                PrimaryButton(
                  label: 'Continue',
                  busy: busy,
                  enabled: otp.text.trim().length >= 4,
                  onTap: submit,
                ),
                TextButton(
                  onPressed: wait > 0 ? null : resend,
                  child: Text(wait > 0 ? 'Resend OTP  0:${wait.toString().padLeft(2, '0')}' : 'Resend OTP'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppScope.of(context).loadHome();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppScope.of(context).t;
    return Scaffold(
      body: PageGround(
        child: Stack(
          children: [
            IndexedStack(
              index: tab,
              children: const [HomeScreen(), ProfileScreen()],
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 16 + MediaQuery.paddingOf(context).bottom,
              child: Container(
                height: 66,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: const [
                    BoxShadow(color: Color(0xFFF3E8E1), spreadRadius: 1),
                    BoxShadow(color: Color(0x8043281D), blurRadius: 36, offset: Offset(0, 22), spreadRadius: -18),
                  ],
                ),
                child: Row(
                  children: [
                    _tabBtn(0, Icons.home_rounded, t('Home')),
                    Expanded(
                      child: Center(
                        child: Transform.translate(
                          offset: const Offset(0, -18),
                          child: InkWell(
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ScanScreen())),
                            child: Container(
                              width: 58,
                              height: 58,
                              decoration: BoxDecoration(
                                gradient: AppTheme.gradient,
                                borderRadius: BorderRadius.circular(21),
                                border: Border.all(color: Colors.white, width: 5),
                              ),
                              child: const Icon(Icons.qr_code_scanner_rounded, color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ),
                    _tabBtn(1, Icons.person_rounded, t('Profile')),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabBtn(int i, IconData icon, String label) {
    final on = tab == i;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => tab = i),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: on ? const Color(0xFF5A3323) : AppColors.mute),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 12, color: on ? const Color(0xFF5A3323) : AppColors.mute, fontWeight: on ? FontWeight.w500 : FontWeight.w400)),
          ],
        ),
      ),
    );
  }
}
