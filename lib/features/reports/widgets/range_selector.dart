import 'package:flutter/material.dart';

import '../models/report_stats.dart';

class RangeSelector extends StatelessWidget {
  const RangeSelector({
    required this.selectedRange,
    required this.onChanged,
    super.key,
  });

  final ReportRange selectedRange;
  final ValueChanged<ReportRange> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<ReportRange>(
      segments: ReportRange.values.map((range) {
        return ButtonSegment<ReportRange>(
          value: range,
          label: Text(range.label),
        );
      }).toList(),
      selected: {selectedRange},
      onSelectionChanged: (selection) => onChanged(selection.first),
    );
  }
}
