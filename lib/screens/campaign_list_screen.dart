import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/campaign_provider.dart';
import '../widgets/campaign_card.dart';
import '../widgets/custom_loader.dart';

final searchQueryProvider = StateProvider<String>((ref) => '');
final filterStatusProvider = StateProvider<String>((ref) => 'All');

class CampaignListScreen extends ConsumerWidget {
  const CampaignListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final campaignsAsync = ref.watch(campaignsProvider);
    final searchQuery = ref.watch(searchQueryProvider);
    final filterStatus = ref.watch(filterStatusProvider);

    // Theme Helpers
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final searchBgColor = Theme.of(context).cardColor;
    final chipUnselectedBg = isDark ? Colors.white10 : Colors.grey[200];
    final emptyTextColor = isDark ? Colors.grey : Colors.grey[600];

    return Column(
      children: [
        // --- Search Bar ---
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: searchBgColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: TextField(
              onChanged: (value) =>
                  ref.read(searchQueryProvider.notifier).state = value,
              style: TextStyle(color: textColor),
              decoration: const InputDecoration(
                icon: Icon(Icons.search, color: Colors.grey),
                hintText: 'Search Campaigns...',
                hintStyle: TextStyle(color: Colors.grey),
                border: InputBorder.none,
                suffixIcon: Icon(Icons.tune, color: Colors.grey),
              ),
            ),
          ),
        ),

        // --- Filter Chips ---
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            children: ['All', 'Active', 'Paused'].map((status) {
              final isSelected = filterStatus == status;
              return GestureDetector(
                onTap: () =>
                    ref.read(filterStatusProvider.notifier).state = status,
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF00E5FF).withOpacity(0.2)
                        : chipUnselectedBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: isSelected
                            ? const Color(0xFF00E5FF)
                            : Colors.transparent),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: isSelected
                          ? const Color(0xFF00E5FF)
                          : (isDark ? Colors.grey[400] : Colors.grey[700]),
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 12,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        // --- Campaign List ---
        Expanded(
          child: campaignsAsync.when(
            loading: () => const Center(child: CustomLoader(size: 60)),
            error: (err, stack) => Center(
                child: Text('Error: $err',
                    style: const TextStyle(color: Colors.red))),
            data: (campaigns) {
              final filteredCampaigns = campaigns.where((campaign) {
                final matchesSearch = campaign.name
                    .toLowerCase()
                    .contains(searchQuery.toLowerCase());
                final matchesStatus = filterStatus == 'All' ||
                    campaign.status.toLowerCase() == filterStatus.toLowerCase();

                return matchesSearch && matchesStatus;
              }).toList();

              if (filteredCampaigns.isEmpty) {
                return Center(
                    child: Text('No campaigns match your filters.',
                        style: TextStyle(color: emptyTextColor)));
              }

              return CustomScrollView(
                physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics()),
                slivers: [
                  CupertinoSliverRefreshControl(
                    onRefresh: () async {
                      await ref.refresh(campaignsProvider.future);
                    },
                    builder: (context, refreshState, pulledExtent,
                        refreshTriggerPullDistance, refreshIndicatorExtent) {
                      return Container(
                        alignment: Alignment.center,
                        padding: const EdgeInsets.only(top: 16.0),
                        child: const CustomLoader(size: 32),
                      );
                    },
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.all(16.0),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          return CampaignCard(
                              campaign: filteredCampaigns[index]);
                        },
                        childCount: filteredCampaigns.length,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}