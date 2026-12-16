import 'dart:convert';
import 'package:http/http.dart' as http;

// Jalankan dengan:
// flutter run --dart-define=API_KEY=sk-xxxx
// (opsional) --dart-define=API_URL=... --dart-define=API_MODEL=...
// JANGAN taruh API key di kode / commit ke GitHub.
class AiService {
  static const _key = String.fromEnvironment('API_KEY');
  static const _url = String.fromEnvironment('API_URL',
      defaultValue: 'https://openrouter.ai/api/v1/chat/completions');
  static const _model =
      String.fromEnvironment('API_MODEL', defaultValue: 'deepseek/deepseek-chat');

  Future<String> analyze(String csv) async {
    if (_key.isEmpty) {
      throw Exception('API_KEY belum diisi. Jalankan dengan --dart-define=API_KEY=...');
    }
    final res = await http.post(
      Uri.parse(_url),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_key',
      },
      body: jsonEncode({
        'model': _model,
        'messages': [
          {
            'role': 'system',
            'content':
                'Kamu asisten jurnal mood. Jawab dalam Bahasa Indonesia, singkat, ramah.'
          },
          {
            'role': 'user',
            'content':
                'Berikut data jurnal mood saya (CSV: date, slot, mood 1-5, stress 1-5, note). '
                'Kolom slot adalah waktu pengisian: pagi, siang, sore, atau malam.\n'
                'Mood 5 = sangat baik, stress 5 = sangat tinggi.\n'
                'Berikan: 1) ringkasan pola, 2) pola berdasarkan waktu dalam sehari '
                '(kapan stres paling tinggi dan mood paling baik), '
                '3) hubungan mood dan stres, 4) tiga saran praktis.\n\n$csv'
          },
        ],
      }),
    );
    if (res.statusCode != 200) {
      throw Exception('API error ${res.statusCode}: ${res.body}');
    }
    final data = jsonDecode(utf8.decode(res.bodyBytes));
    return data['choices'][0]['message']['content'] as String;
  }
}
