import '../config/api_config.dart';
import '../models/models.dart';
import 'api_client.dart';

class ApiService {
  ApiService(this.client);
  final ApiClient client;

  Future<Map<String, dynamic>> signup(String phone) =>
      client.post('signup', fields: {'phone': phone}, auth: false);

  Future<Map<String, dynamic>> genOtp(String phone) =>
      client.post('genOtp', fields: {'phone': phone}, auth: false);

  Future<Map<String, dynamic>> verifyOtp(String userId, String otp) =>
      client.post('verifyOtp', fields: {'user_id': userId, 'otp': otp}, auth: false);

  Future<UserProfile> getDetails() async {
    final json = await client.post('getDetails');
    if (json['user_details'] == null) {
      throw ApiException(apiMsg(json, 'Could not load profile'));
    }
    return UserProfile.fromDetails(json);
  }

  Future<Map<String, dynamic>> updateKyc({
    required Map<String, String> fields,
    Map<String, String>? files,
  }) {
    return client.multipart('kyc', fields: fields, files: files);
  }

  Future<List<StateItem>> getStates() async {
    final json = await client.post('getStates');
    return apiList(json['details']).map(StateItem.fromJson).toList();
  }

  Future<List<DistrictItem>> getDistricts({String? stateId}) async {
    final json = await client.post(
      'getDistricts',
      fields: {if (stateId != null && stateId.isNotEmpty) 'state_id': stateId},
    );
    return apiList(json['details']).map(DistrictItem.fromJson).toList();
  }

  Future<List<TalukItem>> getTaluks({String? districtId, String? district}) async {
    final json = await client.post('getTaluks', fields: {
      if (districtId != null && districtId.isNotEmpty) 'district_id': districtId,
      if (district != null && district.isNotEmpty) 'district': district,
    });
    return apiList(json['details']).map(TalukItem.fromJson).toList();
  }

  Future<List<InviteOffer>> inviteOffer() async {
    final json = await client.post('inviteOffer');
    return apiList(json['inviteoffer']).map(InviteOffer.fromJson).toList();
  }

  Future<List<TxnItem>> transactions() async {
    final json = await client.post('transactions');
    return apiList(json['details']).map(TxnItem.fromJson).toList();
  }

  Future<ProductItem> getProductById(String prodId) async {
    final json = await client.post('getProductById', fields: {'prod_id': prodId});
    if (!apiOk(json)) throw ApiException(apiMsg(json));
    return ProductItem.fromJson(apiMap(json['product_details']));
  }

  Future<List<CategoryItem>> getCategories() async {
    final json = await client.post('getCategories');
    if (!apiOk(json)) throw ApiException(apiMsg(json));
    return apiList(json['category_details']).map(CategoryItem.fromJson).toList();
  }

  Future<List<ProductItem>> getProducts(String catId) async {
    final json = await client.post('getProducts', fields: {'cat_id': catId});
    if (!apiOk(json)) throw ApiException(apiMsg(json));
    return apiList(json['products']).map(ProductItem.fromJson).toList();
  }

  Future<List<OfferItem>> getOffers() async {
    final json = await client.post('getOffers');
    if (!apiOk(json)) throw ApiException(apiMsg(json));
    return apiList(json['offers']).map(OfferItem.fromJson).toList();
  }

  Future<OfferItem> offerDetails(String offerId) async {
    final json = await client.post('offerDetails', fields: {'offer_id': offerId});
    if (!apiOk(json)) throw ApiException(apiMsg(json));
    final offer = OfferItem.fromJson(apiMap(json['offer_detail']));
    final images = apiList(json['offer_images']);
    if (offer.image.isEmpty && images.isNotEmpty) {
      return OfferItem(
        id: offer.id,
        name: offer.name,
        points: offer.points,
        fromDate: offer.fromDate,
        toDate: offer.toDate,
        instaCash: offer.instaCash,
        offerAmount: offer.offerAmount,
        details: offer.details,
        image: s(images.first['img']),
        productTitle: offer.productTitle,
        otherOffer: offer.otherOffer,
      );
    }
    return offer;
  }

  Future<Map<String, dynamic>> selectTask(String offerId) =>
      client.post('selectTask', fields: {'offer_id': offerId});

  Future<List<OfferItem>> myTasks() async {
    final json = await client.post('myTasks');
    if (!apiOk(json)) return [];
    return apiList(json['details']).map(OfferItem.fromJson).toList();
  }

  Future<Map<String, dynamic>> scanQr({
    required String code,
    String? redeemId,
    bool manual = false,
    String location = '',
    String latitude = '',
    String longitude = '',
  }) {
    return client.post('scanqrcode', fields: {
      'code': code,
      'version': ApiConfig.scanVersion,
      if (manual) 'manual_entry': '1',
      if (redeemId != null && redeemId.isNotEmpty) 'redeem_id': redeemId,
      if (location.isNotEmpty) 'location': location,
      if (latitude.isNotEmpty) 'latitude': latitude,
      if (longitude.isNotEmpty) 'longitude': longitude,
    });
  }

  Future<Map<String, dynamic>> cashWithdrawal(String cash, String message) =>
      client.post('cashWithdrawal', fields: {'cash': cash, 'message': message});

  Future<Map<String, dynamic>> logout() => client.post('logout');

  Future<Map<String, dynamic>> deleteAccount() =>
      client.post('deleteAccount', fields: {'confirm': '1'});

  Future<Map<String, dynamic>> getReferralRewards() => client.post('getReferralRewards');
}
