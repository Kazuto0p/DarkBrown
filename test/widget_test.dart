import 'package:darkbrown/config/api_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('API base URL is set in one place', () {
    expect(ApiConfig.baseUrl, 'https://darkbrown.astack.co/backend/public');
    expect(ApiConfig.uri('getDetails').toString(), 'https://darkbrown.astack.co/backend/public/getDetails');
  });
}
