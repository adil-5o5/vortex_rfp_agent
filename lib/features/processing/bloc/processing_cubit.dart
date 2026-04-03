import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../main.dart';
import '../../../../shared/models/proposal_history_entry.dart';

// States
enum AgentStepStatus { pending, inProgress, completed }

class AgentStep {
  final String title;
  final String subtitle;
  final IconType iconType;
  final AgentStepStatus status;

  const AgentStep({
    required this.title,
    required this.subtitle,
    required this.iconType,
    this.status = AgentStepStatus.pending,
  });

  AgentStep copyWith({AgentStepStatus? status}) => AgentStep(
        title: title,
        subtitle: subtitle,
        iconType: iconType,
        status: status ?? this.status,
      );
}

enum IconType { sales, tech, pricing, pdf }

abstract class ProcessingState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ProcessingInProgress extends ProcessingState {
  final List<AgentStep> steps;
  final double overallProgress;
  final String? elapsedText;

  ProcessingInProgress({
    required this.steps,
    required this.overallProgress,
    this.elapsedText,
  });

  @override
  List<Object?> get props => [steps, overallProgress, elapsedText];
}

class ProcessingComplete extends ProcessingState {
  final String outputFile;
  ProcessingComplete(this.outputFile);
  @override
  List<Object?> get props => [outputFile];
}

class ProcessingFailed extends ProcessingState {
  final String message;
  ProcessingFailed(this.message);
  @override
  List<Object?> get props => [message];
}

// Cubit
class ProcessingCubit extends Cubit<ProcessingState> {
  final String filename;
  final String outputFile;
  Timer? _pollTimer;
  Timer? _stepTimer;
  final Stopwatch _stopwatch = Stopwatch();
  int _currentStep = 0;

  static const _defaultSteps = [
    AgentStep(
      title: 'Sales Analysis',
      subtitle: 'Extracting client info & requirements via RAG',
      iconType: IconType.sales,
    ),
    AgentStep(
      title: 'Technical Mapping',
      subtitle: 'Mapping requirements to services & compliance',
      iconType: IconType.tech,
    ),
    AgentStep(
      title: 'Pricing Estimation',
      subtitle: 'Calculating cost scenarios & ROI',
      iconType: IconType.pricing,
    ),
    AgentStep(
      title: 'PDF Generation',
      subtitle: 'Building branded proposal document',
      iconType: IconType.pdf,
    ),
  ];

  ProcessingCubit({required this.filename, required this.outputFile})
      : super(ProcessingInProgress(
          steps: _defaultSteps,
          overallProgress: 0.0,
        ));

  void startPolling() {
    _stopwatch.start();

    // Simulate step progression
    _stepTimer = Timer.periodic(const Duration(seconds: 8), (timer) {
      if (_currentStep < _defaultSteps.length) {
        _currentStep++;
        _emitProgress();
      }
    });

    // Poll backend for actual file
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (timer) async {
      try {
        final ready = await apiClient.isProposalReady(outputFile);
        if (ready) {
          _cleanup();
          // Update local history
          final entries = localStorage.getAll();
          for (final entry in entries) {
            if (entry.outputFile == outputFile) {
              await localStorage.update(
                entry.copyWith(status: ProposalStatus.completed),
              );
              break;
            }
          }
          emit(ProcessingComplete(outputFile));
        }
      } catch (e) {
        // Timeout after 5 minutes
        if (_stopwatch.elapsed.inMinutes >= 5) {
          _cleanup();
          _markFailed();
          emit(ProcessingFailed('Generation timed out. Please try again.'));
        }
      }
    });
  }

  void _emitProgress() {
    final steps = List<AgentStep>.generate(_defaultSteps.length, (i) {
      if (i < _currentStep) {
        return _defaultSteps[i].copyWith(status: AgentStepStatus.completed);
      } else if (i == _currentStep) {
        return _defaultSteps[i].copyWith(status: AgentStepStatus.inProgress);
      }
      return _defaultSteps[i];
    });

    final progress = _currentStep / _defaultSteps.length;
    final elapsed = _stopwatch.elapsed;
    final minutes = elapsed.inMinutes;
    final seconds = elapsed.inSeconds % 60;
    final elapsedText = '${minutes}m ${seconds}s';

    emit(ProcessingInProgress(
      steps: steps,
      overallProgress: progress.clamp(0.0, 0.95),
      elapsedText: elapsedText,
    ));
  }

  void retry() {
    _currentStep = 0;
    _stopwatch.reset();
    emit(ProcessingInProgress(
      steps: _defaultSteps,
      overallProgress: 0.0,
    ));
    startPolling();
  }

  void _markFailed() {
    final entries = localStorage.getAll();
    for (final entry in entries) {
      if (entry.outputFile == outputFile) {
        localStorage.update(
          entry.copyWith(status: ProposalStatus.failed),
        );
        break;
      }
    }
  }

  void _cleanup() {
    _pollTimer?.cancel();
    _stepTimer?.cancel();
    _stopwatch.stop();
  }

  @override
  Future<void> close() {
    _cleanup();
    return super.close();
  }
}
