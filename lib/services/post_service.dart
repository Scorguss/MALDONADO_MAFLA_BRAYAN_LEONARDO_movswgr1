import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/post.dart';

class PostService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com/posts';

  final http.Client _client;

  PostService({http.Client? client}) : _client = client ?? http.Client();

  Future<Post> fetchPost(int id) async {
    final response = await _client.get(Uri.parse('$_baseUrl/$id'));

    if (response.statusCode == 200) {
      return Post.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    }

    throw PostServiceException(
      'Error al obtener el post: HTTP ${response.statusCode}',
    );
  }

  Future<Post> updatePost(Post post) async {
    final response = await _client.put(
      Uri.parse('$_baseUrl/${post.id}'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(post.toJson()),
    );

    if (response.statusCode == 200) {
      return Post.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    }

    throw PostServiceException(
      'Error al actualizar el post: HTTP ${response.statusCode}',
    );
  }

  void dispose() {
    _client.close();
  }
}

class PostServiceException implements Exception {
  final String message;

  const PostServiceException(this.message);

  @override
  String toString() => message;
}
