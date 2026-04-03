import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../shared/models/proposal_history_entry.dart';
import '../../../../main.dart';

// Events
abstract class DashboardEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadDashboard extends DashboardEvent {}

class DeleteProposal extends DashboardEvent {
  final String id;
  DeleteProposal(this.id);
  @override
  List<Object?> get props => [id];
}

// States
abstract class DashboardState extends Equatable {
  @override
  List<Object?> get props => [];
}

class DashboardLoading extends DashboardState {}

class DashboardLoaded extends DashboardState {
  final List<ProposalHistoryEntry> proposals;
  final int activeCount;
  final int completedCount;

  DashboardLoaded({
    required this.proposals,
    required this.activeCount,
    required this.completedCount,
  });

  @override
  List<Object?> get props => [proposals, activeCount, completedCount];
}

class DashboardError extends DashboardState {
  final String message;
  DashboardError(this.message);
  @override
  List<Object?> get props => [message];
}

// BLoC
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc() : super(DashboardLoading()) {
    on<LoadDashboard>(_onLoad);
    on<DeleteProposal>(_onDelete);
  }

  Future<void> _onLoad(LoadDashboard event, Emitter<DashboardState> emit) async {
    emit(DashboardLoading());
    try {
      final proposals = localStorage.getAll();
      emit(DashboardLoaded(
        proposals: proposals,
        activeCount: proposals.where((e) => e.status == ProposalStatus.processing).length,
        completedCount: proposals.where((e) => e.status == ProposalStatus.completed).length,
      ));
    } catch (e) {
      emit(DashboardError(e.toString()));
    }
  }

  Future<void> _onDelete(DeleteProposal event, Emitter<DashboardState> emit) async {
    await localStorage.delete(event.id);
    add(LoadDashboard());
  }
}
