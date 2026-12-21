import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// Erro de chamada à API, já com mensagem pronta para mostrar ao usuário.
class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;

  /// Código HTTP, ou null quando nem chegou a haver resposta (servidor fora do ar, timeout, CORS).
  final int? statusCode;

  @override
  String toString() => message;
}

/// Cliente HTTP do back-end.
///
/// - Injeta `Authorization: Bearer <token>` quando [token] está definido.
/// - Converte o erro padrão da API (`{"erro": "..."}`) em [ApiException].
/// - Se uma chamada autenticada receber 401, chama [onUnauthorized] (a sessão expirou).
class ApiClient {
  ApiClient({required this.baseUrl, http.Client? httpClient})
      : _http = httpClient ?? http.Client();

  final String baseUrl;
  final http.Client _http;

  String? token;
  void Function()? onUnauthorized;

  static const Duration _timeout = Duration(seconds: 15);

  Future<dynamic> get(String path) => _enviar('GET', path);

  Future<dynamic> post(String path, {Object? body}) =>
      _enviar('POST', path, body: body);

  Future<dynamic> _enviar(String metodo, String path, {Object? body}) async {
    final autenticada = token != null;
    final request = http.Request(metodo, Uri.parse('$baseUrl$path'))
      ..headers['Accept'] = 'application/json';
    if (autenticada) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    if (body != null) {
      request.headers['Content-Type'] = 'application/json; charset=utf-8';
      request.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      final streamed = await _http.send(request).timeout(_timeout);
      response = await http.Response.fromStream(streamed);
    } on TimeoutException {
      throw ApiException('O servidor demorou demais para responder. Tente novamente.');
    } on http.ClientException {
      throw ApiException(
          'Não foi possível conectar ao servidor. Verifique se o back-end está rodando.');
    }
    return _tratar(response, autenticada);
  }

  dynamic _tratar(http.Response response, bool autenticada) {
    final texto = utf8.decode(response.bodyBytes, allowMalformed: true);
    dynamic json;
    if (texto.isNotEmpty) {
      try {
        json = jsonDecode(texto);
      } on FormatException {
        json = null;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return json;
    }
    if (response.statusCode == 401 && autenticada) {
      onUnauthorized?.call();
    }
    throw ApiException(_mensagemDeErro(response.statusCode, json),
        statusCode: response.statusCode);
  }

  String _mensagemDeErro(int status, dynamic json) {
    if (json is Map && json['erro'] is String) {
      return json['erro'] as String;
    }
    if (status == 401) return 'Sessão expirada. Entre novamente.';
    if (status == 403) return 'Acesso não permitido.';
    if (status >= 500) return 'Erro no servidor. Tente novamente em instantes.';
    return 'Erro inesperado (código $status).';
  }
}
