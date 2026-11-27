import 'package:flutter/material.dart';

import '../../../core/navigation/app_tab_navigation.dart';
import '../constants/map_colors.dart';
import 'drop_off_points_screen.dart';

class EnvironmentalImpactScreen extends StatefulWidget {
  const EnvironmentalImpactScreen({super.key});

  @override
  State<EnvironmentalImpactScreen> createState() =>
      _EnvironmentalImpactScreenState();
}

class _EnvironmentalImpactScreenState extends State<EnvironmentalImpactScreen> {
  bool _showAllTime = false;

  static const _materials = <_MaterialImpact>[
    _MaterialImpact(
      name: 'Plastics (PET & HDPE)',
      percentage: 45,
      color: MapColors.primaryGreen,
    ),
    _MaterialImpact(
      name: 'Paper & Cardboard',
      percentage: 30,
      color: MapColors.brightGreen,
    ),
    _MaterialImpact(
      name: 'Metal & Aluminum Cans',
      percentage: 15,
      color: MapColors.mutedGreen,
    ),
    _MaterialImpact(
      name: 'Glass Bottles & Jars',
      percentage: 10,
      color: MapColors.softGreen,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MapColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildBrandHeader(),
                        const SizedBox(height: 8),
                        _buildTitle(),
                        const SizedBox(height: 12),
                        _buildPeriodSelector(),
                        const SizedBox(height: 10),
                        _buildMetricsGrid(),
                        const SizedBox(height: 10),
                        _buildImpactStory(),
                        const SizedBox(height: 10),
                        _buildMaterialBreakdown(),
                        const SizedBox(height: 10),
                        _buildFindHubCard(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            _buildBottomNavigation(),
          ],
        ),
      ),
    );
  }

  Widget _buildBrandHeader() {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(7),
          child: Image.asset(
            'assets/Regain Eco Renewal Logo.png',
            width: 34,
            height: 32,
            fit: BoxFit.cover,
            semanticLabel: 'ReGain logo',
          ),
        ),
        const SizedBox(width: 7),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ReGain',
              style: TextStyle(
                color: MapColors.darkGreen,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'Home',
              style: TextStyle(color: MapColors.grayText, fontSize: 9),
            ),
          ],
        ),
        const Spacer(),
        IconButton(
          onPressed: () => _showMessage('No new notifications.'),
          tooltip: 'Notifications',
          visualDensity: VisualDensity.compact,
          icon: const Icon(
            Icons.notifications_none_rounded,
            color: MapColors.darkText,
            size: 19,
          ),
        ),
        _roundAction(
          tooltip: 'Share demo impact',
          icon: Icons.ios_share_rounded,
          onTap: _showShareInfo,
        ),
      ],
    );
  }

  Widget _buildTitle() {
    return Row(
      children: [
        _roundAction(
          tooltip: 'Back to map',
          icon: Icons.arrow_back_rounded,
          onTap: _openMap,
        ),
        const SizedBox(width: 8),
        const Expanded(
          child: Column(
            children: [
              Text(
                'My Environmental Impact',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: MapColors.darkText,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Illustrative demo · not connected to account activity',
                textAlign: TextAlign.center,
                style: TextStyle(color: MapColors.grayText, fontSize: 8),
              ),
            ],
          ),
        ),
        const SizedBox(width: 38),
      ],
    );
  }

  Widget _buildPeriodSelector() {
    return Container(
      height: 34,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: MapColors.lightGreen,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          _periodButton(
            'This Month',
            selected: !_showAllTime,
            icon: Icons.calendar_month_rounded,
          ),
          _periodButton(
            'All Time',
            selected: _showAllTime,
            icon: Icons.all_inclusive_rounded,
          ),
        ],
      ),
    );
  }

  Widget _periodButton(
    String label, {
    required bool selected,
    required IconData icon,
  }) {
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? MapColors.primaryGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            onTap: () => setState(() => _showAllTime = label == 'All Time'),
            borderRadius: BorderRadius.circular(18),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icon,
                    size: 11,
                    color: selected ? MapColors.white : MapColors.darkText,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    label,
                    style: TextStyle(
                      color: selected ? MapColors.white : MapColors.darkText,
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricsGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - 8) / 2;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            SizedBox(
              width: cardWidth,
              child: _metricCard(
                icon: Icons.recycling_rounded,
                iconColor: MapColors.primaryGreen,
                iconBackground: MapColors.lightGreen,
                badge: '+12%',
                badgeColor: MapColors.lightGreen,
                value: '428',
                unit: '',
                label: 'Items Recycled',
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _metricCard(
                icon: Icons.eco_rounded,
                iconColor: MapColors.primaryGreen,
                iconBackground: MapColors.lightGreen,
                badge: 'Offset',
                badgeColor: MapColors.lightGreen,
                value: '85.4',
                unit: ' kg',
                label: 'CO₂ Diverted',
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _metricCard(
                icon: Icons.park_rounded,
                iconColor: MapColors.softGreen,
                iconBackground: MapColors.lightGreen,
                badge: 'Living',
                badgeColor: MapColors.lightGreen,
                value: '4.2',
                unit: ' Trees',
                label: 'Equivalent Saved',
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _metricCard(
                icon: Icons.workspace_premium_rounded,
                iconColor: MapColors.mutedGreen,
                iconBackground: MapColors.lightGreen,
                badge: '★',
                badgeColor: MapColors.lightGreen,
                value: 'Level 5',
                unit: '',
                label: 'Forest Guardian',
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _metricCard({
    required IconData icon,
    required Color iconColor,
    required Color iconBackground,
    required String badge,
    required Color badgeColor,
    required String value,
    required String unit,
    required String label,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 95),
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: MapColors.darkShadow,
            blurRadius: 9,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 25,
                height: 25,
                decoration: BoxDecoration(
                  color: iconBackground,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 14, color: iconColor),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    color: iconColor,
                    fontSize: 7,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: MapColors.darkText,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (unit.isNotEmpty)
                Text(
                  unit,
                  style: const TextStyle(
                    color: MapColors.darkText,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 1),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: MapColors.grayText,
              fontSize: 8,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImpactStory() {
    return _card(
      padding: const EdgeInsets.all(10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              'assets/Regain Eco Renewal Logo.png',
              width: 42,
              height: 42,
              fit: BoxFit.cover,
              semanticLabel: 'ReGain community impact illustration',
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.eco_rounded,
                      color: MapColors.primaryGreen,
                      size: 12,
                    ),
                    SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        'Small Actions, Big Shift',
                        style: TextStyle(
                          color: MapColors.primaryGreen,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                const Text(
                  'Demo story: small recycling habits can help keep useful materials in circulation. Your real account activity is not connected.',
                  style: TextStyle(
                    color: MapColors.bodyText,
                    fontSize: 8,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Next milestone: Water Protector',
                        style: TextStyle(
                          color: MapColors.grayText,
                          fontSize: 7,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _showPledgeDetails,
                      style: TextButton.styleFrom(
                        minimumSize: Size.zero,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 3,
                          vertical: 2,
                        ),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'View Pledge →',
                        style: TextStyle(
                          color: MapColors.primaryGreen,
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMaterialBreakdown() {
    return _card(
      padding: const EdgeInsets.all(11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Material Breakdown',
                  style: TextStyle(
                    color: MapColors.darkText,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              _roundAction(
                tooltip: 'About the sample chart',
                icon: Icons.pie_chart_outline_rounded,
                onTap: () => _showMessage(
                  'Illustrative demo breakdown only; no account or backend data is connected.',
                ),
                size: 23,
                iconSize: 12,
              ),
            ],
          ),
          const SizedBox(height: 3),
          const Text(
            'Distribution of verified recycled goods · DEMO',
            style: TextStyle(color: MapColors.grayText, fontSize: 8),
          ),
          const SizedBox(height: 8),
          for (final material in _materials) ...[
            _materialBar(material),
            if (material != _materials.last) const SizedBox(height: 7),
          ],
          const SizedBox(height: 9),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
            decoration: BoxDecoration(
              color: MapColors.lightGreen,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.verified_user_rounded,
                  color: MapColors.primaryGreen,
                  size: 18,
                ),
                const SizedBox(width: 7),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Clean Stream Score · DEMO',
                        style: TextStyle(
                          color: MapColors.darkText,
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        '92.3% sample score · not independently verified',
                        style: TextStyle(
                          color: MapColors.grayText,
                          fontSize: 7,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.verified_rounded,
                  color: MapColors.primaryGreen,
                  size: 14,
                ),
              ],
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Sample data for design preview only · Not real account statistics',
            textAlign: TextAlign.center,
            style: TextStyle(color: MapColors.grayText, fontSize: 7),
          ),
        ],
      ),
    );
  }

  Widget _materialBar(_MaterialImpact material) {
    return Column(
      children: [
        Row(
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: material.color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                material.name,
                style: const TextStyle(
                  color: MapColors.darkText,
                  fontSize: 8,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '${material.percentage}%',
              style: TextStyle(
                color: material.color,
                fontSize: 8,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: LinearProgressIndicator(
            value: material.percentage / 100,
            minHeight: 5,
            backgroundColor: MapColors.lightGreen,
            valueColor: AlwaysStoppedAnimation<Color>(material.color),
          ),
        ),
      ],
    );
  }

  Widget _buildFindHubCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(
        color: MapColors.primaryGreen,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: MapColors.greenShadow,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ready to multiply your score?',
                  style: TextStyle(
                    color: MapColors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Drop off e-waste this Saturday for 2× points',
                  style: TextStyle(color: MapColors.lightGreen, fontSize: 7),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: _openDropOffPoints,
            style: FilledButton.styleFrom(
              backgroundColor: MapColors.white,
              foregroundColor: MapColors.primaryGreen,
              minimumSize: const Size(58, 28),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              textStyle: const TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.w800,
              ),
              shape: const StadiumBorder(),
            ),
            child: const Text('Find Hub'),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      decoration: const BoxDecoration(
        color: MapColors.lightGreen,
        border: Border(top: BorderSide(color: MapColors.borderGray)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 48,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(
                Icons.home_outlined,
                'Home',
                onTap: () => selectAppTab(context, 0),
              ),
              _navItem(Icons.explore_outlined, 'Map', onTap: _openMap),
              Transform.translate(
                offset: const Offset(0, -7),
                child: Material(
                  color: MapColors.primaryGreen,
                  shape: const CircleBorder(),
                  elevation: 3,
                  child: InkWell(
                    onTap: () => openAppScanner(context),
                    customBorder: const CircleBorder(),
                    child: const SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(
                        Icons.qr_code_scanner_rounded,
                        color: MapColors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
              _navItem(
                Icons.card_giftcard_outlined,
                'Rewards',
                onTap: () => selectAppTab(context, 2),
              ),
              _navItem(
                Icons.person_outline_rounded,
                'Profile',
                onTap: () => selectAppTab(context, 3),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(IconData icon, String label, {required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: 48,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: MapColors.primaryGreen),
            const SizedBox(height: 1),
            Text(
              label,
              style: TextStyle(color: MapColors.bodyText, fontSize: 7),
            ),
          ],
        ),
      ),
    );
  }

  Widget _roundAction({
    required String tooltip,
    required IconData icon,
    required VoidCallback onTap,
    double size = 27,
    double iconSize = 14,
  }) {
    return Material(
      color: MapColors.lightGreen,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: size,
          height: size,
          child: Tooltip(
            message: tooltip,
            child: Icon(icon, color: MapColors.primaryGreen, size: iconSize),
          ),
        ),
      ),
    );
  }

  Widget _card({required Widget child, required EdgeInsets padding}) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: MapColors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [
          BoxShadow(
            color: MapColors.darkShadow,
            blurRadius: 9,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  void _openMap() {
    selectAppTab(context, 1);
  }

  void _openDropOffPoints() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const DropOffPointsScreen()),
    );
  }

  void _showShareInfo() {
    _showMessage(
      'These are sample demo metrics and cannot be shared as verified personal impact.',
    );
  }

  Future<void> _showPledgeDetails() {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.eco_rounded, color: MapColors.primaryGreen),
        title: const Text('Water Protector pledge'),
        content: const Text(
          'This pledge preview is for demonstration only. No pledge or account activity is saved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _MaterialImpact {
  const _MaterialImpact({
    required this.name,
    required this.percentage,
    required this.color,
  });

  final String name;
  final int percentage;
  final Color color;
}
