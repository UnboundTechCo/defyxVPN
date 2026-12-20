import 'package:defyx_vpn/features/premium/data/dtos/login_response_dto.dart';
import 'package:defyx_vpn/features/premium/data/dtos/plans_dto.dart';
import 'package:flutter_test/flutter_test.dart';

// The DTO fields are camelCase in Dart; the server's JSON keys stay
// snake_case.
void main() {
  test('LoginResponse reads and writes access_token', () {
    final login = LoginResponse.fromJson({'access_token': 'abc'});
    expect(login.accessToken, 'abc');
    expect(login.toJson(), {'access_token': 'abc'});
    expect(login.tokens.refreshToken, isNull);
  });

  test('LoginResponse reads the refresh-mode tokens', () {
    final login = LoginResponse.fromJson({
      'access_token': 'abc',
      'refresh_token': 'r.1.sig',
      'expires_in': 900,
    });
    expect(login.tokens.accessToken, 'abc');
    expect(login.tokens.refreshToken, 'r.1.sig');
    expect(login.tokens.expiresIn, 900);
  });

  test('PlansResponse keeps the server keys', () {
    const json = {
      'id': 7,
      'name': 'Gold',
      'description': 'Fast',
      'duration_days': 90,
      'bandwidth_limit': 500,
      'price': 9.5,
      'international_price_multiplier': 1.2,
    };
    final plan = PlansResponse.fromJson(json);
    expect(plan.durationDays, 90);
    expect(plan.bandwidthLimit, 500);
    expect(plan.internationalPriceMultiplier, 1.2);
    expect(plan.toJson(), json);
    expect(plan.copyWith(durationDays: 30).durationDays, 30);
    expect(plan.toString(), contains('durationDays: 90'));
  });
}
