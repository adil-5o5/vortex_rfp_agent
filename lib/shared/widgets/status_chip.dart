import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/models/proposal_history_entry.dart';

class StatusChip extends StatelessWidget {
  final ProposalStatus status;

  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: _bgColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _bgColor.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, size: 12, color: _bgColor),
          const SizedBox(width: 4),
          Text(
            _label,
            style: TextStyle(
              color: _bgColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Color get _bgColor {
    switch (status) {
      case ProposalStatus.completed:
        return AppColors.success;
      case ProposalStatus.processing:
        return AppColors.warning;
      case ProposalStatus.failed:
        return AppColors.error;
    }
  }

  IconData get _icon {
    switch (status) {
      case ProposalStatus.completed:
        return Icons.check_circle_outline;
      case ProposalStatus.processing:
        return Icons.hourglass_top_rounded;
      case ProposalStatus.failed:
        return Icons.error_outline;
    }
  }

  String get _label {
    switch (status) {
      case ProposalStatus.completed:
        return 'Completed';
      case ProposalStatus.processing:
        return 'Processing';
      case ProposalStatus.failed:
        return 'Failed';
    }
  }
}
