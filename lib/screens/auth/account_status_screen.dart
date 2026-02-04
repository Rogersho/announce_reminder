import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/app_providers.dart';
import '../../models/reminder_model.dart';

class AccountStatusScreen extends ConsumerWidget {
  final UserModel user;
  const AccountStatusScreen({super.key, required this.user});

  Future<void> _makeCall() async {
    final Uri url = Uri.parse('tel:+250780988783');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  Future<void> _sendWhatsApp() async {
    final Uri url = Uri.parse('https://wa.me/250780988783');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSuspended = user.isSuspended;
    final primaryColor = isSuspended ? Colors.red : Colors.orange;
    final statusTitle = isSuspended ? 'Account Suspended' : 'Account Pending';
    final statusMessage = isSuspended
        ? 'Your Class Chief account has been suspended by the admin. Please contact support if you think this is a mistake.'
        : 'Your Class Chief account is currently pending for admin approval. Once approved, you will be able to login and manage reminders.';
    final statusIcon = isSuspended ? Icons.block_flipped : Icons.timer_rounded;

    return Scaffold(
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 32),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              primaryColor.withOpacity(0.1),
              Theme.of(context).colorScheme.surface,
              primaryColor.withOpacity(0.05),
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(statusIcon, size: 80, color: primaryColor),
            ),
            const SizedBox(height: 32),
            Text(
              statusTitle,
              style: GoogleFonts.outfit(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: primaryColor[800],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              statusMessage,
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(
                fontSize: 16,
                color: Colors.grey[600],
                height: 1.5,
              ),
            ),
            const SizedBox(height: 48),
            Text(
              isSuspended
                  ? 'Need Help? Contact Admin:'
                  : 'Need it faster? Contact Admin:',
              style: GoogleFonts.outfit(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey[500],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _ContactButton(
                  icon: Icons.phone_rounded,
                  label: 'Call',
                  color: Colors.blue,
                  onTap: _makeCall,
                ),
                const SizedBox(width: 20),
                _ContactButton(
                  icon: Icons.chat_rounded,
                  label: 'Chat',
                  color: Colors.green,
                  onTap: _sendWhatsApp,
                ),
              ],
            ),
            const SizedBox(height: 64),
            TextButton(
              onPressed: () => ref.read(authServiceProvider).signOut(),
              child: const Text('Sign Out'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ContactButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
