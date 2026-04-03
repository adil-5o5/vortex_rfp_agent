import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../main.dart';
import '../../../../shared/models/proposal_history_entry.dart';
import 'package:uuid/uuid.dart';

// States
abstract class UploadState extends Equatable {
  @override
  List<Object?> get props => [];
}

class UploadInitial extends UploadState {}

class FileSelected extends UploadState {
  final String fileName;
  final int fileSize;
  final String filePath;

  FileSelected({
    required this.fileName,
    required this.fileSize,
    required this.filePath,
  });

  @override
  List<Object?> get props => [fileName, fileSize, filePath];
}

class Uploading extends UploadState {
  final double progress;
  final String fileName;
  Uploading({required this.progress, required this.fileName});
  @override
  List<Object?> get props => [progress, fileName];
}

class GenerateTriggered extends UploadState {
  final String outputFile;
  final String filename;
  final String historyId;
  GenerateTriggered({
    required this.outputFile,
    required this.filename,
    required this.historyId,
  });
  @override
  List<Object?> get props => [outputFile, filename, historyId];
}

class UploadError extends UploadState {
  final String message;
  UploadError(this.message);
  @override
  List<Object?> get props => [message];
}

// Cubit
class UploadCubit extends Cubit<UploadState> {
  UploadCubit() : super(UploadInitial());

  void pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );
      if (result != null && result.files.single.path != null) {
        final file = result.files.single;
        emit(FileSelected(
          fileName: file.name,
          fileSize: file.size,
          filePath: file.path!,
        ));
      }
    } catch (e) {
      emit(UploadError('Failed to pick file: $e'));
    }
  }

  void clearFile() {
    emit(UploadInitial());
  }

  Future<void> uploadAndGenerate(String filePath, String fileName) async {
    try {
      // Upload
      emit(Uploading(progress: 0.0, fileName: fileName));
      final serverFilename = await apiClient.uploadRfp(
        filePath,
        fileName,
        onProgress: (sent, total) {
          if (total > 0) {
            emit(Uploading(
              progress: sent / total,
              fileName: fileName,
            ));
          }
        },
      );

      // Generate
      emit(Uploading(progress: 1.0, fileName: fileName));
      final outputFile = await apiClient.generateProposal(serverFilename);

      // Save to local history
      final historyId = const Uuid().v4();
      await localStorage.add(ProposalHistoryEntry(
        id: historyId,
        filename: serverFilename,
        outputFile: outputFile,
        createdAt: DateTime.now(),
        status: ProposalStatus.processing,
      ));

      emit(GenerateTriggered(
        outputFile: outputFile,
        filename: serverFilename,
        historyId: historyId,
      ));
    } catch (e) {
      emit(UploadError(e.toString()));
    }
  }
}
