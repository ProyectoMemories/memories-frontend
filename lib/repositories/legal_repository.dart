import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memories_api/memories_api.dart';

import 'api_client.dart';
import 'api_error.dart';

/// Textos legales que entrega la API (D84). Es público: no lleva token.
class LegalRepository {
  LegalRepository({required this._api});

  final LegalApi _api;

  /// La política de privacidad vigente (`GET /legal/privacy-policy`), la
  /// misma versión que se guarda al registrarse (RN-50).
  Future<PrivacyPolicy> privacyPolicy() async {
    final Response<PrivacyPolicyResponse> response;
    try {
      response = await _api.getPrivacyPolicyApiV1LegalPrivacyPolicyGet();
    } on DioException catch (error) {
      throw ApiError.fromDio(error);
    }
    final body = response.data;
    if (body == null) throw const ApiError(ApiErrorCode.unknown);
    return PrivacyPolicy(version: body.version, text: body.text);
  }
}

/// Política de privacidad sin tipos del cliente generado (CLAUDE.md §7).
class PrivacyPolicy {
  const PrivacyPolicy({required this.version, required this.text});

  final String version;

  /// Markdown sencillo: títulos, párrafos, listas y negritas (D84).
  final String text;
}

final legalRepositoryProvider = Provider<LegalRepository>(
  (ref) => LegalRepository(api: ref.watch(memoriesApiProvider).getLegalApi()),
);
