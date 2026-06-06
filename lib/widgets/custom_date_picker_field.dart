import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class CustomDatePickerField extends StatefulWidget {
  final DateTime? initialDate;
  final String labelText;
  final ValueChanged<DateTime?> onDateChanged;
  final bool isYearUnknown;
  final ValueChanged<bool>? onYearUnknownChanged;
  final bool isDayUnknown;
  final ValueChanged<bool>? onDayUnknownChanged;

  const CustomDatePickerField({
    super.key,
    this.initialDate,
    required this.labelText,
    required this.onDateChanged,
    this.isYearUnknown = false,
    this.onYearUnknownChanged,
    this.isDayUnknown = false,
    this.onDayUnknownChanged,
  });

  @override
  State<CustomDatePickerField> createState() => _CustomDatePickerFieldState();
}

class _CustomDatePickerFieldState extends State<CustomDatePickerField> {
  late TextEditingController _yearController;
  late TextEditingController _monthDayController;
  DateTime? _currentDate;

  @override
  void initState() {
    super.initState();
    _currentDate = widget.initialDate;
    _yearController = TextEditingController(
      text: _currentDate != null ? _currentDate!.year.toString() : '',
    );
    _monthDayController = TextEditingController(
      text: _currentDate != null 
          ? (widget.isDayUnknown ? '01/01' : DateFormat('MM/dd').format(_currentDate!)) 
          : '',
    );
  }

  @override
  void didUpdateWidget(CustomDatePickerField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((widget.initialDate != oldWidget.initialDate && widget.initialDate != _currentDate) ||
        widget.isDayUnknown != oldWidget.isDayUnknown) {
      _currentDate = widget.initialDate;
      _updateTextControllers();
    }
  }

  void _updateTextControllers() {
    if (_currentDate != null) {
      if (!widget.isYearUnknown) {
        _yearController.text = _currentDate!.year.toString();
      }
      if (widget.isDayUnknown) {
        _monthDayController.text = '01/01';
      } else {
        _monthDayController.text = DateFormat('MM/dd').format(_currentDate!);
      }
    } else {
      _yearController.clear();
      _monthDayController.clear();
    }
  }

  void _handleInputChanged() {
    final yearStr = _yearController.text;
    final rawText = _monthDayController.text;
    
    if (rawText.isEmpty && !widget.isDayUnknown) {
      _currentDate = null;
      widget.onDateChanged(null);
      return;
    }

    int year = int.tryParse(yearStr) ?? DateTime.now().year;
    int month = 1;
    int day = 1;
    bool parsed = false;

    if (widget.isDayUnknown) {
      month = 1;
      day = 1;
      parsed = true;
    } else {
      // Try parsing as slash separated format "M/D" or "MM/DD"
      if (rawText.contains('/')) {
        final parts = rawText.split('/');
        if (parts.length == 2) {
          final m = int.tryParse(parts[0]);
          final d = int.tryParse(parts[1]);
          if (m != null && d != null) {
            month = m;
            day = d;
            parsed = true;
          }
        }
      }

      // Fallback to existing digit-only parsing logic if not yet parsed
      if (!parsed) {
        final mdStr = rawText.replaceAll('/', '');
        if (mdStr.length >= 3) {
          if (mdStr.length == 3) {
            month = int.tryParse(mdStr.substring(0, 1)) ?? 1;
            day = int.tryParse(mdStr.substring(1)) ?? 1;
          } else {
            month = int.tryParse(mdStr.substring(0, 2)) ?? 1;
            day = int.tryParse(mdStr.substring(2, 4)) ?? 1;
          }
          parsed = true;
        }
      }
    }

    if (!parsed) {
      // Too short or invalid format to parse
      return;
    }

    // Validation
    if (month < 1) month = 1;
    if (month > 12) month = 12;
    int maxDays = DateUtils.getDaysInMonth(year, month);
    if (day < 1) day = 1;
    if (day > maxDays) day = maxDays;

    final newDate = DateTime(year, month, day);
    if (_currentDate != newDate) {
      _currentDate = newDate;
      widget.onDateChanged(newDate);
    }
  }

  Future<void> _showCalendar() async {
    final firstDate = DateTime(1900);
    final lastDate = DateTime.now().add(const Duration(days: 3650));
    
    // Clamp initialDate to valid range
    DateTime initialDate = _currentDate ?? DateTime.now();
    if (initialDate.isBefore(firstDate)) {
      initialDate = firstDate;
    } else if (initialDate.isAfter(lastDate)) {
      initialDate = lastDate;
    }
    
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      locale: const Locale('ja', 'JP'),
    );
    if (picked != null) {
      setState(() {
        _currentDate = picked;
        _updateTextControllers();
      });
      widget.onDateChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.labelText.isNotEmpty) ...[
          Text(widget.labelText, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 4),
        ],
        Row(
          children: [
            // Year
            SizedBox(
              width: 70,
              child: TextField(
                controller: _yearController,
                decoration: const InputDecoration(
                  hintText: '年',
                  contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(4),
                ],
                onChanged: (_) => _handleInputChanged(),
                enabled: !widget.isYearUnknown,
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: Text('/'),
            ),
            // MonthDay
            Expanded(
              child: TextField(
                controller: _monthDayController,
                decoration: InputDecoration(
                  hintText: '月日 (例: 0113)',
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  isDense: true,
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.calendar_today, size: 18),
                    onPressed: widget.isDayUnknown ? null : _showCalendar,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ),
                keyboardType: TextInputType.text,
                onChanged: (value) {
                  // Allow MMDD or M/D
                  if (value.length == 4 && !value.contains('/')) {
                    _monthDayController.text = '${value.substring(0, 2)}/${value.substring(2, 4)}';
                    _monthDayController.selection = TextSelection.fromPosition(
                      TextPosition(offset: _monthDayController.text.length),
                    );
                  }
                  _handleInputChanged();
                },
                enabled: !widget.isDayUnknown,
              ),
            ),
          ],
        ),
        if (widget.onYearUnknownChanged != null || widget.onDayUnknownChanged != null)
          Row(
            children: [
              if (widget.onYearUnknownChanged != null) ...[
                SizedBox(
                  height: 32,
                  width: 32,
                  child: Checkbox(
                    value: widget.isYearUnknown,
                    onChanged: (value) => widget.onYearUnknownChanged!(value ?? false),
                  ),
                ),
                const Text('年不明', style: TextStyle(fontSize: 12)),
                const SizedBox(width: 16),
              ],
              if (widget.onDayUnknownChanged != null) ...[
                SizedBox(
                  height: 32,
                  width: 32,
                  child: Checkbox(
                    value: widget.isDayUnknown,
                    onChanged: (value) {
                      final isChecked = value ?? false;
                      widget.onDayUnknownChanged!(isChecked);
                      if (isChecked) {
                        _monthDayController.text = '01/01';
                      } else {
                        _monthDayController.clear();
                      }
                      _handleInputChanged();
                    },
                  ),
                ),
                const Text('月日不明', style: TextStyle(fontSize: 12)),
              ],
            ],
          ),
      ],
    );
  }
}
