import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/data/catalog_repository.dart';
import '../../../shared/data/pakistan_seed_data.dart';
import '../../../shared/models/travel_models.dart';
import '../../../shared/widgets/editorial_widgets.dart';
import '../data/ai_planner_service.dart';

class AiPlannerScreen extends ConsumerStatefulWidget {
  const AiPlannerScreen({super.key});

  @override
  ConsumerState<AiPlannerScreen> createState() => _AiPlannerScreenState();
}

class _AiPlannerScreenState extends ConsumerState<AiPlannerScreen> {
  static const _service = AiPlannerService();

  static const _quickDepartureCities = [
    'Islamabad',
    'Lahore',
    'Karachi',
    'Peshawar',
    'Quetta',
    'Gwadar',
    'Turbat',
    'Khuzdar',
  ];
  static const _travelerGroups = ['Solo', 'Couple', 'Family', 'Friends'];
  static const _comfortTiers = ['Budget', 'Standard', 'Luxury'];

  String _selectedDestinationId = 'hunza';
  String _departureCity = 'Islamabad';
  int _days = 5;
  int _travelersCount = 2;
  String _travelerGroup = 'Couple';
  String _comfortTier = 'Standard';
  final _notesController = TextEditingController();

  bool _isGenerating = false;
  GeneratedItinerary? _itinerary;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _generatePlan(
    List<Destination> destinations,
    List<RoadAlert> roadAlerts,
  ) async {
    final dest = destinations.firstWhere(
      (d) => d.id == _selectedDestinationId,
      orElse: () => destinations.first,
    );

    setState(() => _isGenerating = true);
    try {
      final result = await _service.generateItinerary(
        destination: dest,
        days: _days,
        travelersCount: _travelersCount,
        travelerGroup: _travelerGroup,
        comfortTier: _comfortTier,
        departureCity: _departureCity,
        customNotes: _notesController.text,
        roadAlerts: roadAlerts,
      );
      if (mounted) {
        setState(() => _itinerary = result);
      }
    } finally {
      if (mounted) {
        setState(() => _isGenerating = false);
      }
    }
  }

  void _copyPlan(GeneratedItinerary plan) {
    Clipboard.setData(ClipboardData(text: plan.toShareableText()));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Itinerary copied to clipboard.')),
    );
  }

  void _bookGeneratedTrip(GeneratedItinerary plan) {
    final draft = BookingDraft(
      itemType: 'tour',
      itemId: 'ai-plan-${plan.destinationId}-${plan.days}d',
      itemTitle: '${plan.days}-Day ${plan.destinationName} (${plan.comfortTier})',
      subtitle:
          '${plan.days}D/${plan.days - 1}N · From ${plan.departureCity} · ${plan.travelerGroup}',
      unitPricePkr: plan.budget.perPersonPkr,
      unitLabel: 'per traveller (est.)',
      defaultDurationDays: plan.days,
    );
    context.push('/booking/new', extra: draft);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    final destinationsAsync = ref.watch(destinationsProvider);
    final roadAlertsAsync = ref.watch(roadAlertsProvider);

    final destinations = destinationsAsync.valueOrNull?.isNotEmpty == true
        ? destinationsAsync.valueOrNull!
        : PakistanSeedData.destinations;
    final roadAlerts = roadAlertsAsync.valueOrNull?.isNotEmpty == true
        ? roadAlertsAsync.valueOrNull!
        : PakistanSeedData.roadAlerts();

    return Scaffold(
      appBar: AppBar(
        title: const Text('SafarAI Trip Planner'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
        children: [
          const SectionKicker(
            label: 'SafarAI Gazette',
            icon: Icons.auto_awesome,
          ),
          const SizedBox(height: 10),
          Text(
            'Build your Pakistan itinerary & PKR budget.',
            style: textTheme.headlineLarge,
          ),
          const SizedBox(height: 6),
          Text(
            'Combines live highway clearance, seasonal timings, and verified destination highlights.',
            style: textTheme.bodyMedium?.copyWith(color: p.textSecondary),
          ),
          const SizedBox(height: 16),

          // Parameters Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: p.bgCard,
              border: Border.all(color: p.borderSubtle),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('1. Destination Corridor', style: textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: destinations.map((dest) {
                    final selected = dest.id == _selectedDestinationId;
                    return ChoiceChip(
                      label: Text(dest.name),
                      selected: selected,
                      onSelected: (_) => setState(() => _selectedDestinationId = dest.id),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                Text('2. Departure City', style: textTheme.titleMedium),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  key: ValueKey(_departureCity),
                  initialValue: _departureCity,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Select any city (All Balochistan & Major Hubs)',
                    prefixIcon: Icon(Icons.location_city_outlined),
                  ),
                  items: AiPlannerService.allDepartureCities
                      .map(
                        (city) => DropdownMenuItem<String>(
                          value: city,
                          child: Text(
                            AiPlannerService.balochistanCities.contains(city)
                                ? '$city (Balochistan)'
                                : city,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _departureCity = val);
                    }
                  },
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _quickDepartureCities.map((city) {
                    return ChoiceChip(
                      label: Text(city),
                      selected: _departureCity == city,
                      onSelected: (_) => setState(() => _departureCity = city),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('3. Trip Duration', style: textTheme.titleMedium),
                    Text(
                      '$_days Days / ${_days - 1} Nights',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: p.primary,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _days.toDouble(),
                  min: 2,
                  max: 10,
                  divisions: 8,
                  label: '$_days Days',
                  onChanged: (v) => setState(() => _days = v.round()),
                ),
                const SizedBox(height: 8),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('4. Travellers', style: textTheme.titleMedium),
                    Row(
                      children: [
                        IconButton(
                          onPressed: _travelersCount > 1
                              ? () => setState(() => _travelersCount--)
                              : null,
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text(
                          '$_travelersCount',
                          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        IconButton(
                          onPressed: _travelersCount < 12
                              ? () => setState(() => _travelersCount++)
                              : null,
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _travelerGroups.map((group) {
                    return ChoiceChip(
                      label: Text(group),
                      selected: _travelerGroup == group,
                      onSelected: (_) {
                        setState(() {
                          _travelerGroup = group;
                          if (group == 'Solo') _travelersCount = 1;
                          if (group == 'Couple' && _travelersCount < 2) _travelersCount = 2;
                          if (group == 'Family' && _travelersCount < 3) _travelersCount = 4;
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                Text('5. Comfort Tier', style: textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _comfortTiers.map((tier) {
                    return ChoiceChip(
                      label: Text(tier),
                      selected: _comfortTier == tier,
                      onSelected: (_) => setState(() => _comfortTier = tier),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                Text('6. Special Preferences (Optional)', style: textTheme.titleMedium),
                const SizedBox(height: 8),
                TextField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    hintText: 'e.g., Sunrise photography, kid-friendly stops, trout dinner...',
                  ),
                ),
                const SizedBox(height: 18),

                PrimaryButton(
                  label: 'Generate Day-by-Day Plan',
                  icon: Icons.auto_awesome,
                  fullWidth: true,
                  isLoading: _isGenerating,
                  onPressed: () => _generatePlan(destinations, roadAlerts),
                ),
              ],
            ),
          ),

          if (_itinerary != null) ...[
            const SizedBox(height: 24),
            _ItineraryResultSection(
              plan: _itinerary!,
              onCopy: () => _copyPlan(_itinerary!),
              onBook: () => _bookGeneratedTrip(_itinerary!),
            ),
          ],
        ],
      ),
    );
  }
}

class _ItineraryResultSection extends StatelessWidget {
  final GeneratedItinerary plan;
  final VoidCallback onCopy;
  final VoidCallback onBook;

  const _ItineraryResultSection({
    required this.plan,
    required this.onCopy,
    required this.onBook,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            StatusChip(
              label: plan.isCloudAi ? 'Gemini Cloud AI' : 'Verified Local Planner',
              statusType: plan.isCloudAi ? 'confirmed' : 'open',
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${plan.days}D / ${plan.days - 1}N · ${plan.comfortTier}',
                style: textTheme.bodySmall?.copyWith(color: p.textSecondary),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(plan.destinationName, style: textTheme.headlineLarge),
        const SizedBox(height: 6),
        Text(plan.summary, style: textTheme.bodyMedium?.copyWith(color: p.textSecondary)),
        const SizedBox(height: 16),

        // Budget Summary Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: p.bgCard,
            border: Border.all(color: p.borderSubtle),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Estimated PKR Budget', style: textTheme.titleMedium),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    AppFormatters.pkr(plan.budget.totalPkr),
                    style: textTheme.headlineMedium?.copyWith(
                      color: p.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '(${AppFormatters.pkr(plan.budget.perPersonPkr)} / traveller)',
                    style: textTheme.bodySmall?.copyWith(color: p.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Divider(color: p.borderSubtle, height: 1),
              const SizedBox(height: 10),
              _BudgetRow(label: 'Accommodation (${plan.days - 1} nights)', amount: plan.budget.stayPkr),
              _BudgetRow(label: 'Transport & 4x4 Transit', amount: plan.budget.transportPkr),
              _BudgetRow(label: 'Meals & Local Dining', amount: plan.budget.foodPkr),
              _BudgetRow(label: 'Entry Permits & Sightseeing', amount: plan.budget.activitiesPkr),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Road & Season Advisory Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.bgElevated,
            border: Border.all(color: p.borderSubtle),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.alt_route_outlined, size: 17, color: p.primary),
                  const SizedBox(width: 6),
                  Text('Corridor & Road Advisory', style: textTheme.titleSmall),
                ],
              ),
              const SizedBox(height: 6),
              Text(plan.roadAdvisory, style: textTheme.bodySmall),
              const SizedBox(height: 6),
              Text(
                'Altitude: ${plan.altitude}  ·  Best Season: ${plan.bestSeason}',
                style: textTheme.bodySmall?.copyWith(color: p.textMuted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        Text('Day-by-Day Expedition Plan', style: textTheme.headlineMedium),
        const SizedBox(height: 10),
        ...plan.schedule.map((day) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.bgCard,
              border: Border.all(color: p.borderSubtle),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: p.primary,
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: Text(
                        'Day ${day.day}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFF6F4EE),
                        ),
                      ),
                    ),
                    Text(
                      AppFormatters.pkr(day.estimatedCostPkr),
                      style: textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: p.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(day.title, style: textTheme.titleMedium),
                const SizedBox(height: 8),
                _SlotLine(label: 'Morning', text: day.morning),
                _SlotLine(label: 'Afternoon', text: day.afternoon),
                _SlotLine(label: 'Evening', text: day.evening),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.hotel_outlined, size: 15, color: p.textMuted),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        day.stay,
                        style: textTheme.bodySmall?.copyWith(color: p.textSecondary),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),

        // Packing Checklist
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.bgCard,
            border: Border.all(color: p.borderSubtle),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Packing & Checkpost Essentials', style: textTheme.titleMedium),
              const SizedBox(height: 8),
              ...plan.packingTips.map(
                (tip) => Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.check_circle_outline, size: 15, color: p.primary),
                      const SizedBox(width: 8),
                      Expanded(child: Text(tip, style: textTheme.bodySmall)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        Row(
          children: [
            Expanded(
              child: EditorialOutlineButton(
                label: 'Copy Plan',
                icon: Icons.copy_outlined,
                onPressed: onCopy,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: PrimaryButton(
                label: 'Book This Trip',
                icon: Icons.calendar_today_outlined,
                onPressed: onBook,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _BudgetRow extends StatelessWidget {
  final String label;
  final int amount;

  const _BudgetRow({required this.label, required this.amount});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: p.textSecondary),
            ),
          ),
          Text(
            AppFormatters.pkr(amount),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _SlotLine extends StatelessWidget {
  final String label;
  final String text;

  const _SlotLine({required this.label, required this.text});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: RichText(
        text: TextSpan(
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: p.textSecondary),
          children: [
            TextSpan(
              text: '$label: ',
              style: TextStyle(fontWeight: FontWeight.w700, color: p.textPrimary),
            ),
            TextSpan(text: text),
          ],
        ),
      ),
    );
  }
}
