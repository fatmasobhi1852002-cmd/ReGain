import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/data/mock_data.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const user = MockData.user;

    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.userChanges(),
      builder: (context, snapshot) {
        final account = snapshot.data;
        final name = account?.displayName?.trim();
        final displayName = name == null || name.isEmpty
            ? (account?.email?.split('@').first ?? user.name)
            : name;
        final email = account?.email ?? user.email;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            title: const Text('Profile'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              CircleAvatar(
                radius: 42,
                backgroundColor: AppColors.mint,
                backgroundImage: account?.photoURL == null
                    ? null
                    : NetworkImage(account!.photoURL!),
                child: account?.photoURL != null
                    ? null
                    : Text(
                        user.name.isEmpty
                            ? '?'
                            : displayName.isEmpty
                                ? '?'
                                : displayName[0].toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
              const SizedBox(height: 12),
              Text(
                displayName,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.textDark,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Text(
                email,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textGrey),
              ),
              const SizedBox(height: 20),
              Card(
                child: Column(
                  children: [
                    StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                      stream: account == null
                          ? null
                          : FirebaseFirestore.instance
                              .collection('users')
                              .doc(account.uid)
                              .snapshots(),
                      builder: (context, profileSnapshot) {
                        final data = profileSnapshot.data?.data() ?? {};
                        return Column(
                          children: [
                            ListTile(
                              leading: const Icon(Icons.phone_outlined),
                              title: const Text('Phone'),
                              subtitle: Text(
                                (data['phone'] as String?)?.isNotEmpty == true
                                    ? data['phone'] as String
                                    : user.phone,
                              ),
                            ),
                            const Divider(height: 1),
                            ListTile(
                              leading: const Icon(Icons.location_city_outlined),
                              title: const Text('City'),
                              subtitle: Text(
                                (data['city'] as String?)?.isNotEmpty == true
                                    ? data['city'] as String
                                    : user.city,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading:
                      const Icon(Icons.eco_outlined, color: AppColors.primary),
                  title: const Text('Your recycling impact'),
                  subtitle: Text(
                    '${user.itemsRecycled} items · ${user.dropOffs} drop-offs',
                  ),
                ),
              ),
              const SizedBox(height: 20),
              if (account != null)
                FilledButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(context, AppRoutes.editProfile);
                  },
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit Profile'),
                ),
              if (account != null) const SizedBox(height: 12),
              if (account != null)
                OutlinedButton.icon(
                  onPressed: () async {
                    await FirebaseAuth.instance.signOut();
                    if (!context.mounted) return;
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      AppRoutes.login,
                      (_) => false,
                    );
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('Sign Out'),
                ),
            ],
          ),
        );
      },
    );
  }
}
