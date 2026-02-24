import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/reservation.dart';
import '../providers/reservation_provider.dart';

class BookingScreen extends ConsumerStatefulWidget {
  final Reservation? editingReservation;
  const BookingScreen({super.key, this.editingReservation});

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = const TimeOfDay(hour: 19, minute: 0);
  int _partySize = 2;
  int? _selectedTable;

  @override
  void initState() {
    super.initState();
    if (widget.editingReservation != null) {
      final res = widget.editingReservation!;
      _firstNameController.text = res.firstName;
      _lastNameController.text = res.lastName;
      _phoneController.text = res.phoneNumber;
      _selectedDate = res.dateTime;
      _selectedTime = TimeOfDay.fromDateTime(res.dateTime);
      _partySize = res.partySize;
      _selectedTable = res.tableNumber;
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  void _checkAvailability() {
    if (_selectedTable == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a table to check its exact status'),
        ),
      );
      return;
    }

    final dateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final isAvailable = ref.read(
      isTableAvailableProvider(
        tableNumber: _selectedTable!,
        dateTime: dateTime,
        excludeReservationId: widget.editingReservation?.id,
      ),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isAvailable ? 'Available!' : 'Currently Booked'),
        content: Text(
          isAvailable
              ? 'Table $_selectedTable is free at ${DateFormat('HH:mm').format(dateTime)}.'
              : 'Table $_selectedTable is currently booked at this time. You can still proceed to join the Waitlist.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _submitBooking() {
    // Validate table selection first
    if (_selectedTable == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a table before booking.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final dateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    if (dateTime.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cannot book a reservation in the past.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final isAvailable = ref.read(
      isTableAvailableProvider(
        tableNumber: _selectedTable!,
        dateTime: dateTime,
        excludeReservationId: widget.editingReservation?.id,
      ),
    );

    final reservation = Reservation(
      id: widget.editingReservation?.id ?? const Uuid().v4(),
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      dateTime: dateTime,
      partySize: _partySize,
      tableNumber: _selectedTable!,
      status: isAvailable ? 'Confirmed' : 'Waitlisted',
    );

    if (widget.editingReservation != null) {
      ref.read(reservationsProvider.notifier).updateReservation(reservation);
    } else {
      ref.read(reservationsProvider.notifier).addReservation(reservation);
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(
          isAvailable ? Icons.check_circle : Icons.schedule,
          color: isAvailable ? Colors.green : Colors.orange,
          size: 48,
        ),
        title: Text(
          isAvailable
              ? (widget.editingReservation != null
                    ? 'Reservation Updated!'
                    : 'Booking Confirmed!')
              : 'Added to Waitlist!',
        ),
        content: Text(
          'Table $_selectedTable is ${isAvailable ? 'reserved' : 'waitlisted'} for ${_firstNameController.text.trim()} ${_lastNameController.text.trim()}\n'
          'on ${DateFormat('MMM dd, yyyy').format(dateTime)} at ${DateFormat('HH:mm').format(dateTime)}\n'
          'Party size: $_partySize guests',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _formKey.currentState!.reset();
              _firstNameController.clear();
              _lastNameController.clear();
              _phoneController.clear();
              setState(() {
                _selectedTable = null;
                _partySize = 2;
                _selectedDate = DateTime.now();
                _selectedTime = TimeOfDay.now();
              });
            },
            child: const Text('Great!'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tables = ref.watch(tablesProvider);
    final currentDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );
    final currentTableAvailable = _selectedTable != null
        ? ref.watch(
            isTableAvailableProvider(
              tableNumber: _selectedTable!,
              dateTime: currentDateTime,
              excludeReservationId: widget.editingReservation?.id,
            ),
          )
        : true;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.editingReservation != null
              ? 'Edit Reservation'
              : 'New Reservation',
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Customer Details',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _firstNameController,
                      decoration: const InputDecoration(
                        labelText: 'First Name',
                      ),
                      validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _lastNameController,
                      decoration: const InputDecoration(labelText: 'Last Name'),
                      validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
                validator: (v) {
                  if (v == null || v.trim().isEmpty)
                    return 'Phone number is required';
                  final digits = v.trim().replaceAll(RegExp(r'[^0-9]'), '');
                  if (digits.length < 10)
                    return 'Enter a valid phone number (min 10 digits)';
                  return null;
                },
              ),
              const SizedBox(height: 32),
              Text(
                'Reservation Details',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectDate(context),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Date',
                          prefixIcon: Icon(Icons.calendar_today),
                        ),
                        child: Text(
                          DateFormat('MMM dd, yyyy').format(_selectedDate),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectTime(context),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Time',
                          prefixIcon: Icon(Icons.access_time),
                        ),
                        child: Text(
                          DateFormat('HH:mm').format(
                            DateTime(
                              0,
                              0,
                              0,
                              _selectedTime.hour,
                              _selectedTime.minute,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: _partySize,
                decoration: const InputDecoration(
                  labelText: 'Party Size (Guests)',
                  prefixIcon: Icon(Icons.people),
                ),
                items: List.generate(10, (index) => index + 1)
                    .map(
                      (e) =>
                          DropdownMenuItem(value: e, child: Text('$e Guests')),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _partySize = v!),
              ),
              const SizedBox(height: 32),
              Text(
                'Assign Table',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: tables.map((table) {
                  final isAvailable = ref.watch(
                    isTableAvailableProvider(
                      tableNumber: table.tableNumber,
                      dateTime: currentDateTime,
                      excludeReservationId: widget.editingReservation?.id,
                    ),
                  );

                  final isSelected = _selectedTable == table.tableNumber;
                  final color = isAvailable
                      ? Theme.of(context).primaryColor
                      : Colors.orange;

                  return ChoiceChip(
                    label: Text(
                      'Table ${table.tableNumber}\n(${table.capacity} seats)\n${isAvailable ? 'Available' : 'Waitlist'}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: isSelected
                            ? color.withOpacity(0.9)
                            : (isAvailable ? Colors.black87 : Colors.orange),
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(
                        () => _selectedTable = selected
                            ? table.tableNumber
                            : null,
                      );
                    },
                    selectedColor: color.withOpacity(0.15),
                    checkmarkColor: color,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(
                        color: isSelected
                            ? color
                            : Colors.grey.withOpacity(0.3),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 40),
              SizedBox(
                height: 56, // Uniform height for both buttons
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _checkAvailability,
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          side: BorderSide(
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Check Availability',
                            style: TextStyle(
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _submitBooking,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: currentTableAvailable
                              ? Theme.of(context).primaryColor
                              : Colors.orange,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            currentTableAvailable
                                ? (widget.editingReservation != null
                                      ? 'Update Reservation'
                                      : 'Confirm Booking')
                                : 'Join Waitlist',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
