import 'package:flutter/material.dart';

import '../models/user.dart';
import '../widgets/app_card.dart';

class ProfileScreen extends StatelessWidget {
  ProfileScreen({super.key});

  final AppUser _mockUser = AppUser(
    userId: '12345',
    firstName: 'John',
    lastName: 'Doe',
    phoneNumber: '1234567890',
    email: 'john.doe@example.com',
    profilePic: 'https://i.pravatar.cc/300',
  );

  String _formatPhone(String phone) {
    if (phone.length < 10) return phone;
    return '(${phone.substring(0, 3)}) ${phone.substring(3, 6)}-${phone.substring(6)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Column(
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundImage: NetworkImage(_mockUser.profilePic!),
                    ),
                    Positioned(
                      bottom: 4,
                      right: 4,
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: theme.colorScheme.primaryContainer,
                        child: Icon(
                          Icons.photo_camera_outlined,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  '${_mockUser.firstName} ${_mockUser.lastName}',
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'ID: ${_mockUser.userId}',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.outline),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _Section(
              title: 'Personal Information',
              children: [
                _ProfileItem(
                  icon: Icons.person_outline,
                  label: 'Name',
                  value: '${_mockUser.firstName} ${_mockUser.lastName}',
                ),
                _ProfileItem(
                  icon: Icons.phone_outlined,
                  label: 'Phone',
                  value: _formatPhone(_mockUser.phoneNumber),
                ),
                _ProfileItem(
                  icon: Icons.mail_outline,
                  label: 'Email',
                  value: _mockUser.email,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _Section(
              title: 'Settings',
              children: const [
                _ProfileItem(
                  icon: Icons.notifications_outlined,
                  label: 'Notifications',
                  value: 'On',
                ),
                _ProfileItem(
                  icon: Icons.lock_outline,
                  label: 'Privacy',
                  value: 'View Settings',
                ),
                _ProfileItem(
                  icon: Icons.dark_mode_outlined,
                  label: 'Dark Mode',
                  value: 'System',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        AppCard(
          child: Column(
            children: children
                .expand((item) => [
                      item,
                      if (item != children.last)
                        Divider(
                          height: 1,
                          color: theme.colorScheme.outlineVariant,
                        ),
                    ])
                .toList(),
          ),
        ),
      ],
    );
  }
}

class _ProfileItem extends StatelessWidget {
  const _ProfileItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: theme.colorScheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.outline),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: theme.textTheme.bodyLarge
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right,
            color: theme.colorScheme.outline,
          ),
        ],
      ),
    );
  }
}
