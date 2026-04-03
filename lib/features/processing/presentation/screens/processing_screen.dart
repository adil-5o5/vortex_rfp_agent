import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../bloc/processing_cubit.dart';

class ProcessingScreen extends StatelessWidget {
  final String filename;
  final String outputFile;

  const ProcessingScreen({
    super.key,
    required this.filename,
    required this.outputFile,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProcessingCubit(
        filename: filename,
        outputFile: outputFile,
      )..startPolling(),
      child: const _ProcessingView(),
    );
  }
}

class _ProcessingView extends StatelessWidget {
  const _ProcessingView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Processing...'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/dashboard'),
        ),
      ),
      body: BlocConsumer<ProcessingCubit, ProcessingState>(
        listener: (context, state) {
          if (state is ProcessingComplete) {
            context.go('/result/${Uri.encodeComponent(state.outputFile)}');
          }
        },
        builder: (context, state) {
          if (state is ProcessingFailed) {
            return _FailedView(
              message: state.message,
              onRetry: () => context.read<ProcessingCubit>().retry(),
            );
          }

          if (state is ProcessingInProgress) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSpacing.lg),

                    // Overall progress bar
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Generating your proposal',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(color: AppColors.textPrimary),
                            ),
                            Text(
                              '${(state.overallProgress * 100).toInt()}%',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(color: AppColors.primary),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: state.overallProgress,
                            backgroundColor: AppColors.surfaceVariant,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.primary),
                            minHeight: 8,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSpacing.xxl),

                    // Agent Steps Timeline
                    Expanded(
                      child: ListView.builder(
                        itemCount: state.steps.length,
                        itemBuilder: (context, index) {
                          final step = state.steps[index];
                          final isLast = index == state.steps.length - 1;
                          return _AgentStepTile(
                            step: step,
                            isLast: isLast,
                          );
                        },
                      ),
                    ),

                    // Elapsed time
                    Center(
                      child: GlassCard(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Icon(Icons.timer_outlined,
                                size: 16, color: AppColors.textSecondary),
                            Text(
                              state.elapsedText ?? '0m 0s',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: AppColors.textSecondary),
                            ),
                            Text(
                              '— This usually takes 1–3 minutes',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xl),
                  ],
                ),
              ),
            );
          }

          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}

class _AgentStepTile extends StatelessWidget {
  final AgentStep step;
  final bool isLast;

  const _AgentStepTile({required this.step, this.isLast = false});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline connector
          Column(
            children: [
              _StatusIcon(status: step.status, iconType: step.iconType),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: step.status == AgentStepStatus.completed
                        ? AppColors.success.withValues(alpha: 0.4)
                        : AppColors.divider,
                  ),
                ),
            ],
          ),

          const SizedBox(width: AppSpacing.base),

          // Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xl),
              child: GlassCard(
                padding: const EdgeInsets.all(AppSpacing.base),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            step.title,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: step.status ==
                                          AgentStepStatus.pending
                                      ? AppColors.textMuted
                                      : AppColors.textPrimary,
                                ),
                          ),
                        ),
                        if (step.status == AgentStepStatus.inProgress)
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      step.subtitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusIcon extends StatelessWidget {
  final AgentStepStatus status;
  final IconType iconType;

  const _StatusIcon({required this.status, required this.iconType});

  @override
  Widget build(BuildContext context) {
    final Color color;
    final IconData icon;

    switch (status) {
      case AgentStepStatus.completed:
        color = AppColors.success;
        icon = Icons.check_circle_rounded;
        break;
      case AgentStepStatus.inProgress:
        color = AppColors.primary;
        icon = _iconForType;
        break;
      case AgentStepStatus.pending:
        color = AppColors.textMuted;
        icon = _iconForType;
        break;
    }

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        shape: BoxShape.circle,
        border: Border.all(
          color: color.withValues(alpha: 0.4),
          width: 1.5,
        ),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }

  IconData get _iconForType {
    switch (iconType) {
      case IconType.sales:
        return Icons.analytics_rounded;
      case IconType.tech:
        return Icons.engineering_rounded;
      case IconType.pricing:
        return Icons.attach_money_rounded;
      case IconType.pdf:
        return Icons.picture_as_pdf_rounded;
    }
  }
}

class _FailedView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _FailedView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child:
                  const Icon(Icons.error_outline, color: AppColors.error, size: 48),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              'Generation Failed',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.xxl),
            GradientButton(
              label: 'Retry',
              icon: Icons.refresh_rounded,
              onPressed: onRetry,
              width: 200,
            ),
          ],
        ),
      ),
    );
  }
}
