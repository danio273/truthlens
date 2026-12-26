import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

const _errorMessages = {
  'limit_exceeded':
      'Limit analiz został wyczerpany. Spróbuj ponownie później.',
  'model_unavailable':
      'Model AI jest teraz przeciążony. Spróbuj ponownie za kilka minut.',
  'search_unavailable':
      'Nie udało się wyszukać źródeł. Spróbuj ponownie za chwilę.',
};

class FactCheckException implements Exception {
  final String message;

  const FactCheckException(this.message);
}

Future<Map<String, dynamic>> factCheck(String fact) async {
  final url = Uri.parse('https://api.truthlens.com.pl/');

  final body = {
    "query": fact,
  };

  final http.Response response;

  try {
    response = await http
        .post(
          url,
          headers: {"Content-Type": "application/json"},
          body: jsonEncode(body),
        )
        .timeout(const Duration(minutes: 2));
  } on TimeoutException {
    throw const FactCheckException(
        'Analiza trwa zbyt długo. Spróbuj ponownie lub skróć tekst.');
  } catch (_) {
    throw const FactCheckException(
        'Brak połączenia z serwerem. Sprawdź połączenie z Internetem.');
  }

  if (response.statusCode != 200) {
    throw FactCheckException(_errorMessage(response.body));
  }

  return jsonDecode(response.body);
}

String _errorMessage(String body) {
  String? code;

  try {
    code = jsonDecode(body)['detail'];
  } catch (_) {
    code = null;
  }

  return _errorMessages[code] ??
      'Wystąpił błąd serwera. Spróbuj ponownie za chwilę.';
}
