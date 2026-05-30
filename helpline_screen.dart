// lib/screens/helpline/helpline_screen.dart
// Shows emergency helpline numbers the user can tap to call

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../constants/app_colors.dart';

class HelplinesScreen extends StatelessWidget {
  const HelplinesScreen({super.key});

  // All helplines in one list - easy to add more
  static const List<Map<String, dynamic>> _helplines = [
    {
      'name': 'Women Helpline',
      'number': '1090',
      'description': '24/7 helpline for women in distress',
      'icon': Icons.woman,
      'color': AppColors.primary,
    },
    {
      'name': 'Police',
      'number': '999',
      'description': 'Emergency police assistance',
      'icon': Icons.local_police,
      'color': Color(0xFF1565C0),
    },
    {
      'name': 'Ambulance',
      'number': '999',
      'description': 'Medical emergency services',
      'icon': Icons.local_hospital,
      'color': AppColors.danger,
    },
    {
      'name': 'National Emergency',
      'number': '112',
      'description': 'All-in-one emergency number',
      'icon': Icons.emergency,
      'color': AppColors.warning,
    },
    {
      'name': 'Child Helpline',
      'number': '1098',
      'description': 'Child abuse and protection',
      'icon': Icons.child_care,
      'color': AppColors.success,
    },
    {
      'name': 'Cyber Crime',
      'number': '1930',
      'description': 'Report cyber crime and online harassment',
      'icon': Icons.computer,
      'color': Color(0xFF6A1B9A),
    },
    {
      'name': 'Mental Health',
      'number': '1800-599-0019',
      'description': 'Free mental health support helpline',
      'icon': Icons.psychology,
      'color': Color(0xFF00838F),
    },
    {
      'name': 'Domestic Violence',
      'number': '181',
      'description': 'Support for domestic violence victims',
      'icon': Icons.home,
      'color': Color(0xFFAD1457),
    },
  ];

  // Call the number using the phone dialer
  Future<void> _callNumber(BuildContext context, String number) async {
    final uri = Uri(scheme: 'tel', path: number);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open phone dialer')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Helplines'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: AppColors.primary),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Tap any helpline to call directly. All numbers are free.',
                      style: TextStyle(
                        color: AppColors.primaryDark,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // List of helplines
            Expanded(
              child: ListView.separated(
                itemCount: _helplines.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final helpline = _helplines[index];
                  return _HelplineCard(
                    name: helpline['name'],
                    number: helpline['number'],
                    description: helpline['description'],
                    icon: helpline['icon'],
                    color: helpline['color'],
                    onCall: () => _callNumber(context, helpline['number']),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── A single helpline card ────────────────────────────────────────────────
class _HelplineCard extends StatelessWidget {
  final String name;
  final String number;
  final String description;
  final IconData icon;
  final Color color;
  final VoidCallback onCall;

  const _HelplineCard({
    required this.name,
    required this.number,
    required this.description,
    required this.icon,
    required this.color,
    required this.onCall,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        title: Text(
          name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: AppColors.textDark,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              description,
              style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
            ),
            const SizedBox(height: 2),
            Text(
              number,
              style: TextStyle(
                fontSize: 13,
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        trailing: GestureDetector(
          onTap: onCall,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.call, color: Colors.white, size: 20),
          ),
        ),
      ),
    );
  }
}
