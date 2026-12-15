import 'package:flutter/material.dart';

import 'trip.dart';
import '../catalogue/country.dart';

class TripFormScreen extends StatefulWidget {
  const TripFormScreen({super.key, this.trip, this.country});

  final Trip? trip;
  final Country? country;

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _countryController;
  late final TextEditingController _codeController;
  late final TextEditingController _budgetController;
  late final TextEditingController _notesController;

  late DateTime _startDate;
  late DateTime _endDate;
  late String _status;
  late int _rating;
  late final List<Object> _initialValues;

  bool _allowPop = false;
  bool _dialogOpen = false;

  List<Object> get _currentValues => [
    _countryController.text,
    _codeController.text,
    _budgetController.text,
    _notesController.text,
    _startDate,
    _endDate,
    _status,
    _rating,
  ];

  bool get _isDirty {
    final current = _currentValues;

    for (int i = 0; i < current.length; i++) {
      if (current[i] != _initialValues[i]) {
        return true;
      }
    }

    return false;
  }

  void _onFieldChanged() {
    setState(() {});
  }

  @override
  void initState() {
    super.initState();

    final trip = widget.trip;

    _countryController = TextEditingController(
      text: trip?.countryName ?? widget.country?.name.common ?? '',
    );

    _codeController = TextEditingController(
      text: trip?.countryCode ?? widget.country?.code ?? '',
    );

    _budgetController = TextEditingController(
      text: trip?.budget.toString() ?? '',
    );

    _notesController = TextEditingController(text: trip?.notes ?? '');

    _startDate = trip?.startDate ?? DateTime.now();
    _endDate = trip?.endDate ?? DateTime.now().add(const Duration(days: 1));

    _status = trip?.status ?? 'planned';
    _rating = trip?.rating ?? 3;
    _initialValues = _currentValues;

    _countryController.addListener(_onFieldChanged);
    _codeController.addListener(_onFieldChanged);
    _budgetController.addListener(_onFieldChanged);
    _notesController.addListener(_onFieldChanged);
  }

  @override
  void dispose() {
    _countryController.dispose();
    _codeController.dispose();
    _budgetController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool isStart) async {
    final date = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (date == null || !mounted) return;

    setState(() {
      if (isStart) {
        _startDate = date;

        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate.add(const Duration(days: 1));
        }
      } else {
        _endDate = date;
      }
    });
  }

  String _formatDate(DateTime date) {
    return '${date.day}.${date.month}.${date.year}';
  }

  Future<void> _confirmDiscard() async {
    if (_dialogOpen) return;

    _dialogOpen = true;

    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text(
          'You have unsaved changes. '
          'Are you sure you want to leave?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );

    _dialogOpen = false;

    if (discard != true || !mounted) return;

    _closeForm();
  }

  void _closeForm([Trip? trip]) {
    setState(() {
      _allowPop = true;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      Navigator.pop(context, trip);
    });
  }

  void _save() {
    // `!` is safe: the Form with _formKey is always built while this button exists.
    if (!_formKey.currentState!.validate()) return;

    if (_endDate.isBefore(_startDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('End date must be after start date')),
      );
      return;
    }

    final trip = Trip(
      id: widget.trip?.id ?? '',
      countryCode: _codeController.text.trim().toUpperCase(),
      countryName: _countryController.text.trim(),
      startDate: _startDate,
      endDate: _endDate,
      budget: double.parse(_budgetController.text.trim()),
      notes: _notesController.text.trim(),
      rating: _rating,
      status: _status,
    );

    _closeForm(trip);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Trip>(
      canPop: _allowPop || !_isDirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        await _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.trip == null ? 'Add Trip' : 'Edit Trip'),
        ),
        body: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ..._buildTextFields(),
              ..._buildDateFields(),
              ..._buildDropdowns(),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check),
                label: const Text('Save Trip'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildTextFields() {
    return [
      TextFormField(
        controller: _countryController,
        decoration: const InputDecoration(
          labelText: 'Country name',
          border: OutlineInputBorder(),
        ),
        textInputAction: TextInputAction.next,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Enter country name';
          }
          return null;
        },
      ),
      const SizedBox(height: 16),
      TextFormField(
        controller: _codeController,
        decoration: const InputDecoration(
          labelText: 'Country code (KZ, JP...)',
          border: OutlineInputBorder(),
        ),
        textInputAction: TextInputAction.next,
        validator: (value) {
          if (!RegExp(r'^[a-zA-Z]{2}$').hasMatch(value?.trim() ?? '')) {
            return 'Enter a two-letter country code';
          }
          return null;
        },
      ),
      const SizedBox(height: 16),
      TextFormField(
        controller: _budgetController,
        decoration: const InputDecoration(
          labelText: 'Budget',
          border: OutlineInputBorder(),
        ),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textInputAction: TextInputAction.next,
        validator: (value) {
          final budget = double.tryParse(value?.trim() ?? '');

          if (budget == null || !budget.isFinite || budget <= 0) {
            return 'Enter a valid budget';
          }
          return null;
        },
      ),
      const SizedBox(height: 16),
      TextFormField(
        controller: _notesController,
        decoration: const InputDecoration(
          labelText: 'Notes',
          border: OutlineInputBorder(),
        ),
        maxLines: 3,
        textInputAction: TextInputAction.done,
        onTapOutside: (_) {
          FocusScope.of(context).unfocus();
        },
      ),
      const SizedBox(height: 16),
    ];
  }

  List<Widget> _buildDateFields() {
    return [
      ListTile(
        leading: const Icon(Icons.calendar_today),
        title: const Text('Start date'),
        subtitle: Text(_formatDate(_startDate)),
        onTap: () => _pickDate(true),
      ),
      ListTile(
        leading: const Icon(Icons.calendar_month),
        title: const Text('End date'),
        subtitle: Text(_formatDate(_endDate)),
        onTap: () => _pickDate(false),
      ),
      const SizedBox(height: 16),
    ];
  }

  List<Widget> _buildDropdowns() {
    return [
      DropdownButtonFormField<String>(
        initialValue: _status,
        decoration: const InputDecoration(
          labelText: 'Status',
          border: OutlineInputBorder(),
        ),
        items: const [
          DropdownMenuItem(value: 'planned', child: Text('Planned')),
          DropdownMenuItem(value: 'booked', child: Text('Booked')),
          DropdownMenuItem(value: 'done', child: Text('Completed')),
        ],
        onChanged: (value) {
          if (value != null) {
            setState(() => _status = value);
          }
        },
      ),
      const SizedBox(height: 16),
      DropdownButtonFormField<int>(
        initialValue: _rating,
        decoration: const InputDecoration(
          labelText: 'Rating',
          border: OutlineInputBorder(),
        ),
        items: List.generate(
          5,
          (index) => DropdownMenuItem(
            value: index + 1,
            child: Text('${index + 1} / 5'),
          ),
        ),
        onChanged: (value) {
          if (value != null) {
            setState(() => _rating = value);
          }
        },
      ),
    ];
  }
}
