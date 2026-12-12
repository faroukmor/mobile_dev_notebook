import 'package:flutter/material.dart';
import 'package:smartnote/core/lang_scope.dart';

/// قائمة منسدلة لتصفية الملاحظات حسب التاريخ
class DateFilterDropdown extends StatelessWidget {
  final String selectedDateFilter;
  final ValueChanged<String> onChanged;

  const DateFilterDropdown({
    super.key,
    required this.selectedDateFilter,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100,
      child: DropdownButton<String>(
        isDense: true,
        alignment: Alignment.centerRight,
        value: selectedDateFilter,
        style: TextStyle(
          fontSize: 12,
          color: Theme.of(context).colorScheme.onPrimaryContainer,
        ),
        iconSize: 16,
        underline: const SizedBox(),
        items: [
          _buildItem(context, 'all', 'allDates'),
          _buildItem(context, 'today', 'today'),
          _buildItem(context, 'yesterday', 'yesterday'),
          _buildItem(context, '7_days', 'last7'),
          _buildItem(context, '30_days', 'last30'),
          _buildItem(context, '3_months', 'last3m'),
          _buildItem(context, '6_months', 'last6m'),
          _buildItem(context, '1_year', 'lastYear'),
          _buildItem(context, 'older', 'older'),
        ],
        onChanged: (value) {
          if (value != null) onChanged(value);
        },
      ),
    );
  }

  DropdownMenuItem<String> _buildItem(BuildContext context, String value, String translationKey) {
    return DropdownMenuItem(
      value: value,
      child: Text(t(context, translationKey), overflow: TextOverflow.ellipsis),
    );
  }
}