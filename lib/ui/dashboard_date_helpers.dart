import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

Future<DateTime?> pickUtcFromLocal(BuildContext context, DateTime initialLocal) async {
  final d = await showDatePicker(
    context: context,
    initialDate: initialLocal,
    firstDate: DateTime(2020),
    lastDate: DateTime(2100),
  );
  if (d == null || !context.mounted) return null;
  final t = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(initialLocal),
  );
  if (t == null) return null;
  final combined = DateTime(d.year, d.month, d.day, t.hour, t.minute);
  return combined.toUtc();
}

String formatLocalFromUtc(DateTime utc) =>
    DateFormat.yMMMd().add_jm().format(utc.toLocal());
