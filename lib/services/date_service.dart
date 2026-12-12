import 'package:flutter/material.dart';
import 'package:smartnote/models/note.dart';

/// خدمة تنسيق وتصفية التواريخ
class DateService {
  /// تنسيق التاريخ بصيغة: اليوم الشهر السنة (مثلاً: 12 ديسمبر 2026)
  static String formatNoteDate(DateTime date, {required String lang}) {
    final months = lang == 'ar'
        ? [
            'يناير',
            'فبراير',
            'مارس',
            'أبريل',
            'مايو',
            'يونيو',
            'يوليو',
            'أغسطس',
            'سبتمبر',
            'أكتوبر',
            'نوفمبر',
            'ديسمبر'
          ]
        : [
            'January',
            'February',
            'March',
            'April',
            'May',
            'June',
            'July',
            'August',
            'September',
            'October',
            'November',
            'December'
          ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  /// تنسيق الوقت بصيغة: HH:mm
  static String formatNoteTime(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  /// تصفية الملاحظات حسب نطاق التاريخ المحدد
  static List<Note> filterNotesByDate({
    required List<Note> allNotes,
    required String selectedDateFilter,
    required String lang,
  }) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final yesterday = today.subtract(const Duration(days: 1));
    final sevenDaysAgo = today.subtract(const Duration(days: 6));
    final thirtyDaysAgo = today.subtract(const Duration(days: 29));

    final threeMonthsAgo = _subtractMonths(today, 3);
    final sixMonthsAgo = _subtractMonths(today, 6);
    final oneYearAgo = _subtractMonths(today, 12);

    return allNotes.where((note) {
      final createdAt = DateTime.parse(note.createdAt).toLocal();
      final noteDate = DateTime(createdAt.year, createdAt.month, createdAt.day);

      switch (selectedDateFilter) {
        case 'today':
          return noteDate.isAtSameMomentAs(today);
        case 'yesterday':
          return noteDate.isAtSameMomentAs(yesterday);
        case '7_days':
          return !noteDate.isBefore(sevenDaysAgo) && !noteDate.isAfter(today);
        case '30_days':
          return !noteDate.isBefore(thirtyDaysAgo) && !noteDate.isAfter(today);
        case '3_months':
          return !noteDate.isBefore(threeMonthsAgo) && !noteDate.isAfter(today);
        case '6_months':
          return !noteDate.isBefore(sixMonthsAgo) && !noteDate.isAfter(today);
        case '1_year':
          return !noteDate.isBefore(oneYearAgo) && !noteDate.isAfter(today);
        case 'older':
          return noteDate.isBefore(oneYearAgo);
        default:
          return true;
      }
    }).toList();
  }

  static DateTime _subtractMonths(DateTime date, int months) {
    final targetMonth = DateTime(date.year, date.month - months, 1);
    final lastDay = DateUtils.getDaysInMonth(targetMonth.year, targetMonth.month);
    final day = date.day > lastDay ? lastDay : date.day;
    return DateTime(targetMonth.year, targetMonth.month, day);
  }
}