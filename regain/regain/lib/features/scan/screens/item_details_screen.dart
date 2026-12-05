import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../collection/provider/collection_provider.dart';
import '../theme/scan_colors.dart';
import '../provider/scan_provider.dart';
import '../models/scanned_item.dart';

class ItemDetailsScreen extends StatelessWidget {
  const ItemDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scan = context.watch<ScanProvider>();
    final item = scan.scannedItem;

    
    if (item == null) {
      return const Scaffold(
        backgroundColor: ScanColors.lightBg,
        body: Center(
          child: CircularProgressIndicator(color: ScanColors.primary),
        ),
      );
    }

    return Scaffold(
      backgroundColor: ScanColors.lightBg,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(context),
            _buildAiBar(),
            Expanded(
              child: Stack(
                children: [
                  _buildImageHeader(
                    item,
                    scan.imageFile == null
                        ? null
                        : Image.file(scan.imageFile!, fit: BoxFit.cover),
                  ),
                  _buildBottomSheet(context, item),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  
  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 16, 6),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: ScanColors.textDark,
              size: 22,
            ),
          ),
          const SizedBox(width: 6),
          const Expanded(
            child: Text(
              'Item Details',
              style: TextStyle(
                color: ScanColors.textDark,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  
  Widget _buildAiBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
      child: Row(
        children: [
          const CircleAvatar(radius: 4, backgroundColor: ScanColors.primary),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'AI MATERIAL IDENTIFIER ACTIVE',
              style: TextStyle(
                color: ScanColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
            ),
          ),
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: ScanColors.softGreen,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.info_outline,
              color: ScanColors.textDark,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  
  Widget _buildImageHeader(ScannedItem item, Widget? photo) {
    return Positioned(
      top: 0,
      left: 20,
      right: 20,
      height: 260,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFA9CFC0), Color(0xFFC9DED5)],
            ),
          ),
          child: Stack(
            children: [
              
              if (photo != null)
                Positioned.fill(child: photo)
              else if (item.resinCode == '01')
                Positioned.fill(
                  child: Image.asset(
                    'assets/images/pet_bottle.png',
                    fit: BoxFit.cover,
                    semanticLabel: 'PET bottle',
                  ),
                )
              else
                Center(
                  child: Icon(
                    Icons.recycling_rounded,
                    size: 94,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),

              
              Positioned(
                top: 14,
                left: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: ScanColors.textDark.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.grid_view_rounded,
                        color: Colors.white70,
                        size: 14,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${(item.confidence + 1.4).toStringAsFixed(1)}% Match',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              
              Positioned(
                right: 14,
                bottom: 40,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: ScanColors.primary,
                        size: 16,
                      ),
                      SizedBox(width: 5),
                      Text(
                        'ML Kit photo label',
                        style: TextStyle(
                          color: ScanColors.textDark,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  
  Widget _buildBottomSheet(BuildContext context, ScannedItem item) {
    return Positioned(
      top: 235,
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [
            BoxShadow(
              color: Color(0x1A000000),
              blurRadius: 14,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              _buildTitleRow(item),
              const SizedBox(height: 8),
              _buildSubtitle(item),
              const SizedBox(height: 16),
              if (item.detectedLabel.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text('ML Kit: ${item.detectedLabel}'),
                ),
              if (item.greenPoints > 0 || item.co2Offset > 0)
                _buildStatsRow(item),
              const SizedBox(height: 14),
              _buildFunFact(item),
              const SizedBox(height: 20),
              _buildPrepSteps(item),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.recycling),
                title: const Text('Find a recycling point'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pushNamed(context, AppRoutes.dropOffPoints),
              ),
              const SizedBox(height: 20),
              _buildAddButton(context, item),
              const SizedBox(height: 14),
              _buildRetake(context),
            ],
          ),
        ),
      ),
    );
  }

  
  Widget _buildTitleRow(ScannedItem item) {
    return Row(
      children: [
        Expanded(
          child: Text(
            item.name,
            style: const TextStyle(
              color: ScanColors.textDark,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (item.isRecyclable)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: ScanColors.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle, color: Colors.white, size: 16),
                SizedBox(width: 5),
                Text(
                  'Possible recyclable',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildSubtitle(ScannedItem item) {
    return Row(
      children: [
        const Icon(Icons.recycling, color: ScanColors.primary, size: 16),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            '${item.plasticType} • Resin Code ${item.resinCode}',
            style: const TextStyle(color: ScanColors.textGrey, fontSize: 13),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  
  Widget _buildStatsRow(ScannedItem item) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: ScanColors.cardBg.withOpacity(0.6),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: _statCard(
              icon: Icons.monetization_on,
              iconColor: ScanColors.gold,
              circleColor: const Color(0xFFFCEFC4),
              value: '+${item.greenPoints} GP',
              label: 'Green Points',
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _statCard(
              icon: Icons.recycling,
              iconColor: ScanColors.primary,
              circleColor: ScanColors.softGreen,
              value: 'Plastics',
              label: 'Category ${item.resinCode}',
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _statCard(
              icon: Icons.eco_outlined,
              iconColor: ScanColors.primary,
              circleColor: ScanColors.softGreen,
              value: '-${item.co2Offset} kg',
              label: 'CO₂ Offset',
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard({
    required IconData icon,
    required Color iconColor,
    required Color circleColor,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: circleColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                color: ScanColors.textDark,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: const TextStyle(color: ScanColors.textGrey, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  
  Widget _buildFunFact(ScannedItem item) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ScanColors.cardBg.withOpacity(0.7),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: ScanColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.park, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Every Bottle Counts!',
                  style: TextStyle(
                    color: ScanColors.textDark,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.funFact,
                  style: const TextStyle(
                    color: ScanColors.textGrey,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  
  Widget _buildPrepSteps(ScannedItem item) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.check_circle_outline,
              color: ScanColors.primary,
              size: 20,
            ),
            const SizedBox(width: 6),
            const Expanded(
              child: Text(
                'Quick Prep Steps',
                style: TextStyle(
                  color: ScanColors.textDark,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              '${item.prepSteps.length} steps',
              style: const TextStyle(
                color: ScanColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...List.generate(item.prepSteps.length, (i) {
          final parts = item.prepSteps[i].split('|');
          final title = parts[0];
          final desc = parts.length > 1 ? parts[1] : '';
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: ScanColors.cardBg.withOpacity(0.7),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 22,
                  height: 22,
                  margin: const EdgeInsets.only(top: 2),
                  decoration: BoxDecoration(
                    color: ScanColors.primary,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${i + 1}. $title',
                        style: const TextStyle(
                          color: ScanColors.textDark,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        desc,
                        style: const TextStyle(
                          color: ScanColors.textGrey,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  
  Widget _buildAddButton(BuildContext context, ScannedItem item) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: item.isRecyclable
            ? () {
                final accountId = FirebaseAuth.instance.currentUser?.uid ?? '';
                final entry = context.read<CollectionProvider>().add(accountId, item);
                Navigator.pushNamed(
                  context, AppRoutes.addedToCollection, arguments: entry,
                );
              }
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: ScanColors.primary,
          foregroundColor: Colors.white,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Add to Collection',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            SizedBox(width: 8),
            Icon(Icons.arrow_forward, size: 20),
          ],
        ),
      ),
    );
  }

  
  Widget _buildRetake(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: () {
          context.read<ScanProvider>().clearScan();
          Navigator.maybePop(context);
        },
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.photo_camera_outlined,
              color: ScanColors.textGrey,
              size: 18,
            ),
            SizedBox(width: 6),
            Text(
              'Retake / Scan Another Item',
              style: TextStyle(
                color: ScanColors.textGrey,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
