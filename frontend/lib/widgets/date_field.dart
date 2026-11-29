import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

import '../utils/dates.dart';

/// A form field that opens a calendar instead of asking the user to type a
/// date, so the date is always valid and in the right format.
/// Optional fields show a clear button once a date is picked.
class DateField extends FormField<DateTime> {
  DateField({
    super.key,
    required String label,
    required DateTime? value,
    required DateTime firstDate,
    required DateTime lastDate,
    required ValueChanged<DateTime?> onChanged,
    bool clearable = false,
    super.validator,
  }) : super(
         initialValue: value,
         builder: (state) {
           Future<void> pick() async {
             final picked = await showDatePicker(
               context: state.context,
               initialDate:
                   state.value ?? _clamp(DateTime.now(), firstDate, lastDate),
               firstDate: firstDate,
               lastDate: lastDate,
             );
             if (picked == null) return;
             state.didChange(picked);
             onChanged(picked);
           }

           final current = state.value;
           return InkWell(
             onTap: pick,
             borderRadius: BorderRadius.circular(4),
             child: InputDecorator(
               decoration: InputDecoration(
                 labelText: label,
                 border: const OutlineInputBorder(),
                 errorText: state.errorText,
                 suffixIcon: clearable && current != null
                     ? IconButton(
                         tooltip: L10n.current.clearDate,
                         icon: const Icon(Icons.clear),
                         onPressed: () {
                           state.didChange(null);
                           onChanged(null);
                         },
                       )
                     : const Icon(Icons.calendar_today_outlined),
               ),
               isEmpty: current == null,
               child: Text(current == null ? '' : Dates.display(current)),
             ),
           );
         },
       );

  static DateTime _clamp(DateTime d, DateTime min, DateTime max) =>
      d.isBefore(min) ? min : (d.isAfter(max) ? max : d);
}
