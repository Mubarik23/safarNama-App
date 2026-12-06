import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/models/travel_models.dart';
import '../../../shared/widgets/editorial_widgets.dart';
import '../../auth/data/auth_provider.dart';
import '../data/booking_provider.dart';

class BookingWizardScreen extends ConsumerStatefulWidget {
  final BookingDraft draft;

  const BookingWizardScreen({super.key, required this.draft});

  @override
  ConsumerState<BookingWizardScreen> createState() => _BookingWizardScreenState();
}

class _BookingWizardScreenState extends ConsumerState<BookingWizardScreen> {
  int _step = 0; // 0: Dates/Guests, 1: Traveller, 2: Review, 3: Payment, 4: Confirmed
  late DateTime _startDate;
  late int _durationDays;
  int _guests = 2;
  String _paymentMethod = 'jazzcash';
  bool _isSubmitting = false;
  String? _validationError;
  BookingRecord? _confirmedRecord;

  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  final _cnicCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _startDate = DateTime.now().add(const Duration(days: 7));
    _durationDays = widget.draft.defaultDurationDays;

    final user = ref.read(authProvider).user;
    _nameCtrl = TextEditingController(text: user?.fullName ?? '');
    _phoneCtrl = TextEditingController(text: user?.phone ?? '');
    _emailCtrl = TextEditingController(text: user?.email ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _cnicCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  DateTime get _endDate => _startDate.add(Duration(days: _durationDays));

  int get _totalPkr => BookingDraft.calculateTotalPkr(
        itemType: widget.draft.itemType,
        unitPricePkr: widget.draft.unitPricePkr,
        guests: _guests,
        durationDays: _durationDays,
      );

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _startDate = picked);
    }
  }

  void _nextStep() {
    setState(() => _validationError = null);
    if (_step == 1) {
      if (_nameCtrl.text.trim().length < 2) {
        setState(() => _validationError = 'Please enter the lead traveller\'s full name.');
        return;
      }
      if (_phoneCtrl.text.trim().length < 7) {
        setState(() => _validationError = 'Please enter a valid Pakistani contact number.');
        return;
      }
    }
    if (_step < 3) {
      setState(() => _step += 1);
    } else if (_step == 3) {
      _confirmBooking();
    }
  }

  Future<void> _confirmBooking() async {
    setState(() => _isSubmitting = true);
    final record = await ref.read(bookingsProvider.notifier).createBooking(
          draft: widget.draft,
          startDate: _startDate,
          endDate: _endDate,
          guests: _guests,
          travelerName: _nameCtrl.text,
          travelerPhone: _phoneCtrl.text,
          travelerEmail: _emailCtrl.text,
          travelerCnic: _cnicCtrl.text,
          notes: _notesCtrl.text,
          paymentMethod: _paymentMethod,
        );
    if (mounted) {
      setState(() {
        _isSubmitting = false;
        _confirmedRecord = record;
        _step = 4;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    if (_step == 4 && _confirmedRecord != null) {
      return _buildConfirmationScreen(_confirmedRecord!, p, textTheme);
    }

    const stepTitles = [
      '1. Dates & Guests',
      '2. Traveller Info',
      '3. Price Summary',
      '4. Payment Method',
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Booking Wizard')),
      body: Column(
        children: [
          // Progress Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: BoxDecoration(
              color: p.bgElevated,
              border: Border(bottom: BorderSide(color: p.borderSubtle)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.draft.itemTitle, style: textTheme.titleLarge),
                const SizedBox(height: 2),
                Text(widget.draft.subtitle, style: textTheme.bodySmall),
                const SizedBox(height: 10),
                Row(
                  children: List.generate(4, (idx) {
                    final active = idx <= _step;
                    return Expanded(
                      child: Container(
                        height: 4,
                        margin: EdgeInsets.only(right: idx < 3 ? 6 : 0),
                        decoration: BoxDecoration(
                          color: active ? p.primary : p.borderSubtle,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 6),
                Text(
                  stepTitles[_step],
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: p.primary,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_validationError != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: p.rubyTint,
                        border: Border.all(color: p.ruby),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        _validationError!,
                        style: TextStyle(
                          color: p.ruby,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  if (_step == 0) _buildStepDatesAndGuests(p, textTheme),
                  if (_step == 1) _buildStepTravellerDetails(textTheme),
                  if (_step == 2) _buildStepPriceSummary(p, textTheme),
                  if (_step == 3) _buildStepPayment(p, textTheme),
                ],
              ),
            ),
          ),

          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: BoxDecoration(
              color: p.bgCard,
              border: Border(top: BorderSide(color: p.borderSubtle)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_step > 0)
                    EditorialOutlineButton(
                      label: 'Back',
                      onPressed: () => setState(() => _step -= 1),
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('ESTIMATED TOTAL', style: textTheme.labelSmall),
                        Text(
                          AppFormatters.pkr(_totalPkr),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: p.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  PrimaryButton(
                    label: _step == 3 ? 'Confirm Booking' : 'Continue',
                    icon: _step == 3 ? Icons.check : Icons.arrow_forward,
                    isLoading: _isSubmitting,
                    onPressed: _nextStep,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepDatesAndGuests(EditorialPalette p, TextTheme textTheme) {
    final isTour = widget.draft.itemType == 'tour';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Select Dates & Group Size', style: textTheme.headlineMedium),
        const SizedBox(height: 14),
        Card(
          child: ListTile(
            leading: Icon(Icons.calendar_today_outlined, color: p.primary),
            title: Text(isTour ? 'Departure Date' : 'Start / Check-In Date'),
            subtitle: Text(AppFormatters.date(_startDate)),
            trailing: const Text('Change'),
            onTap: _pickStartDate,
          ),
        ),
        const SizedBox(height: 12),
        if (!isTour)
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.draft.itemType == 'hotel' ? 'Nights' : 'Rental Days',
                    style: textTheme.titleMedium,
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: _durationDays > 1
                            ? () => setState(() => _durationDays -= 1)
                            : null,
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text('$_durationDays', style: textTheme.titleLarge),
                      IconButton(
                        onPressed: _durationDays < 21
                            ? () => setState(() => _durationDays += 1)
                            : null,
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Number of Guests', style: textTheme.titleMedium),
                Row(
                  children: [
                    IconButton(
                      key: const Key('guests_decrement_btn'),
                      onPressed:
                          _guests > 1 ? () => setState(() => _guests -= 1) : null,
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Text('$_guests', style: textTheme.titleLarge),
                    IconButton(
                      key: const Key('guests_increment_btn'),
                      onPressed:
                          _guests < 20 ? () => setState(() => _guests += 1) : null,
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStepTravellerDetails(TextTheme textTheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Lead Traveller Information', style: textTheme.headlineMedium),
        const SizedBox(height: 14),
        TextField(
          key: const Key('booking_name_field'),
          controller: _nameCtrl,
          decoration: const InputDecoration(
            labelText: 'Full Name *',
            hintText: 'Ayesha Tariq',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('booking_phone_field'),
          controller: _phoneCtrl,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Mobile / WhatsApp Number *',
            hintText: '+92 300 1234567',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _emailCtrl,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Email Address',
            hintText: 'ayesha@example.com',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _cnicCtrl,
          decoration: const InputDecoration(
            labelText: 'CNIC / Passport (for northern checkpoints)',
            hintText: '35201-1234567-1',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _notesCtrl,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Special Requests (Optional)',
            hintText: 'Pickup point, dietary needs, child seat...',
          ),
        ),
      ],
    );
  }

  Widget _buildStepPriceSummary(EditorialPalette p, TextTheme textTheme) {
    final roomsNeeded = ((_guests + 1) ~/ 2).clamp(1, 10);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Review Price Summary', style: textTheme.headlineMedium),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _SummaryRow('Item', widget.draft.itemTitle),
                Divider(height: 18, color: p.borderSubtle),
                _SummaryRow('Dates', AppFormatters.dateRange(_startDate, _endDate)),
                Divider(height: 18, color: p.borderSubtle),
                _SummaryRow('Guests', '$_guests traveller(s)'),
                if (widget.draft.itemType == 'hotel') ...[
                  Divider(height: 18, color: p.borderSubtle),
                  _SummaryRow('Rooms Required', '$roomsNeeded room(s) × $_durationDays night(s)'),
                ] else if (widget.draft.itemType == 'transport') ...[
                  Divider(height: 18, color: p.borderSubtle),
                  _SummaryRow('Rental Duration', '$_durationDays day(s)'),
                ],
                Divider(height: 18, color: p.borderSubtle),
                _SummaryRow(
                  'Base Tariff',
                  '${AppFormatters.pkr(widget.draft.unitPricePkr)} ${widget.draft.unitLabel}',
                ),
                Divider(height: 20, color: p.borderStrong),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total Payable (PKR)', style: textTheme.titleLarge),
                    Text(
                      AppFormatters.pkr(_totalPkr),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: p.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStepPayment(EditorialPalette p, TextTheme textTheme) {
    const methods = [
      ('jazzcash', 'JazzCash Mobile Wallet', 'Instant mobile wallet mock checkout'),
      ('easypaisa', 'Easypaisa Account', 'Instant mobile account mock checkout'),
      ('raast', 'Raast Instant ID (SBP)', 'Zero-fee interbank transfer'),
      ('cash_on_arrival', 'Cash on Arrival / Departure Desk', 'Pay at departure or resort check-in'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Select Payment Method', style: textTheme.headlineMedium),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: p.goldTint,
            border: Border.all(color: p.gold.withValues(alpha: 0.45)),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            'MVP Mock Payment Mode: No real funds are charged. In production, payment confirmation is verified server-side via a Supabase Edge Function.',
            style: TextStyle(fontSize: 12, color: p.gold, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 14),
        ...methods.map((m) {
          final selected = _paymentMethod == m.$1;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
                side: BorderSide(
                  color: selected ? p.primary : p.borderSubtle,
                  width: selected ? 1.6 : 1,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(4),
                onTap: () => setState(() => _paymentMethod = m.$1),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                  child: Row(
                    children: [
                      Icon(
                        selected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: selected ? p.primary : p.textMuted,
                        size: 21,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(m.$2, style: textTheme.titleMedium),
                            const SizedBox(height: 2),
                            Text(m.$3, style: textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildConfirmationScreen(
    BookingRecord record,
    EditorialPalette p,
    TextTheme textTheme,
  ) {
    return Scaffold(
      appBar: AppBar(title: const Text('Booking Confirmed')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        StatusChip(
                          label: record.status,
                          statusType: record.status,
                        ),
                        Text(
                          record.id,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            color: p.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text('Reservation Recorded', style: textTheme.displayMedium),
                    const SizedBox(height: 6),
                    Text(record.itemTitle, style: textTheme.titleLarge),
                    const SizedBox(height: 14),
                    Divider(color: p.borderSubtle),
                    const SizedBox(height: 10),
                    _SummaryRow('Lead Traveller', record.travelerName),
                    const SizedBox(height: 6),
                    _SummaryRow(
                      'Dates',
                      AppFormatters.dateRange(record.startDate, record.endDate),
                    ),
                    const SizedBox(height: 6),
                    _SummaryRow('Guests', '${record.guests}'),
                    const SizedBox(height: 6),
                    _SummaryRow('Payment Ref', record.paymentReference),
                    const SizedBox(height: 6),
                    _SummaryRow('Total Amount', AppFormatters.pkr(record.totalPkr)),
                    const SizedBox(height: 20),
                    PrimaryButton(
                      label: 'View My Bookings',
                      icon: Icons.receipt_long_outlined,
                      fullWidth: true,
                      onPressed: () => context.go('/bookings'),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: EditorialOutlineButton(
                        label: 'Return to Home',
                        onPressed: () => context.go('/'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 13, color: p.textMuted)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: p.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
