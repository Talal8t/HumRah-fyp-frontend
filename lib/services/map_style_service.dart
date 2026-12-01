import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:fyp/config/api_config.dart';

class MapStyleService {
  // Backend se existing map style hasil karo
  Future<String> getMapStyle() async {
    final baseUrl = ApiConfig.baseUrl;

    final url = Uri.parse('$baseUrl/maps/styles/humrah-light.json?v=4');

    // Map style JSON download karo
    final response = await http.get(url).timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Unable to load map style.');
    }

    // JSON string ko Dart Map mein convert karo
    final Map<String, dynamic> style = jsonDecode(response.body);

    // Glyphs ka absolute URL banao
    style['glyphs'] = '$baseUrl/maps/fonts/{fontstack}/{range}.pbf';

    // Sprite icons ka absolute URL banao
    style['sprite'] = '$baseUrl/maps/sprites/sprite';

    // Existing vector tile source hasil karo
    final source = style['sources']['humrah'];

    // Local backend ka tile URL set karo
    source['tiles'] = ['$baseUrl/api/tiles/{z}/{x}/{y}.pbf'];

    // Updated style ko JSON string mein convert karo
    return jsonEncode(style);
  }
}
