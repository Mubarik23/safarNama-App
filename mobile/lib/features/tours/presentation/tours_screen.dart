import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/data/catalog_repository.dart';
import '../../../shared/models/travel_models.dart';
import '../../../shared/widgets/catalog_cards.dart';
import '../../../shared/widgets/editorial_widgets.dart';

class ToursScreen extends ConsumerStatefulWidget {
  const ToursScreen({super.key});

  @override
  ConsumerState<ToursScreen> createState() => _ToursScreenState();
}

class _ToursScreenState extends ConsumerState<ToursScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  static const List<Map<String, String>> _destChips = [
    {'id': 'all', 'label': 'All'},
    {'id': 'hunza', 'label': 'Hunza'},
    {'id': 'skardu', 'label': 'Skardu'},
    {'id': 'swat', 'label': 'Swat'},
    {'id': 'kumrat', 'label': 'Kumrat'},
    {'id': 'gwadar', 'label': 'Gwadar'},
    {'id': 'kashmir', 'label': 'Kashmir'},
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final selectedDest = ref.watch(selectedDestinationProvider);
    final toursAsync = ref.watch(toursProvider);

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          decoration: BoxDecoration(
            color: p.bgPage,
            border: Border(bottom: BorderSide(color: p.borderSubtle)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Guided Tour Packages', style: textTheme.headlineLarge),
              const SizedBox(height: 10),
              TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                decoration: InputDecoration(
                  hintText: 'Search Hunza, Deosai, Mahodand, Gwadar...',
                  prefixIcon: const Icon(Icons.search, size: 19),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.close, size: 18),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 34,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _destChips.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, idx) {
                    final chip = _destChips[idx];
                    return ChoiceChip(
                      label: Text(chip['label']!),
                      selected: selectedDest == chip['id'],
                      showCheckmark: false,
                      onSelected: (_) => ref
                          .read(selectedDestinationProvider.notifier)
                          .state = chip['id']!,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: toursAsync.when(
            loading: () => const LoadingSkeletonList(count: 3),
            error: (err, _) => EmptyStateView(
              icon: Icons.error_outline,
              title: 'Could not load tours',
              subtitle: err.toString(),
              actionLabel: 'Retry',
              onAction: () => ref.invalidate(toursProvider),
            ),
            data: (tours) {
              final filtered = tours.where((t) {
                final matchDest =
                    selectedDest == 'all' || t.destinationId == selectedDest;
                final matchQuery = _query.isEmpty ||
                    t.title.toLowerCase().contains(_query) ||
                    t.destinationName.toLowerCase().contains(_query) ||
                    t.region.toLowerCase().contains(_query);
                return matchDest && matchQuery;
              }).toList();

              if (filtered.isEmpty) {
                return EmptyStateView(
                  icon: Icons.landscape_outlined,
                  title: 'No matching expeditions',
                  subtitle: 'Clear your search or select All destinations.',
                  actionLabel: 'Reset Filters',
                  onAction: () {
                    _searchCtrl.clear();
                    setState(() => _query = '');
                    ref.read(selectedDestinationProvider.notifier).state = 'all';
                  },
                );
              }

              return RefreshIndicator(
                onRefresh: () async => ref.invalidate(toursProvider),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 16),
                  itemBuilder: (_, idx) {
                    final tour = filtered[idx];
                    return TourCard(
                      tour: tour,
                      onTap: () => context.push('/tours/${tour.id}'),
                      onBook: () => context.push(
                        '/booking/new',
                        extra: BookingDraft(
                          itemType: 'tour',
                          itemId: tour.id,
                          itemTitle: tour.title,
                          subtitle: '${tour.days}D/${tour.nights}N · ${tour.destinationName}',
                          unitPricePkr: tour.pricePkr,
                          unitLabel: 'per traveller',
                          defaultDurationDays: tour.days,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
