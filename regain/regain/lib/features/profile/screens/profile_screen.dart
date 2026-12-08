import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/navigation/app_tab_navigation.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_logo.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
        stream: FirebaseAuth.instance.userChanges(),
        builder: (context, auth) {
          final account = auth.data ?? FirebaseAuth.instance.currentUser;
          final profile = account == null
              ? null
              : FirebaseFirestore.instance.collection('users').doc(account.uid);
          return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: profile?.snapshots(),
            builder: (context, snapshot) =>
                _profile(context, account, snapshot.data?.data() ?? {}),
          );
        },
      );

  Widget _profile(
      BuildContext context, User? account, Map<String, dynamic> data) {
    final reported = data['reportedRecycling'];
    final impact = reported is Map ? reported : const {};
    final recycled = impact['items'] as int? ?? 0;
    final estimatedPoints = impact['estimatedPoints'] as int? ?? 0;
    final dropOffs = impact['dropOffs'] as int? ?? 0;
    final name = _value(
        data['name'],
        _value(account?.displayName,
            account?.email?.split('@').first ?? 'Recycler'));
    final photo = _value(data['photoUrl'], account?.photoURL ?? '');
    final avatar = data['avatar'];
    final ImageProvider? profileImage;
    if (avatar is Blob) {
      profileImage = MemoryImage(avatar.bytes);
    } else {
      profileImage = photo.isEmpty ? null : NetworkImage(photo);
    }
    final saved = data['savedLocations'];
    final locations =
        saved is List ? saved.whereType<String>().toList() : <String>[];
    return Scaffold(
      appBar: AppBar(title: const AppBrand(section: 'Profile')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Row(
            children: [
              Text('My Profile', style: Theme.of(context).textTheme.titleLarge),
              if (account != null) ...[
                const SizedBox(width: 8),
                const Chip(
                    label: Text('Active'),
                    backgroundColor: AppColors.tile,
                    side: BorderSide.none,
                    visualDensity: VisualDensity.compact),
                const Spacer(),
                IconButton.filledTonal(
                  tooltip: 'Edit Profile',
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.editProfile),
                  icon: const Icon(Icons.settings_outlined),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Card(
            color: Colors.white,
            elevation: 0,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 42,
                    backgroundColor: AppColors.primary,
                    child: CircleAvatar(
                      radius: 39,
                      backgroundColor: AppColors.mint,
                      foregroundImage: profileImage,
                      onForegroundImageError:
                          profileImage == null ? null : (_, __) {},
                      child: Text(name.characters.first.toUpperCase(),
                          style: const TextStyle(
                              fontSize: 26, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(name,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge),
                  if (account?.email != null)
                    Text(account!.email!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.textGrey)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                        color: AppColors.tile,
                        borderRadius: BorderRadius.circular(14)),
                    child: Row(
                      children: [
                        _stat(context, recycled, 'Recycled', AppColors.primary),
                        _stat(context, estimatedPoints, 'Est. Points',
                            AppColors.goldDark),
                        _stat(context, dropOffs, 'Drop-offs',
                            AppColors.primaryDark),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            color: AppColors.primary,
            elevation: 0,
            child: ListTile(
              leading: const Icon(Icons.eco_outlined, color: Colors.white),
              title: const Text('Your Environmental Impact',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
              subtitle: const Text('See how your recycling adds up',
                  style: TextStyle(color: Colors.white70)),
              trailing: const Icon(Icons.chevron_right, color: Colors.white),
              onTap: () =>
                  Navigator.pushNamed(context, AppRoutes.environmentalImpact),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            elevation: 0,
            color: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
            child: Column(
              children: [
                _row(
                    Icons.history,
                    'My Activities & History',
                    'Scans and drop-offs',
                    () => Navigator.pushNamed(
                        context, AppRoutes.collectionsHistory)),
                const Divider(height: 1),
                _row(
                    Icons.card_giftcard,
                    'My Claimed Rewards',
                    'Vouchers and rewards',
                    () => _sheet(
                        context,
                        'My Claimed Rewards',
                        (sheet) => [
                              const ListTile(
                                  title: Text('No claimed rewards yet')),
                              ListTile(
                                  title: const Text('Browse Green Rewards'),
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: () => selectAppTab(sheet, 2)),
                            ]),
                    color: AppColors.goldDark),
                const Divider(height: 1),
                _row(
                    Icons.bookmark_outline,
                    'Saved Locations',
                    'Preferred recycling points',
                    () => _sheet(
                        context,
                        'Saved Locations',
                        (sheet) => [
                              if (locations.isEmpty)
                                const ListTile(
                                    title: Text('No saved locations yet')),
                              for (final location in locations)
                                ListTile(
                                    leading: const Icon(Icons.bookmark_outline),
                                    title: Text(location)),
                              ListTile(
                                  title: const Text('Open recycling map'),
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: () => Navigator.pushNamed(
                                      sheet, AppRoutes.dropOffPoints)),
                            ])),
                if (account != null) ...[
                  const Divider(height: 1),
                  _row(
                      Icons.tune_outlined,
                      'App Settings & Preferences',
                      'Profile and account security',
                      () => _sheet(
                          context,
                          'App Settings & Preferences',
                          (sheet) => [
                                ListTile(
                                    title: const Text('Edit Profile'),
                                    subtitle: Text(_value(data['phone'],
                                        'No phone number added')),
                                    onTap: () => Navigator.pushNamed(
                                        sheet, AppRoutes.editProfile)),
                                ListTile(
                                    title: const Text('Change Password'),
                                    onTap: () => Navigator.pushNamed(
                                        sheet, AppRoutes.changePassword)),
                              ])),
                ],
                const Divider(height: 1),
                _row(
                    Icons.help_outline,
                    'Help & Support Center',
                    'Scan and drop-off guidance',
                    () => _sheet(
                        context,
                        'Help & Support Center',
                        (_) => const [
                              ListTile(
                                  title: Text('How do I scan an item?'),
                                  subtitle: Text(
                                      'Open Scan and take a close photo of one item.')),
                              ListTile(
                                  title: Text('Where can I recycle it?'),
                                  subtitle: Text(
                                      'Check the accepted materials at your chosen point on the map.')),
                            ])),
                const Divider(height: 1),
                _row(
                    Icons.description_outlined,
                    'Terms & Privacy Policy',
                    'Account and scan information',
                    () => _sheet(
                        context,
                        'Account & Scan Information',
                        (_) => const [
                              ListTile(
                                  title: Text('Profile information'),
                                  subtitle: Text(
                                      'Profile edits and saved locations are linked to your account.')),
                              ListTile(
                                  title: Text('Scan results'),
                                  subtitle: Text(
                                      'Check material markings and the drop-off point’s acceptance rules.')),
                            ])),
              ],
            ),
          ),
          if (account != null) ...[
            const SizedBox(height: 12),
            Card(
              color: Colors.white,
              elevation: 0,
              child: _row(Icons.logout, 'Log Out', null, () async {
                await FirebaseAuth.instance.signOut();
                if (!context.mounted) return;
                Navigator.pushNamedAndRemoveUntil(
                    context, AppRoutes.login, (_) => false);
              }, color: AppColors.error),
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(
          IconData icon, String title, String? subtitle, VoidCallback action,
          {Color color = AppColors.primary}) =>
      ListTile(
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
              color: color.withOpacity(.1),
              borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: color, size: 21),
        ),
        title: Text(title,
            style: TextStyle(
                fontWeight: FontWeight.w700,
                color: color == AppColors.error ? color : AppColors.textDark)),
        subtitle: subtitle == null ? null : Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: action,
      );

  void _sheet(BuildContext context, String title,
      List<Widget> Function(BuildContext) items) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(18),
          children: [
            Text(title, style: Theme.of(sheet).textTheme.titleLarge),
            ...items(sheet),
          ],
        ),
      ),
    );
  }

  String _value(Object? value, String fallback) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? fallback : text;
  }

  Widget _stat(BuildContext context, int value, String label, Color color) =>
      Expanded(
        child: Column(
          children: [
            Text(MaterialLocalizations.of(context).formatDecimal(value),
                style: TextStyle(
                    color: color, fontSize: 18, fontWeight: FontWeight.w800)),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12)),
          ],
        ),
      );
}
