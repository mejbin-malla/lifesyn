import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:lifesync/services/api_service.dart';
import 'package:lifesync/models/post.dart';

void main() {
  group('ApiService', () {
    test('fetchPosts parses JSON and returns list of Post', () async {
      // prepare a fake response that mimics the JSONPlaceholder data
      final fakePosts = [
        {
          'userId': 1,
          'id': 1,
          'title': 'Test title',
          'body': 'Test body',
        }
      ];

      final client = MockClient((request) async {
        return http.Response(json.encode(fakePosts), 200,
            headers: {'content-type': 'application/json'});
      });

      final service = ApiService(client: client);
      final posts = await service.fetchPosts();

      expect(posts, isA<List<Post>>());
      expect(posts.length, 1);
      expect(posts.first.id, equals(1));
      expect(posts.first.title, equals('Test title'));
    });

    test('fetchPosts throws when server returns error', () async {
      final client = MockClient((request) async {
        return http.Response('Not found', 404);
      });

      final service = ApiService(client: client);

      expect(service.fetchPosts(), throwsException);
    });
  });
}
