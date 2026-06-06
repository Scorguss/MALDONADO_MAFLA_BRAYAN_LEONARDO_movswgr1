import 'package:flutter/material.dart';

import '../models/post.dart';
import '../services/post_service.dart';

class PostProvider extends ChangeNotifier {
  final PostService _postService;

  Post? _post;
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  PostProvider({PostService? postService})
      : _postService = postService ?? PostService();

  Post? get post => _post;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<void> fetchPost(int id) async {
    _setLoading(true);
    _clearMessages();

    try {
      _post = await _postService.fetchPost(id);
      _successMessage = 'Post $id cargado correctamente';
    } on PostServiceException catch (e) {
      _errorMessage = e.message;
      _post = null;
    } catch (e) {
      _errorMessage = 'Error de red: $e';
      _post = null;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updatePost(Post post) async {
    _setLoading(true);
    _clearMessages();

    try {
      final updated = await _postService.updatePost(post);
      _post = updated;
      _successMessage = 'Post ${updated.id} actualizado (HTTP 200 OK)';
    } on PostServiceException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      _errorMessage = 'Error de red: $e';
    } finally {
      _setLoading(false);
    }
  }

  void clearPost() {
    _post = null;
    _clearMessages();
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _clearMessages() {
    _errorMessage = null;
    _successMessage = null;
  }

  @override
  void dispose() {
    _postService.dispose();
    super.dispose();
  }
}
