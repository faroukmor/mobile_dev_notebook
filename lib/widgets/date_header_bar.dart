import 'package:flutter/material.dart';
import 'package:smartnote/services/date_service.dart';
import 'package:smartnote/widgets/date_filter_dropdown.dart';

/// شريط تاريخ اليوم + قائمة تصفية التاريخ
class DateHeaderBar extends StatelessWidget {
  final String lang;
  final String selectedDateFilter;
  final ValueChanged<String> onChanged;

  const DateHeaderBar({
    super.key,
    required this.lang,
    required this.selectedDateFilter,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.date_range, size: 18),
              const SizedBox(width: 6),
              Text(
                DateService.formatNoteDate(DateTime.now(), lang: lang),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ],
          ),
          const Spacer(),
          DateFilterDropdown(
            selectedDateFilter: selectedDateFilter,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
