import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_styles.dart';
import '../../data/indian_festivals.dart';
import '../providers/cycle_prediction_provider.dart';

/// Card widget displaying AI prediction with confidence indicator
class PredictionConfidenceCard extends ConsumerWidget {
  const PredictionConfidenceCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prediction = ref.watch(currentPredictionProvider);
    final message = ref.watch(predictionMessageProvider);
    final daysUntil = ref.watch(daysUntilPredictedPeriodProvider);
    final dateRange = ref.watch(predictionDateRangeProvider);
    final festivalConflict = ref.watch(predictedFestivalConflictProvider);
    final festivalTip = ref.watch(festivalConflictTipProvider);

    // Don't show if no prediction available
    if (prediction == null) {
      return _NoPredictionCard();
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: AppStyles.glassmorphism(
        color: AppColors.primary,
        opacity: 0.1,
        borderRadius: 20,
        blurRadius: 10,
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with AI icon
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.auto_awesome,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'AI Prediction',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                    letterSpacing: 0.5,
                  ),
                ),
                const Spacer(),
                // Confidence badge
                _ConfidenceBadge(confidence: prediction.confidencePercent),
              ],
            ),

            const SizedBox(height: 16),

            // Predicted date range
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Icon(
                  Icons.calendar_today_rounded,
                  color: Colors.grey[600],
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  'Next Period:',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  dateRange ?? 'Calculating...',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Days until
            if (daysUntil != null && daysUntil > 0) ...[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getDaysColor(daysUntil).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _getDaysText(daysUntil),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: _getDaysColor(daysUntil),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Confidence progress bar
            _ConfidenceProgressBar(confidence: prediction.confidencePercent),

            const SizedBox(height: 8),

            // Message
            Text(
              message,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[500],
                fontStyle: FontStyle.italic,
              ),
            ),

            // Festival conflict warning
            if (festivalConflict != null) ...[
              const SizedBox(height: 16),
              _FestivalConflictBanner(
                festival: festivalConflict,
                tip: festivalTip,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getDaysColor(int days) {
    if (days <= 3) return Colors.red;
    if (days <= 7) return Colors.orange;
    return Colors.green;
  }

  String _getDaysText(int days) {
    if (days == 1) return 'Tomorrow';
    if (days <= 7) return 'In $days days';
    return 'In ${days ~/ 7} week${days >= 14 ? "s" : ""}';
  }
}

/// Badge showing confidence percentage
class _ConfidenceBadge extends StatelessWidget {
  final int confidence;

  const _ConfidenceBadge({required this.confidence});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _getConfidenceColor().withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getConfidenceColor().withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getConfidenceIcon(),
            size: 14,
            color: _getConfidenceColor(),
          ),
          const SizedBox(width: 4),
          Text(
            '$confidence%',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: _getConfidenceColor(),
            ),
          ),
        ],
      ),
    );
  }

  Color _getConfidenceColor() {
    if (confidence >= 80) return Colors.green;
    if (confidence >= 60) return Colors.orange;
    if (confidence >= 40) return Colors.amber;
    return Colors.red;
  }

  IconData _getConfidenceIcon() {
    if (confidence >= 80) return Icons.verified;
    if (confidence >= 60) return Icons.check_circle_outline;
    if (confidence >= 40) return Icons.info_outline;
    return Icons.warning_amber;
  }
}

/// Progress bar for confidence visualization
class _ConfidenceProgressBar extends StatelessWidget {
  final int confidence;

  const _ConfidenceProgressBar({required this.confidence});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Confidence',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[600],
              ),
            ),
            Text(
              '$confidence%',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: confidence / 100,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(_getProgressColor()),
            minHeight: 6,
          ),
        ),
      ],
    );
  }

  Color _getProgressColor() {
    if (confidence >= 80) return Colors.green;
    if (confidence >= 60) return Colors.orange;
    if (confidence >= 40) return Colors.amber;
    return Colors.red;
  }
}

/// Card shown when no prediction is available
class _NoPredictionCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.grey[300]!,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.timeline,
            color: Colors.grey[400],
            size: 32,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Start Tracking',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Log your periods to get AI predictions',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Banner showing festival conflict warning with cycle-aware tip
class _FestivalConflictBanner extends StatelessWidget {
  final IndianFestival festival;
  final String? tip;

  const _FestivalConflictBanner({
    required this.festival,
    this.tip,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.warning.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.info_outline,
                color: AppColors.warning,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                festival.emoji,
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  festival.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.warning,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          if (tip != null) ...[
            const SizedBox(height: 8),
            Text(
              tip!,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[700],
                height: 1.4,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}
