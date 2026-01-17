import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseApiService {
    // Fetch exam questions from Supabase
    Future<List<Map<String, dynamic>>> getExamQuestions() async {
      final response = await _client.from('exam_questions').select();
      return List<Map<String, dynamic>>.from(response);
    }
  final SupabaseClient _client;

  SupabaseApiService([SupabaseClient? client]) : _client = client ?? Supabase.instance.client;

  Future<dynamic> get(String endpoint) async {
    try {
      final response = await _client.from(endpoint).select();
      return response;
    } catch (e) {
      throw Exception('GET request failed: $e');
    }
  }

  Future<dynamic> post(String endpoint, {required Map<String, dynamic> body}) async {
    try {
      final response = await _client.from(endpoint).insert(body);
      return response;
    } catch (e) {
      throw Exception('POST request failed: $e');
    }
  }

  Future<AuthResponse> signIn(String email, String password) async {
    return await _client.auth.signInWithPassword(email: email, password: password);
  }
                  // Fetch user profile by id
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    final response = await _client.from('users').select().eq('id', userId).single();
    return response;
  }

                  // Update user profile by id
  Future<void> updateUserProfile(String userId, Map<String, dynamic> data) async {
    await _client.from('users').update(data).eq('id', userId);
  }
                // Fetch reviews for a project
  Future<List<Map<String, dynamic>>> getReviewsByProjectId(dynamic projectId) async {
    final response = await _client.from('reviews').select().eq('project_id', projectId).order('created_at');
    return List<Map<String, dynamic>>.from(response);
  }

                // Add a review to a project
  Future<void> addReview(dynamic projectId, Map<String, dynamic> review) async {
    await _client.from('reviews').insert({
      ...review,
      'project_id': projectId,
    });
  }
              // Fetch messages for a workspace
  Future<List<Map<String, dynamic>>> getMessagesByWorkspaceId(dynamic workspaceId) async {
    final response = await _client.from('messages').select().eq('workspace_id', workspaceId).order('created_at');
    return List<Map<String, dynamic>>.from(response);
  }

              // Send a message to a workspace
  Future<void> sendMessage(dynamic workspaceId, Map<String, dynamic> message) async {
    await _client.from('messages').insert({
      ...message,
      'workspace_id': workspaceId,
    });
  }
            // Fetch wallet info for a user
  Future<Map<String, dynamic>?> getWallet(String userId) async {
    final response = await _client.from('wallet').select().eq('user_id', userId).single();
    return response;
  }
          // Fetch applicants for a project by project id
  Future<List<Map<String, dynamic>>> getApplicantsByProjectId(dynamic projectId) async {
    final response = await _client.from('applicants').select().eq('project_id', projectId);
    return List<Map<String, dynamic>>.from(response);
  }
        // Fetch a single workspace by id
  Future<Map<String, dynamic>?> getWorkspaceById(dynamic id) async {
    final response = await _client.from('workspaces').select().eq('id', id).single();
    return response;
  }
      // Fetch a single project by id
  Future<Map<String, dynamic>?> getProjectById(dynamic id) async {
    final response = await _client.from('projects').select().eq('id', id).single();
    return response;
  }
    // Fetch projects from Supabase
  Future<List<Map<String, dynamic>>> getProjects() async {
    final response = await _client.from('projects').select();
    return List<Map<String, dynamic>>.from(response);
  }

  // Example: Signup
  Future<AuthResponse> signUp(String email, String password, {Map<String, dynamic>? data}) async {
    return await _client.auth.signUp(email: email, password: password, data: data);
  }


  // Add more methods for your API needs...
}
