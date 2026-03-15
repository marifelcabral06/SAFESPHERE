import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/report.dart';

class SafetyTip {
  final int id;
  final String title;
  final String body;
  final String icon;

  SafetyTip({required this.id, required this.title, required this.body, required this.icon});

  factory SafetyTip.fromJson(int index, Map<String, dynamic> json) {
    const icons = ['🔥', '💧', '⚡', '🚨', '🛡️'];
    return SafetyTip(
      id: json['id'] ?? index,
      title: (json['title'] as String? ?? '').split(' ').take(6).join(' '),
      body: (json['body'] as String? ?? '').split('\n').first,
      icon: icons[index % icons.length],
    );
  }
}

class ApiService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';

  static Future<List<Report>> fetchApiReports({int limit = 10}) async {
    final uri = Uri.parse('$_baseUrl/posts?_limit=$limit');
    final response = await http.get(uri, headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    }).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = jsonDecode(response.body);
      return jsonList.map((json) => Report.fromJson(json)).toList();
    } else {
      throw Exception('Server error: \${response.statusCode}');
    }
  }

  static Future<List<SafetyTip>> fetchSafetyTips() async {
    final uri = Uri.parse('$_baseUrl/posts?_limit=5&userId=1');
    final response = await http.get(uri).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = jsonDecode(response.body);
      return jsonList.asMap().entries
          .map((e) => SafetyTip.fromJson(e.key, e.value))
          .toList();
    } else {
      throw Exception('Failed to load tips: \${response.statusCode}');
    }
  }
}