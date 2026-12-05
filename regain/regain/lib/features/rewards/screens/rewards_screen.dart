import 'package:flutter/material.dart';
import '../../../core/widgets/app_logo.dart';

import '../../../core/data/mock_data.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';

class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  static const _rewards = [
    (
      title: r'Mobile Credit $10',
      partner: 'Telecom Partners Network',
      points: 500,
      category: 'Vouchers',
      icon: Icons.phone_android
    ),
    (
      title: r'Organic Grocery $15',
      partner: 'Local Organic Grocers Alliance',
      points: 750,
      category: 'Vouchers',
      icon: Icons.shopping_basket_outlined
    ),
    (
      title: 'Plant a Real Tree',
      partner: 'Verified Reforestation Credit',
      points: 300,
      category: 'Eco Products',
      icon: Icons.park_outlined
    ),
    (
      title: 'ReGain Cotton T-Shirt',
      partner: '100% Recycled Fibers',
      points: 1200,
      category: 'Eco Products',
      icon: Icons.checkroom_outlined
    ),
  ];

  String _filter = 'All Rewards';

  @override
  Widget build(BuildContext context) {
    const user = MockData.user;
    final theme = Theme.of(context);
    final number = MaterialLocalizations.of(context).formatDecimal;
    return Scaffold(
      appBar: AppBar(title: const AppBrand(section: 'Rewards')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          Row(
            children: [
              Expanded(
                  child: Text('Green Rewards',
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800))),
              IconButton.filledTonal(
                tooltip: 'Activity history',
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.collectionsHistory),
                icon: const Icon(Icons.history),
              ),
            ],
          ),
          const Text('Turn your positive impact into real perks'),
          const SizedBox(height: 14),
          Card(
            clipBehavior: Clip.antiAlias,
            elevation: 0,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                  gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
              )),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text('TOTAL AVAILABLE BALANCE',
                            style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                                fontWeight: FontWeight.bold)),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 5),
                          decoration: BoxDecoration(
                              color: Colors.white12,
                              borderRadius: BorderRadius.circular(20)),
                          child: Text('Level ${user.level} Recycler',
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 11)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text.rich(TextSpan(children: [
                      TextSpan(
                          text: number(user.points),
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.w800)),
                      const TextSpan(
                          text: '  ● POINTS',
                          style: TextStyle(
                              color: AppColors.gold,
                              fontSize: 13,
                              fontWeight: FontWeight.w800)),
                    ])),
                    const SizedBox(height: 6),
                    const Divider(color: Colors.white24),
                    Wrap(
                      spacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        TextButton(
                          style: TextButton.styleFrom(
                              foregroundColor: Colors.white,
                              backgroundColor: Colors.white12),
                          onPressed: () => _showHowToEarn(context),
                          child: const Text('How to Earn More →'),
                        ),
                        const Text('Explore recycling rewards',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 11)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              for (final filter in ['All Rewards', 'Vouchers', 'Eco Products'])
                ChoiceChip(
                  label: Text(filter),
                  selected: _filter == filter,
                  selectedColor: AppColors.primary,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  side: BorderSide.none,
                  labelStyle: TextStyle(
                      color: _filter == filter
                          ? Colors.white
                          : AppColors.textDark),
                  onSelected: (_) => setState(() => _filter = filter),
                ),
            ],
          ),
          const SizedBox(height: 12),
          for (final reward in _rewards.where((reward) =>
              _filter == 'All Rewards' || reward.category == _filter))
            Card(
              color: Colors.white,
              elevation: 0,
              child: ListTile(
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                      color: AppColors.tile,
                      borderRadius: BorderRadius.circular(12)),
                  child: Icon(reward.icon, color: AppColors.primary),
                ),
                title: Text(reward.title,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text.rich(TextSpan(children: [
                  TextSpan(text: '${reward.partner}\n'),
                  TextSpan(
                      text: '● ${number(reward.points)} Points',
                      style: const TextStyle(
                          color: AppColors.goldDark,
                          fontWeight: FontWeight.w700)),
                ])),
                isThreeLine: true,
                trailing: FilledButton(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text(reward.title),
                      content: Text(
                          '${reward.partner}\n${number(reward.points)} Points\n\nRedemption is currently unavailable.'),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Close')),
                      ],
                    ),
                  ),
                  style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      minimumSize: const Size(0, 34)),
                  child: const Text('Redeem'),
                ),
              ),
            ),
          const SizedBox(height: 14),
          const Card(
            color: AppColors.tile,
            elevation: 0,
            child: ListTile(
              leading: Icon(Icons.eco_outlined, color: AppColors.primary),
              title: Text('Circular Economy Partner'),
              subtitle: Text('Redeemed rewards support local sorting depots.'),
            ),
          ),
        ],
      ),
    );
  }

  void _showHowToEarn(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.qr_code_scanner),
              title: const Text('Scan recyclable items'),
              onTap: () {
                Navigator.pop(sheetContext);
                Navigator.pushNamed(context, AppRoutes.scan);
              },
            ),
            ListTile(
              leading: const Icon(Icons.location_on_outlined),
              title: const Text('Visit a drop-off point'),
              onTap: () {
                Navigator.pop(sheetContext);
                Navigator.pushNamed(context, AppRoutes.dropOffPoints);
              },
            ),
          ],
        ),
      ),
    );
  }
}
