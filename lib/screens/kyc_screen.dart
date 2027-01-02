import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../api/api_client.dart';
import '../main.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'more_screens.dart';

class KycScreen extends StatefulWidget {
  const KycScreen({super.key, this.edit = false, this.gate = false});
  final bool edit;
  final bool gate;
  @override
  State<KycScreen> createState() => _KycScreenState();
}

class _KycScreenState extends State<KycScreen> {
  final name = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final dob = TextEditingController();
  final address = TextEditingController();
  final city = TextEditingController();
  final pincode = TextEditingController();
  final location = TextEditingController();
  final work = TextEditingController();
  final aadhaar = TextEditingController();
  final pan = TextEditingController();
  final bank = TextEditingController();
  final account = TextEditingController();
  final ifsc = TextEditingController();
  final nominee = TextEditingController();
  final nomineeAddress = TextEditingController();
  final relation = TextEditingController();
  final referral = TextEditingController();
  bool consent = false;
  bool loading = true;
  bool saving = false;
  String? photoPath;
  String? aadhaarFrontPath;
  String? aadhaarBackPath;
  List<StateItem> states = [];
  List<DistrictItem> districts = [];
  List<TalukItem> taluks = [];
  String stateId = '18';
  String userType = 'painter';
  String? districtId;
  String? talukId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final state = AppScope.of(context);
    try {
      await state.refreshProfile();
      try {
        states = await state.api.getStates();
      } catch (_) {
        states = [];
      }
      final u = state.user;
      if (u != null) {
        name.text = u.name;
        email.text = u.email;
        phone.text = u.phone.isNotEmpty ? u.phone : state.phone;
        dob.text = u.dateOfBirth;
        address.text = u.address;
        city.text = u.city;
        pincode.text = u.pincode;
        location.text = u.location;
        work.text = u.workLocation;
        aadhaar.text = u.aadhaar;
        pan.text = u.pan;
        bank.text = u.bank;
        account.text = u.accountNo;
        ifsc.text = u.ifsc;
        nominee.text = u.nominee;
        nomineeAddress.text = u.nomineeAddress;
        relation.text = u.relation;
        referral.text = u.referralCode;
        stateId = u.stateId.isEmpty || u.stateId == '0' ? '18' : u.stateId;
        userType = u.userType == 'contractor' ? 'contractor' : 'painter';
        districtId = u.districtId.isEmpty || u.districtId == '0' ? null : u.districtId;
        talukId = u.talukId.isEmpty || u.talukId == '0' ? null : u.talukId;
      }
      districts = await state.api.getDistricts(stateId: stateId);
      if (districtId != null) taluks = await state.api.getTaluks(districtId: districtId);
    } catch (e) {
      if (mounted) showToast(context, e.toString());
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  void dispose() {
    for (final c in [name, email, phone, dob, address, city, pincode, location, work, aadhaar, pan, bank, account, ifsc, nominee, nomineeAddress, relation, referral]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pick(void Function(String path) setPath) async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (file != null) setState(() => setPath(file.path));
  }

  Future<void> _submit() async {
    if (!consent) {
      showToast(context, 'Please give consent to continue');
      return;
    }
    setState(() => saving = true);
    final state = AppScope.of(context);
    final approved = state.user?.kycStatus == '1';
    try {
      final json = await state.api.updateKyc(
        fields: {
          'name': name.text.trim(),
          'email': email.text.trim(),
          'dateofbirth': dob.text.trim(),
          'address': address.text.trim(),
          'state_id': stateId,
          if (districtId != null) 'district_id': districtId!,
          if (talukId != null) 'taluk_id': talukId!,
          'city': city.text.trim(),
          'pincode': pincode.text.trim(),
          'location': location.text.trim(),
          'work_location': work.text.trim(),
          'user_type': userType,
          if (!approved) 'aadhaar': aadhaar.text.trim(),
          if (!approved) 'pan': pan.text.trim(),
          'bank': bank.text.trim(),
          'accountno': account.text.trim(),
          'ifsc': ifsc.text.trim(),
          'nominee': nominee.text.trim(),
          'nominee_address': nomineeAddress.text.trim(),
          'relation': relation.text.trim(),
          if (referral.text.trim().isNotEmpty) 'referral_code': referral.text.trim(),
        },
        files: {
          if (photoPath != null) 'profile_image': photoPath!,
          if (!approved && aadhaarFrontPath != null) 'aadhaar_front': aadhaarFrontPath!,
          if (!approved && aadhaarBackPath != null) 'aadhaar_back': aadhaarBackPath!,
        },
      );
      if (!apiOk(json) && json['user_details'] == null) {
        if (mounted) showToast(context, apiMsg(json));
        return;
      }
      await state.refreshProfile();
      if (!mounted) return;
      showToast(context, apiMsg(json, 'Details updated.'));
      if (widget.gate) {
        setState(() {});
      } else {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) showToast(context, e.toString());
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final u = state.user;
    final pending = u?.kycPending == '1' && u?.kycStatus != '1';
    final approved = u?.kycStatus == '1';
    final kycLocked = approved;
    final identityLocked = approved;
    final typeLocked = approved;
    final bankLocked = u?.bankEditable == '0';
    final referralLocked = u?.referralEditable == '0';
    return Scaffold(
      body: PageGround(
        child: Column(
          children: [
            PageHeader(
              title: widget.edit ? 'Edit Profile' : 'KYC Verification',
              actions: [
                CircleIconButton(icon: Icons.refresh_rounded, onTap: () {
                  setState(() => loading = true);
                  _load();
                }),
              ],
            ),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : pending
                      ? _pendingView(state, u)
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                gradient: const LinearGradient(colors: [Color(0xFFFBEFE6), Color(0xFFF2DDCF)]),
                              ),
                              child: Text(
                                approved
                                    ? (bankLocked
                                        ? 'KYC verified. Your verified details are locked.'
                                        : 'KYC verified. Profile and identity fields are locked. Bank details can still be updated.')
                                    : (u?.message.isNotEmpty == true ? u!.message : 'Complete your KYC to start scanning and earning.'),
                                style: const TextStyle(color: Color(0xFF5A3323), height: 1.5),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Center(
                              child: GestureDetector(
                                onTap: () => _pick((p) => photoPath = p),
                                child: Avatar(url: photoPath ?? u?.profileImage, size: 92),
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Center(child: Text('Tap photo to change', style: TextStyle(color: AppColors.mute, fontSize: 12.5))),
                            AppField(label: 'Full Name', controller: name, enabled: !kycLocked),
                            AppField(label: 'Email Address', controller: email, enabled: !kycLocked, keyboardType: TextInputType.emailAddress),
                            AppField(label: 'Mobile Number', controller: phone, enabled: false, keyboardType: TextInputType.phone),
                            AppField(label: 'Date of Birth (YYYY-MM-DD)', controller: dob, enabled: !kycLocked),
                            if (!widget.edit) ...[
                              AppField(label: 'Address', controller: address, enabled: !kycLocked),
                              const SizedBox(height: 18),
                              const Text('User type', style: TextStyle(fontSize: 13, color: AppColors.mute)),
                              const SizedBox(height: 8),
                              DropdownButtonFormField<String>(
                                key: ValueKey('user-type-$userType'),
                                initialValue: userType,
                                icon: typeLocked
                                    ? const Icon(Icons.lock_outline_rounded, size: 18, color: AppColors.mute)
                                    : null,
                                items: const [
                                  DropdownMenuItem(value: 'painter', child: Text('Painter')),
                                  DropdownMenuItem(value: 'contractor', child: Text('Contractor')),
                                ],
                                onChanged: typeLocked ? null : (v) => setState(() => userType = v ?? 'painter'),
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: typeLocked ? const Color(0xFFF3EEEA) : const Color(0xFFFCF9F7),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                                ),
                              ),
                              if (states.isNotEmpty) ...[
                                const SizedBox(height: 18),
                                const Text('State', style: TextStyle(fontSize: 13, color: AppColors.mute)),
                                const SizedBox(height: 8),
                                DropdownButtonFormField<String>(
                                  key: ValueKey('state-$stateId'),
                                  initialValue: states.any((s) => s.id == stateId) ? stateId : null,
                                  icon: kycLocked
                                      ? const Icon(Icons.lock_outline_rounded, size: 18, color: AppColors.mute)
                                      : null,
                                  items: states.map((s) => DropdownMenuItem(value: s.id, child: Text(s.name))).toList(),
                                  onChanged: kycLocked
                                      ? null
                                      : (v) async {
                                          if (v == null) return;
                                          setState(() {
                                            stateId = v;
                                            districtId = null;
                                            talukId = null;
                                            districts = [];
                                            taluks = [];
                                          });
                                          districts = await state.api.getDistricts(stateId: v);
                                          if (mounted) setState(() {});
                                        },
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: kycLocked ? const Color(0xFFF3EEEA) : const Color(0xFFFCF9F7),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                                  ),
                                ),
                              ],
                              AppField(label: 'City', controller: city, enabled: !kycLocked),
                              AppField(label: 'Pincode', controller: pincode, enabled: !kycLocked, keyboardType: TextInputType.number),
                              AppField(label: 'Location', controller: location, enabled: !kycLocked),
                              AppField(label: 'Work location', controller: work, enabled: !kycLocked),
                            ],
                            const SizedBox(height: 18),
                            const Text('District', style: TextStyle(fontSize: 13, color: AppColors.mute)),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<String>(
                              key: ValueKey('district-$districtId'),
                              initialValue: districts.any((d) => d.id == districtId) ? districtId : null,
                              icon: kycLocked
                                  ? const Icon(Icons.lock_outline_rounded, size: 18, color: AppColors.mute)
                                  : null,
                              items: districts.map((d) => DropdownMenuItem(value: d.id, child: Text(d.name))).toList(),
                              onChanged: kycLocked
                                  ? null
                                  : (v) async {
                                      setState(() {
                                        districtId = v;
                                        talukId = null;
                                        taluks = [];
                                      });
                                      if (v != null) {
                                        taluks = await state.api.getTaluks(districtId: v);
                                        if (mounted) setState(() {});
                                      }
                                    },
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: kycLocked ? const Color(0xFFF3EEEA) : const Color(0xFFFCF9F7),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                            ),
                            const SizedBox(height: 18),
                            const Text('Taluk', style: TextStyle(fontSize: 13, color: AppColors.mute)),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<String>(
                              key: ValueKey('taluk-$districtId-$talukId'),
                              initialValue: taluks.any((t) => t.id == talukId) ? talukId : null,
                              icon: kycLocked
                                  ? const Icon(Icons.lock_outline_rounded, size: 18, color: AppColors.mute)
                                  : null,
                              items: taluks.map((t) => DropdownMenuItem(value: t.id, child: Text(t.name))).toList(),
                              onChanged: kycLocked ? null : (v) => setState(() => talukId = v),
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: kycLocked ? const Color(0xFFF3EEEA) : const Color(0xFFFCF9F7),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                            ),
                            AppField(label: 'Aadhaar Number', controller: aadhaar, enabled: !identityLocked, keyboardType: TextInputType.number),
                            AppField(label: 'PAN Number (Optional)', controller: pan, enabled: !identityLocked),
                            const SizedBox(height: 18),
                            const Text('Aadhaar images', style: TextStyle(fontSize: 13, color: AppColors.mute)),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: _AadhaarUpload(
                                    label: 'Aadhaar front',
                                    localPath: aadhaarFrontPath,
                                    remoteUrl: u?.aadhaarFront,
                                    locked: identityLocked,
                                    onTap: () => _pick((p) => aadhaarFrontPath = p),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _AadhaarUpload(
                                    label: 'Aadhaar back',
                                    localPath: aadhaarBackPath,
                                    remoteUrl: u?.aadhaarBack,
                                    locked: identityLocked,
                                    onTap: () => _pick((p) => aadhaarBackPath = p),
                                  ),
                                ),
                              ],
                            ),
                            AppField(label: 'Bank Name', controller: bank, enabled: !bankLocked),
                            AppField(label: 'Account Number', controller: account, enabled: !bankLocked, keyboardType: TextInputType.number),
                            AppField(label: 'IFSC Code', controller: ifsc, enabled: !bankLocked),
                            if (!widget.edit) ...[
                              AppField(label: 'Nominee', controller: nominee, enabled: !kycLocked),
                              AppField(label: 'Nominee address', controller: nomineeAddress, enabled: !kycLocked),
                              AppField(label: 'Relation', controller: relation, enabled: !kycLocked),
                            ],
                            AppField(
                              label: 'Referral Code (Optional)',
                              controller: referral,
                              enabled: !referralLocked,
                            ),
                            const Padding(
                              padding: EdgeInsets.only(top: 10),
                              child: Text(
                                'Using a referral code gives you bonus points when you complete your KYC. Do not enter your own code here.',
                                style: TextStyle(color: AppColors.mute, fontSize: 13, height: 1.55),
                              ),
                            ),
                            const SizedBox(height: 18),
                            CheckboxListTile(
                              value: consent,
                              onChanged: (v) => setState(() => consent = v ?? false),
                              contentPadding: EdgeInsets.zero,
                              controlAffinity: ListTileControlAffinity.leading,
                              title: Wrap(
                                children: [
                                  const Text('I give my consent to provide the data for KYC verification and I agree to the '),
                                  GestureDetector(
                                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyScreen())),
                                    child: const Text('Privacy Policy and Terms', style: TextStyle(decoration: TextDecoration.underline, color: Color(0xFF5A3323))),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            PrimaryButton(label: approved ? 'Save Details' : 'Submit KYC Details', busy: saving, enabled: consent, onTap: _submit),
                            if (widget.gate)
                              TextButton(
                                onPressed: () async {
                                  await state.signOut();
                                },
                                child: const Text('Sign Out'),
                              ),
                          ],
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pendingView(AppState state, UserProfile? u) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      children: [
        SoftCard(
          child: Column(
            children: [
              const Icon(Icons.hourglass_top_rounded, size: 42, color: Color(0xFF5A3323)),
              const SizedBox(height: 14),
              const Text('KYC pending', style: TextStyle(fontSize: 22)),
              const SizedBox(height: 8),
              Text(
                u?.message.isNotEmpty == true
                    ? u!.message
                    : 'Your details were submitted and are waiting for admin approval.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.mute, height: 1.55),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        if ((u?.aadhaarFront ?? '').isNotEmpty || (u?.aadhaarBack ?? '').isNotEmpty)
          Row(
            children: [
              Expanded(child: _AadhaarUpload(label: 'Aadhaar front', remoteUrl: u?.aadhaarFront, locked: true)),
              const SizedBox(width: 12),
              Expanded(child: _AadhaarUpload(label: 'Aadhaar back', remoteUrl: u?.aadhaarBack, locked: true)),
            ],
          ),
        const SizedBox(height: 18),
        PrimaryButton(
          label: 'Refresh status',
          outlined: true,
          onTap: () {
            setState(() => loading = true);
            _load();
          },
        ),
        if (widget.gate)
          TextButton(
            onPressed: () => state.signOut(),
            child: const Text('Sign Out'),
          ),
      ],
    );
  }
}

class _AadhaarUpload extends StatelessWidget {
  const _AadhaarUpload({
    required this.label,
    this.localPath,
    this.remoteUrl,
    this.locked = false,
    this.onTap,
  });

  final String label;
  final String? localPath;
  final String? remoteUrl;
  final bool locked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final preview = (localPath != null && localPath!.isNotEmpty) ? localPath! : (remoteUrl ?? '');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: locked ? null : onTap,
          child: Container(
            height: 118,
            decoration: BoxDecoration(
              color: const Color(0xFFFCF9F7),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFEBDFD8)),
            ),
            clipBehavior: Clip.antiAlias,
            child: preview.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add_photo_alternate_outlined, color: locked ? AppColors.mute : const Color(0xFF5A3323)),
                        const SizedBox(height: 6),
                        Text(locked ? 'Locked' : 'Upload image', style: const TextStyle(fontSize: 12.5, color: AppColors.mute)),
                      ],
                    ),
                  )
                : Stack(
                    fit: StackFit.expand,
                    children: [
                      AppImage(preview, fit: BoxFit.cover),
                      if (locked)
                        const Positioned(
                          top: 8,
                          right: 8,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Color(0xCCFFFFFF),
                              shape: BoxShape.circle,
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(6),
                              child: Icon(Icons.lock_outline_rounded, size: 16, color: AppColors.mute),
                            ),
                          ),
                        )
                      else
                        const Align(
                          alignment: Alignment.bottomCenter,
                          child: ColoredBox(
                            color: Color(0x99000000),
                            child: SizedBox(
                              width: double.infinity,
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 6),
                                child: Text('Change image', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 12)),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 12.5, color: AppColors.mute)),
      ],
    );
  }
}
