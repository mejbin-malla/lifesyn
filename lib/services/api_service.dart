import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/post.dart';

/// Simple singleton service that demonstrates performing a GET request
/// against an external API (JSONPlaceholder).  This mirrors a typical
/// REST integration: fetch the data, decode JSON, map into Dart objects.

class ApiService {
  final http.Client _client;
  final String _baseUrl = 'https://jsonplaceholder.typicode.com';

  /// Create an ApiService.  A custom [http.Client] may be provided for
  /// testing; otherwise a default client is used.
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  /// Fetches a list of posts.  Throws an exception if the HTTP call fails
  /// so that callers can handle loading/error states appropriately.
  Future<List<Post>> fetchPosts() async {
    final uri = Uri.parse('$_baseUrl/posts');
    final response = await _client.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Failed to load posts (${response.statusCode})');
    }

    final List<dynamic> jsonList = json.decode(response.body) as List<dynamic>;
    return jsonList
        .map((e) => Post.fromMap(e as Map<String, dynamic>))
        .toList();
  }
}
