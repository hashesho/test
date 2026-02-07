import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../services/firebase_service.dart';

class SimpleTestScreen extends StatefulWidget {
  const SimpleTestScreen({super.key});

  @override
  State<SimpleTestScreen> createState() => _SimpleTestScreenState();
}

class _SimpleTestScreenState extends State<SimpleTestScreen> {
  String _testResult = 'Press button to test current user role';
  bool _isLoading = false;

  Future<void> _checkUserRole() async {
    setState(() {
      _isLoading = true;
      _testResult = 'Checking user role from Firestore...';
    });

    try {
      final userId = FirebaseService.currentUserId;
      final token = FirebaseService.idToken;
      
      if (userId != null && token != null) {
        // Get user profile from Firestore to check role
        final profileUrl = Uri.parse('https://firestore.googleapis.com/v1/projects/laqily-404f2/databases/laqily/documents/userProfiles/$userId?key=AIzaSyCmu3Qi0gRCyAenVuZEnXF7SaTarhnG-_k');
        
        final response = await http.get(
          profileUrl,
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        );
        
        String role = 'Unknown';
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final fields = data['fields'] ?? {};
          role = fields['role']?['stringValue'] ?? 'No profile found';
        }
        
        setState(() {
          _testResult = '✅ User Authentication Status:\n\n'
                      '📋 User ID: $userId\n'
                      '🔐 Token: ${token?.substring(0, 20)}...\n'
                      '👤 Role from Firestore: $role\n\n'
                      '🔥 Security Rules Check:\n'
                      'If role = "admin" → Should have full access\n'
                      'If role = "owner" → Should have restaurant access\n'
                      'If role = "customer" → Should have customer access\n\n'
                      '🎯 Test database operations below!';
        });
      } else {
        setState(() {
          _testResult = '❌ Not authenticated\n'
                      'Please sign in first using Firebase Auth';
        });
      }
    } catch (e) {
      setState(() {
        _testResult = '❌ Error checking user role: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Role Test'),
        backgroundColor: const Color(0xFF0FD529),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Test Result Display
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Test Results:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(_testResult),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              
              // Check User Role Button
              ElevatedButton(
                onPressed: _isLoading ? null : _checkUserRole,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('🔍 Check User Role from Firestore'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
