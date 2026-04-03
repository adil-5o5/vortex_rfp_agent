import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:open_file/open_file.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../../../main.dart';

class ResultScreen extends StatefulWidget {
  final String outputFile;

  const ResultScreen({super.key, required this.outputFile});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _isDownloading = false;
  String? _downloadedPath;
  bool _downloadComplete = false;

  Future<void> _downloadPdf() async {
    setState(() => _isDownloading = true);
    try {
      final dir = await getApplicationDocumentsDirectory();
      final savePath = '${dir.path}/${widget.outputFile}';
      await apiClient.downloadProposal(widget.outputFile, savePath);
      setState(() {
        _downloadedPath = savePath;
        _downloadComplete = true;
        _isDownloading = false;
      });
    } catch (e) {
      setState(() => _isDownloading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Download failed: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _openPdf() {
    if (_downloadedPath != null) {
      OpenFile.open(_downloadedPath!);
    }
  }

  void _sharePdf() {
    if (_downloadedPath != null) {
      Share.shareXFiles(
        [XFile(_downloadedPath!)],
        text: 'VORTEX Proposal — ${widget.outputFile}',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Proposal Ready'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/dashboard'),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: AppSpacing.xl),

              // Success Icon
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_rounded,
                    color: AppColors.success, size: 56),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Proposal Generated!',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Your AI-powered proposal is ready',
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(color: AppColors.textSecondary),
              ),

              const SizedBox(height: AppSpacing.xxl),

              // File Info Card
              GlassCard(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.picture_as_pdf_rounded,
                          color: AppColors.error, size: 28),
                    ),
                    const SizedBox(width: AppSpacing.base),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.outputFile,
                            style: Theme.of(context).textTheme.titleMedium,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Generated just now',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.base),

              // Proposal Sections Preview
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Proposal Contents',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _SectionItem(icon: Icons.summarize_rounded, title: 'Executive Summary'),
                    _SectionItem(icon: Icons.warning_amber_rounded, title: 'The Problem'),
                    _SectionItem(icon: Icons.lightbulb_rounded, title: 'Our Hi-Tech Solution'),
                    _SectionItem(icon: Icons.business_rounded, title: 'Who We Are'),
                    _SectionItem(icon: Icons.attach_money_rounded, title: 'Timeline & Pricing'),
                    _SectionItem(icon: Icons.trending_up_rounded, title: 'Return on Investment'),
                    _SectionItem(icon: Icons.gavel_rounded, title: 'Terms & Conditions'),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xxl),

              // Download button
              if (!_downloadComplete)
                GradientButton(
                  label: 'Download Proposal PDF',
                  icon: Icons.download_rounded,
                  isLoading: _isDownloading,
                  onPressed: _isDownloading ? null : _downloadPdf,
                ),

              if (_downloadComplete) ...[
                GradientButton(
                  label: 'Open PDF',
                  icon: Icons.open_in_new_rounded,
                  onPressed: _openPdf,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _sharePdf,
                        icon: const Icon(Icons.share_rounded, size: 18),
                        label: const Text('Share'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: BorderSide(color: AppColors.primary.withValues(alpha: 0.5)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => context.go('/upload'),
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text('New Proposal'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.secondary,
                          side: BorderSide(color: AppColors.secondary.withValues(alpha: 0.5)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionItem extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionItem({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.textSecondary),
            ),
          ),
          const Icon(Icons.check_circle_outline_rounded,
              size: 16, color: AppColors.success),
        ],
      ),
    );
  }
}
