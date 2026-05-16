// lib/widgets/date_selector.dart

import 'package:flutter/material.dart';

class DateSelector extends StatelessWidget {
  final List<String> months;
  final String selectedMonth;
  final int selectedYear;
  final ValueChanged<String> onMonthChanged;
  final ValueChanged<int> onYearChanged;

  const DateSelector({
    super.key,
    required this.months,
    required this.selectedMonth,
    required this.selectedYear,
    required this.onMonthChanged,
    required this.onYearChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // ── Month Dropdown ──────────────────────────
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'MONTH',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                  color: Colors.white54,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border:
                  Border.all(color: Colors.white.withOpacity(0.15)),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selectedMonth,
                    isExpanded: true,
                    dropdownColor: const Color(0xFF1E2235),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    icon: const Icon(Icons.keyboard_arrow_down,
                        color: Colors.white54),
                    items: months
                        .map((m) => DropdownMenuItem(
                      value: m,
                      child: Text(m),
                    ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) onMonthChanged(v);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 12),

        // ── Year Stepper ───────────────────────────
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'YEAR',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                  color: Colors.white54,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border:
                  Border.all(color: Colors.white.withOpacity(0.15)),
                ),
                // Fix: constrain height and use tighter icon buttons
                height: 48,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // ── Minus button ──
                    SizedBox(
                      width: 36,
                      height: 48,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: const Icon(Icons.remove,
                            color: Colors.white70, size: 16),
                        onPressed: selectedYear > 2020
                            ? () => onYearChanged(selectedYear - 1)
                            : null,
                      ),
                    ),
                    // ── Year label ──
                    Text(
                      '$selectedYear',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    // ── Plus button ──
                    SizedBox(
                      width: 36,
                      height: 48,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: const Icon(Icons.add,
                            color: Colors.white70, size: 16),
                        onPressed: selectedYear < 2030
                            ? () => onYearChanged(selectedYear + 1)
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}