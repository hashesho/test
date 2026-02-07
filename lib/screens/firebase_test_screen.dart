import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../services/firebase_service.dart';
import '../utils/database_seeder.dart';
import '../utils/complete_collections_setup.dart';
import '../utils/admin_setup_helper.dart';

class FirebaseTestScreen extends StatefulWidget {
  const FirebaseTestScreen({super.key});

  @override
  State<FirebaseTestScreen> createState() => _FirebaseTestScreenState();
}

class _FirebaseTestScreenState extends State<FirebaseTestScreen> {
  String _testResult = 'Press buttons to setup Firestore database';
  bool _isLoading = false;
  String _authStatus = 'Not checked';

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    setState(() {
      _authStatus = 'Checking authentication status...';
    });

    try {
      final userId = FirebaseService.currentUserId;
      final token = FirebaseService.idToken;
      
      if (userId != null && token != null) {
        // Check user profile to get role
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
          role = fields['role']?['stringValue'] ?? 'No profile';
        }
        
        setState(() {
          _authStatus = '✅ Authenticated\n'
                      'User ID: $userId\n'
                      'Token: ${token.substring(0, 20)}...\n'
                      'Role from Firestore: $role\n'
                      'Status: Active';
        });
      } else {
        setState(() {
          _authStatus = '❌ Not authenticated\n'
                      'Please sign in first';
        });
      }
    } catch (e) {
      setState(() {
        _authStatus = '❌ Error checking auth: $e';
      });
    }
  }

  Future<void> _testAuth() async {
    setState(() {
      _isLoading = true;
      _testResult = 'Testing authentication...';
    });

    try {
      final userId = FirebaseService.currentUserId;
      final token = FirebaseService.idToken;
      
      setState(() {
        _testResult = '✅ Authentication check:\n'
            'User ID: ${userId ?? "null"}\n'
            'Token: ${token != null ? "Present (${token.length} chars)" : "null"}\n'
            'Is Authenticated: ${FirebaseService.isAuthenticated}';
      });
    } catch (e) {
      setState(() {
        _testResult = '❌ Authentication test failed: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testWrite() async {
    setState(() {
      _isLoading = true;
      _testResult = 'Testing write operation...';
    });

    try {
      final testData = {
        'message': 'Test write from Flutter app',
        'timestamp': DateTime.now().toIso8601String(),
        'userId': FirebaseService.currentUserId,
      };

      await FirebaseService.setData('test/${FirebaseService.currentUserId}', testData);
      
      setState(() {
        _testResult = '✅ Write successful!\n\n'
                    'Data written to: test/${FirebaseService.currentUserId}\n'
                    'Content: ${testData.toString()}';
      });
    } catch (e) {
      setState(() {
        _testResult = '❌ Write failed: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testRead() async {
    setState(() {
      _isLoading = true;
      _testResult = 'Testing read operation...';
    });

    try {
      final data = await FirebaseService.getData('test/${FirebaseService.currentUserId}');
      
      setState(() {
        _testResult = '✅ Read successful!\n\n'
                    'Data from: test/${FirebaseService.currentUserId}\n'
                    'Content: ${data?.toString() ?? "No data found"}';
      });
    } catch (e) {
      setState(() {
        _testResult = '❌ Read failed: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testDelete() async {
    setState(() {
      _isLoading = true;
      _testResult = 'Testing delete operation...';
    });

    try {
      await FirebaseService.deleteData('test/${FirebaseService.currentUserId}');
      
      setState(() {
        _testResult = '✅ Delete successful!\n\n'
                    'Deleted: test/${FirebaseService.currentUserId}';
      });
    } catch (e) {
      setState(() {
        _testResult = '❌ Delete failed: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _seedDatabase() async {
    setState(() {
      _isLoading = true;
      _testResult = 'Seeding database with test data...';
    });

    try {
      await DatabaseSeeder.seedAllData();
      
      setState(() {
        _testResult = '✅ Database seeded successfully!\n\n'
                    'All collections have been populated with test data:\n'
                    '• Categories\n'
                    '• Cuisines\n'
                    '• Restaurants\n'
                    '• Menu Items\n'
                    '• User Profiles\n'
                    '• Sample Orders\n'
                    '• Reviews';
      });
    } catch (e) {
      setState(() {
        _testResult = '❌ Database seeding failed: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _setupCompleteCollections() async {
    setState(() {
      _isLoading = true;
      _testResult = 'Initializing missing collections...';
    });

    try {
      await CompleteCollectionsSetup.initializeMissingCollections();
      
      setState(() {
        _testResult = '✅ Collections initialized successfully!\n\n'
                    'Missing collections have been created:\n'
                    '• User addresses\n'
                    '• Cart items\n'
                    '• Favorites\n'
                    '• Settings\n'
                    '• QR code analytics\n'
                    '• Admin logs\n'
                    '• System settings';
      });
    } catch (e) {
      setState(() {
        _testResult = '❌ Collections initialization failed: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _createAdminUser() async {
    setState(() {
      _isLoading = true;
      _testResult = 'Creating admin user...';
    });

    try {
      final result = await AdminSetupHelper.createAdminUser();
      
      setState(() {
        _testResult = '✅ Admin user creation result:\n\n'
                    'Success: ${result['success']}\n'
                    'Message: ${result['message']}\n'
                    'User ID: ${result['userId'] ?? "N/A"}\n'
                    'Email: ${result['email'] ?? "N/A"}';
      });
    } catch (e) {
      setState(() {
        _testResult = '❌ Error creating admin user: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testFullCycle() async {
    setState(() {
      _isLoading = true;
      _testResult = 'Testing full cycle...';
    });

    try {
      if (FirebaseService.currentUserId == null) {
        setState(() {
          _testResult = '❌ Please authenticate first';
        });
        return;
      }

      // Write
      final testData = {
        'message': 'Full cycle test',
        'timestamp': DateTime.now().toIso8601String(),
        'userId': FirebaseService.currentUserId,
      };
      await FirebaseService.setData('test/${FirebaseService.currentUserId}', testData);

      // Read
      final data = await FirebaseService.getData('test/${FirebaseService.currentUserId}');

      // Delete
      await FirebaseService.deleteData('test/${FirebaseService.currentUserId}');

      setState(() {
        _testResult = '✅ Full cycle test successful!\n\n'
                    '1. ✅ Write: Data written successfully\n'
                    '2. ✅ Read: Data retrieved successfully\n'
                    '3. ✅ Delete: Data deleted successfully\n\n'
                    'All CRUD operations working correctly!';
      });
    } catch (e) {
      setState(() {
        _testResult = '❌ Full cycle test failed: $e';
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
        title: const Text('Database Setup'),
        backgroundColor: const Color(0xFF0FD529),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Auth Status
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Authentication Status:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(_authStatus),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              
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
              
              // Test Buttons
              ElevatedButton(
                onPressed: _isLoading ? null : _testAuth,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Test Authentication'),
              ),
              const SizedBox(height: 12),
              
              ElevatedButton(
                onPressed: _isLoading ? null : _testWrite,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Test Write Data'),
              ),
              const SizedBox(height: 12),
              
              ElevatedButton(
                onPressed: _isLoading ? null : _testRead,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Test Read Data'),
              ),
              const SizedBox(height: 12),
              
              ElevatedButton(
                onPressed: _isLoading ? null : _testDelete,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Test Delete Data'),
              ),
              const SizedBox(height: 12),
              
              // Seed Database Button
              ElevatedButton(
                onPressed: _isLoading ? null : _seedDatabase,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('🌱 Seed Database with Test Data'),
              ),
              const SizedBox(height: 12),
              
              // Complete Collections Button
              ElevatedButton(
                onPressed: _isLoading ? null : _setupCompleteCollections,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('🎯 Setup Complete Collections'),
              ),
              const SizedBox(height: 12),
              
              // Create Admin User Button
              ElevatedButton(
                onPressed: _isLoading ? null : _createAdminUser,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('🔑 Create Admin User'),
              ),
              const SizedBox(height: 12),
              
              // Test Full Cycle Button
              ElevatedButton(
                onPressed: _isLoading ? null : _testFullCycle,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0FD529),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Test Full Cycle (Write → Read → Delete)'),
              ),
              const SizedBox(height: 20),
              
              // Refresh Auth Status
              TextButton(
                onPressed: _checkAuthStatus,
                child: const Text('Refresh Auth Status'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
