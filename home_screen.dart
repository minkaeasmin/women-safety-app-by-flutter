// lib/screens/home/home_screen.dart
// Main home screen with SOS button and feature grid

import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../services/auth_service.dart';
import '../../services/sos_service.dart';
import '../../widgets/sos_button.dart';
import '../../widgets/feature_card.dart';
import '../helpline/helpline_screen.dart';
import '../tracking/tracking_screen.dart';
import '../chatbot/chatbot_screen.dart';
import '../complaint/complaint_screen.dart';
import '../contacts/trusted_contacts_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService _authService = AuthService();
  final SosService _sosService = SosService();

  String _userName = 'User';

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  // Get the user's name to show in greeting
  Future<void> _loadUserName() async {
    final user = await _authService.getUserData();
    if (user != null && mounted) {
      setState(() => _userName = user.name.split(' ').first); // first name only
    }
  }

  // When SOS is triggered
  Future<void> _onSosTrigger() async {
    // Show confirmation dialog
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Send SOS?'),
        content: const Text(
          'This will send your location to your trusted contacts and call emergency services.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('YES, SEND SOS'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _sosService.triggerSOS();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🆘 SOS Sent! Help is on the way.'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  // All the feature cards on the home screen
  final List<Map<String, dynamic>> _features = [
    {
      'title': 'Helplines',
      'icon': Icons.phone_in_talk,
      'color': AppColors.success,
    },
    {
      'title': 'Live Tracking',
      'icon': Icons.location_on,
      'color': AppColors.primary,
    },
    {
      'title': 'AI Assistant',
      'icon': Icons.smart_toy,
      'color': Color(0xFF7B1FA2),
    },
    {
      'title': 'File Complaint',
      'icon': Icons.report,
      'color': AppColors.warning,
    },
    {
      'title': 'Trusted Contacts',
      'icon': Icons.people,
      'color': Color(0xFF0288D1),
    },
  ];

  // Navigate to the right screen based on which card was tapped
  void _navigateTo(int index) {
    final screens = [
      const HelplinesScreen(),
      const TrackingScreen(),
      const ChatbotScreen(),
      const ComplaintScreen(),
      const TrustedContactsScreen(),
    ];
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screens[index]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.appName),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          // Logout button
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await _authService.logout();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Greeting
            Text(
              'Hello, $_userName 👋',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const Text(
              'Stay safe. We are here for you.',
              style: TextStyle(color: AppColors.textGrey),
            ),

            const SizedBox(height: 30),

            // SOS Button - centered
            Center(child: SosButton(onSosTriggered: _onSosTrigger)),

            const SizedBox(height: 32),

            // Section title
            const Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),

            const SizedBox(height: 16),

            // Feature cards grid
            GridView.builder(
              shrinkWrap: true, // important! lets grid work inside scroll
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,       // 2 cards per row
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 1.1,
              ),
              itemCount: _features.length,
              itemBuilder: (context, index) {
                final feature = _features[index];
                return FeatureCard(
                  title: feature['title'],
                  icon: feature['icon'],
                  color: feature['color'],
                  onTap: () => _navigateTo(index),
                );
              },
            ),

            const SizedBox(height: 20),

            // Safety tip card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                children: [
                  Icon(Icons.lightbulb, color: AppColors.primary),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Tip: Add trusted contacts so SOS alerts go to them instantly.',
                      style: TextStyle(
                        color: AppColors.primaryDark,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
