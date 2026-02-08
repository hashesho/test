import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../services/firebase_service.dart';
import '../utils/database_seeder.dart';
import '../utils/complete_collections_setup.dart';
import '../utils/admin_setup_helper.dart';
import '../utils/responsive_utils.dart';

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
    final isMobile = ResponsiveUtils.isMobile(context);
    final padding = ResponsiveUtils.getResponsivePadding(context);
    final buttonPadding = ResponsiveUtils.getResponsiveButtonPadding(context,
      mobileHorizontal: 12.0,
      mobileVertical: 10.0,
    );
    final fontSize = ResponsiveUtils.getResponsiveFontSize(context,
      mobile: 14.0,
      tablet: 16.0,
    );
    final iconSize = ResponsiveUtils.getResponsiveIconSize(context,
      mobile: 18.0,
      tablet: 20.0,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Database Setup',
          style: TextStyle(fontSize: fontSize + 2),
        ),
        backgroundColor: const Color(0xFF0FD529),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: padding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Auth Status Card
                Card(
                  elevation: ResponsiveUtils.getResponsiveElevation(context),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      ResponsiveUtils.getResponsiveBorderRadius(context),
                    ),
                  ),
                  child: Padding(
                    padding: ResponsiveUtils.getResponsiveCardPadding(context),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.security,
                              size: iconSize,
                              color: Colors.blue,
                            ),
                            SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context, mobile: 8.0)),
                            Text(
                              'Authentication Status:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: fontSize,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
                        Text(
                          _authStatus,
                          style: TextStyle(fontSize: fontSize - 1),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, mobile: 16.0)),

                // Test Result Card
                Card(
                  elevation: ResponsiveUtils.getResponsiveElevation(context),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      ResponsiveUtils.getResponsiveBorderRadius(context),
                    ),
                  ),
                  child: Padding(
                    padding: ResponsiveUtils.getResponsiveCardPadding(context),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.analytics,
                              size: iconSize,
                              color: Colors.orange,
                            ),
                            SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context, mobile: 8.0)),
                            Text(
                              'Test Results:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: fontSize,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
                        Text(
                          _testResult,
                          style: TextStyle(fontSize: fontSize - 1),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, mobile: 20.0)),

                // Test Buttons Grid (responsive)
                ResponsiveUtils.responsiveBuilder(
                  mobile: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: _buildTestButtons(context, isMobile),
                  ),
                  tablet: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: ResponsiveUtils.getResponsiveSpacing(context),
                    mainAxisSpacing: ResponsiveUtils.getResponsiveSpacing(context),
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: _buildTestButtons(context, isMobile),
                  ),
                  desktop: GridView.count(
                    crossAxisCount: 3,
                    crossAxisSpacing: ResponsiveUtils.getResponsiveSpacing(context),
                    mainAxisSpacing: ResponsiveUtils.getResponsiveSpacing(context),
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: _buildTestButtons(context, isMobile),
                  ),
                ),
                SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, mobile: 20.0)),

                // Refresh Auth Status
                TextButton.icon(
                  onPressed: _checkAuthStatus,
                  icon: Icon(Icons.refresh, size: iconSize),
                  label: Text(
                    'Refresh Auth Status',
                    style: TextStyle(fontSize: fontSize),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildTestButtons(BuildContext context, bool isMobile) {
    final buttonPadding = ResponsiveUtils.getResponsiveButtonPadding(context,
      mobileHorizontal: 12.0,
      mobileVertical: 10.0,
    );
    final fontSize = context.responsiveFontSize(mobile: 14.0, tablet: 16.0);

    final buttons = [
      _buildTestButton(
        context: context,
        onPressed: _testAuth,
        label: 'Test Authentication',
        color: Colors.purple,
        icon: Icons.security,
        isLoading: _isLoading,
        padding: buttonPadding,
        fontSize: fontSize,
      ),
      _buildTestButton(
        context: context,
        onPressed: _testWrite,
        label: 'Test Write Data',
        color: Colors.blue,
        icon: Icons.edit,
        isLoading: _isLoading,
        padding: buttonPadding,
        fontSize: fontSize,
      ),
      _buildTestButton(
        context: context,
        onPressed: _testRead,
        label: 'Test Read Data',
        color: Colors.orange,
        icon: Icons.visibility,
        isLoading: _isLoading,
        padding: buttonPadding,
        fontSize: fontSize,
      ),
      _buildTestButton(
        context: context,
        onPressed: _testDelete,
        label: 'Test Delete Data',
        color: Colors.red,
        icon: Icons.delete,
        isLoading: _isLoading,
        padding: buttonPadding,
        fontSize: fontSize,
      ),
      _buildTestButton(
        context: context,
        onPressed: _seedDatabase,
        label: '🌱 Seed Database',
        color: Colors.green,
        icon: Icons.grass,
        isLoading: _isLoading,
        padding: buttonPadding,
        fontSize: fontSize,
      ),
      _buildTestButton(
        context: context,
        onPressed: _setupCompleteCollections,
        label: '🎯 Setup Collections',
        color: Colors.indigo,
        icon: Icons.build,
        isLoading: _isLoading,
        padding: buttonPadding,
        fontSize: fontSize,
      ),
      _buildTestButton(
        context: context,
        onPressed: _createAdminUser,
        label: '🔑 Create Admin',
        color: Colors.red.shade700,
        icon: Icons.admin_panel_settings,
        isLoading: _isLoading,
        padding: buttonPadding,
        fontSize: fontSize,
      ),
      _buildTestButton(
        context: context,
        onPressed: _testFullCycle,
        label: 'Test Full Cycle',
        color: const Color(0xFF0FD529),
        icon: Icons.loop,
        isLoading: _isLoading,
        padding: buttonPadding,
        fontSize: fontSize,
      ),
    ];

    // Add spacing between buttons for mobile layout
    if (isMobile) {
      return buttons.expand((button) => [button, SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context))]).toList()..removeLast();
    }

    return buttons;
  }

  Widget _buildTestButton({
    required BuildContext context,
    required VoidCallback? onPressed,
    required String label,
    required Color color,
    required IconData icon,
    required bool isLoading,
    required EdgeInsets padding,
    required double fontSize,
  }) {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: padding,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            ResponsiveUtils.getResponsiveBorderRadius(context, mobile: 8.0),
          ),
        ),
        elevation: ResponsiveUtils.getResponsiveElevation(context),
      ),
      child: isLoading
          ? SizedBox(
              height: ResponsiveUtils.getResponsiveIconSize(context, mobile: 20.0),
              width: ResponsiveUtils.getResponsiveIconSize(context, mobile: 20.0),
              child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 2.0),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: ResponsiveUtils.getResponsiveIconSize(context, mobile: 18.0)),
                SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context, mobile: 8.0)),
                Text(
                  label,
                  style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w500),
                ),
              ],
            ),
    );
  }
}
