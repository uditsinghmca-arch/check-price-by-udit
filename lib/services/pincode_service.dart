import 'dart:convert';

import 'package:http/http.dart' as http;

import '../data/platforms_and_pincodes.dart';
import '../models/models.dart';

class PinCodeService {
  PinCodeService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Resolves a 6-digit Indian PIN code using India Post's free public API,
  /// with instant preset hits and graceful offline fallback.
  Future<PinCodeInfo> lookup(String rawPin) async {
    final pin = rawPin.trim();
    if (!IndianPinCodes.isValidPinCode(pin)) {
      throw const FormatException('Enter a valid 6-digit Indian PIN code');
    }

    final preset = IndianPinCodes.exactMatch(pin);
    if (preset != null) {
      return preset;
    }

    try {
      final uri = Uri.parse('https://api.postalpincode.in/pincode/$pin');
      final response = await _client
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is List && decoded.isNotEmpty) {
          final first = decoded.first as Map<String, dynamic>;
          final status = first['Status'] as String?;
          final offices = first['PostOffice'] as List<dynamic>?;
          if (status == 'Success' && offices != null && offices.isNotEmpty) {
            final po = offices.first as Map<String, dynamic>;
            final area = (po['Name'] as String? ?? '').trim();
            final district = (po['District'] as String? ?? '').trim();
            final state = (po['State'] as String? ?? 'India').trim();
            final city = district.isNotEmpty ? district : (po['Block'] as String? ?? state);
            return PinCodeInfo(
              pinCode: pin,
              area: area,
              city: city,
              state: state,
              zoneTier: IndianPinCodes.inferZoneTier(pin, cityHint: city),
              fromLiveApi: true,
            );
          }
        }
      }
    } catch (_) {
      // Fall back cleanly to offline Indian postal circle mapping.
    }

    return IndianPinCodes.offlineLookup(pin);
  }
}
