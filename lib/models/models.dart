import '../api/api_client.dart';

class UserProfile {
  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.points,
    required this.cash,
    required this.kycStatus,
    required this.kycPending,
    required this.kycEditable,
    required this.bankEditable,
    required this.referralEditable,
    required this.invitationCode,
    required this.district,
    required this.taluk,
    required this.districtId,
    required this.talukId,
    required this.stateId,
    required this.userType,
    required this.profileImage,
    required this.dateOfBirth,
    required this.address,
    required this.city,
    required this.pincode,
    required this.location,
    required this.workLocation,
    required this.aadhaar,
    required this.pan,
    required this.bank,
    required this.accountNo,
    required this.ifsc,
    required this.nominee,
    required this.nomineeAddress,
    required this.relation,
    required this.referralCode,
    required this.aadhaarFront,
    required this.aadhaarBack,
    required this.message,
    required this.verified,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final double points;
  final double cash;
  final String kycStatus;
  final String kycPending;
  final String kycEditable;
  final String bankEditable;
  final String referralEditable;
  final String invitationCode;
  final String district;
  final String taluk;
  final String districtId;
  final String talukId;
  final String stateId;
  final String userType;
  final String profileImage;
  final String dateOfBirth;
  final String address;
  final String city;
  final String pincode;
  final String location;
  final String workLocation;
  final String aadhaar;
  final String pan;
  final String bank;
  final String accountNo;
  final String ifsc;
  final String nominee;
  final String nomineeAddress;
  final String relation;
  final String referralCode;
  final String aadhaarFront;
  final String aadhaarBack;
  final String message;
  final bool verified;

  String get firstName {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.isEmpty || parts.first.isEmpty ? 'Painter' : parts.first;
  }

  String get maskedAadhaar {
    final digits = aadhaar.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 4) return aadhaar.isEmpty ? '—' : aadhaar;
    return '•••• •••• ${digits.substring(digits.length - 4)}';
  }

  String get maskedPan {
    if (pan.length < 4) return pan.isEmpty ? '—' : pan;
    return '••••••${pan.substring(pan.length - 4)}';
  }

  String get maskedAccount {
    if (accountNo.length < 4) return accountNo.isEmpty ? '—' : accountNo;
    return '•••• ${accountNo.substring(accountNo.length - 4)}';
  }

  factory UserProfile.fromDetails(Map<String, dynamic> json) {
    final user = apiMap(json['user_details']);
    final kyc = s(json['kyc_status'], s(user['kyc_status']));
    return UserProfile(
      id: s(user['id']),
      name: s(user['name']),
      email: s(user['email']),
      phone: s(user['phone']),
      points: n(user['points']),
      cash: n(user['cash']),
      kycStatus: kyc,
      kycPending: s(json['kyc_pending'], '0'),
      kycEditable: s(json['kyc_editable'], kyc == '1' ? '0' : '1'),
      bankEditable: s(json['bank_editable'], '1'),
      referralEditable: s(json['referral_editable'], '1'),
      invitationCode: s(json['invitation_code']),
      district: s(json['district'], s(user['district'])),
      taluk: s(json['taluk'], s(user['taluk'])),
      districtId: s(user['district_id']),
      talukId: s(user['taluk_id']),
      stateId: s(user['state_id'], '18'),
      userType: s(user['user_type'], s(json['user_type'])),
      profileImage: s(json['profile_image'], s(user['profile_image'])),
      dateOfBirth: s(user['dateofbirth']),
      address: s(user['address']),
      city: s(user['city']),
      pincode: s(user['pincode']),
      location: s(user['location']),
      workLocation: s(user['work_location']),
      aadhaar: s(user['aadhar_card'], s(user['aadhaar'])),
      pan: s(user['pan_card'], s(user['pan'])),
      bank: s(user['bank_name'], s(user['bank'])),
      accountNo: s(user['account_number'], s(user['accountno'])),
      ifsc: s(user['ifsc']),
      nominee: s(user['nominee']),
      nomineeAddress: s(user['nominee_address']),
      relation: s(user['nominee_relation'], s(user['relation'])),
      referralCode: s(user['referral_code']),
      aadhaarFront: s(json['aadhaar_front'], s(user['aadhaar_front'])),
      aadhaarBack: s(json['aadhaar_back'], s(user['aadhaar_back'])),
      message: s(json['msg']),
      verified: kyc == '1' && s(user['status'], '1') == '1' && apiOk(json),
    );
  }
}

class CategoryItem {
  CategoryItem({required this.id, required this.name});
  final String id;
  final String name;
  factory CategoryItem.fromJson(Map<String, dynamic> json) =>
      CategoryItem(id: s(json['id']), name: s(json['category'], s(json['name'])));
}

class ProductItem {
  ProductItem({
    required this.id,
    required this.title,
    required this.details,
    required this.rate,
    required this.image,
    this.video = '',
    this.features = const [],
    this.attributes = const [],
  });
  final String id;
  final String title;
  final String details;
  final String rate;
  final String image;
  final String video;
  final List<String> features;
  final List<(String, String)> attributes;

  factory ProductItem.fromJson(Map<String, dynamic> json) => ProductItem(
        id: s(json['id']),
        title: s(json['title']),
        details: s(json['details']),
        rate: s(json['rate']),
        image: s(json['prodimg']),
        video: s(json['video']),
        features: apiList(json['features']).map((e) => s(e['feature'])).where((e) => e.isNotEmpty).toList(),
        attributes: apiList(json['attributes'])
            .map((e) => (s(e['attribute_name']), s(e['attribute_unit'])))
            .toList(),
      );
}

class OfferItem {
  OfferItem({
    required this.id,
    required this.name,
    required this.points,
    required this.fromDate,
    required this.toDate,
    required this.instaCash,
    required this.offerAmount,
    required this.details,
    required this.image,
    required this.productTitle,
    required this.otherOffer,
    this.collected = 0,
    this.percent = 0,
    this.completed = false,
  });

  final String id;
  final String name;
  final double points;
  final String fromDate;
  final String toDate;
  final double instaCash;
  final double offerAmount;
  final String details;
  final String image;
  final String productTitle;
  final String otherOffer;
  final double collected;
  final double percent;
  final bool completed;

  String get validity {
    if (fromDate.isEmpty && toDate.isEmpty) return '';
    return '$fromDate to $toDate';
  }

  factory OfferItem.fromJson(Map<String, dynamic> json) => OfferItem(
        id: s(json['id'], s(json['redeem_id'])),
        name: s(json['redeem_name'], s(json['name'])),
        points: n(json['min_redeem_points'] ?? json['points']),
        fromDate: s(json['from_date']),
        toDate: s(json['to_date']),
        instaCash: n(json['insta_cash']),
        offerAmount: n(json['offer_amount']),
        details: s(json['details'], s(json['description'])),
        image: s(json['img'], s(json['prodimg'])),
        productTitle: s(json['title'], s(json['product_name'])),
        otherOffer: s(json['other_offer']),
        collected: n(json['points_collected']),
        percent: n(json['percentage_completed']),
        completed: s(json['completed']) == '1',
      );
}

class TxnItem {
  TxnItem({
    required this.id,
    required this.batchCode,
    required this.credited,
    required this.deducted,
    required this.date,
    required this.status,
    required this.message,
    required this.title,
    required this.image,
    required this.cashWithdrawal,
    required this.inviteCode,
  });

  final String id;
  final String batchCode;
  final double credited;
  final double deducted;
  final String date;
  final String status;
  final String message;
  final String title;
  final String image;
  final String cashWithdrawal;
  final String inviteCode;

  bool get isWithdrawal => cashWithdrawal == '1' || (deducted > 0 && credited <= 0 && batchCode.isEmpty);
  bool get isScan => batchCode.isNotEmpty;

  factory TxnItem.fromJson(Map<String, dynamic> json) => TxnItem(
        id: s(json['id']),
        batchCode: s(json['batch_code']),
        credited: n(json['credited']),
        deducted: n(json['deducted']),
        date: s(json['date']),
        status: s(json['status']),
        message: s(json['message'], s(json['approval_message'])),
        title: s(json['title']),
        image: s(json['prodimg']),
        cashWithdrawal: s(json['cash_withdrawal']),
        inviteCode: s(json['invite_code']),
      );
}

class StateItem {
  StateItem({required this.id, required this.name});
  final String id;
  final String name;
  factory StateItem.fromJson(Map<String, dynamic> json) =>
      StateItem(id: s(json['id']), name: s(json['state'], s(json['name'])));
}

class DistrictItem {
  DistrictItem({required this.id, required this.name, required this.stateId});
  final String id;
  final String name;
  final String stateId;
  factory DistrictItem.fromJson(Map<String, dynamic> json) =>
      DistrictItem(id: s(json['id']), name: s(json['district']), stateId: s(json['state_id']));
}

class TalukItem {
  TalukItem({required this.id, required this.name, required this.districtId});
  final String id;
  final String name;
  final String districtId;
  factory TalukItem.fromJson(Map<String, dynamic> json) =>
      TalukItem(id: s(json['id']), name: s(json['taluk']), districtId: s(json['district_id']));
}

class InviteOffer {
  InviteOffer({required this.details, required this.points, required this.cash});
  final String details;
  final double points;
  final double cash;
  factory InviteOffer.fromJson(Map<String, dynamic> json) => InviteOffer(
        details: s(json['details']),
        points: n(json['points']),
        cash: n(json['cash']),
      );
}
