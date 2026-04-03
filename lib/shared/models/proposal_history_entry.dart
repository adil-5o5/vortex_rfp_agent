import 'package:equatable/equatable.dart';

enum ProposalStatus { processing, completed, failed }

class ProposalHistoryEntry extends Equatable {
  final String id;
  final String filename;
  final String outputFile;
  final DateTime createdAt;
  final ProposalStatus status;

  const ProposalHistoryEntry({
    required this.id,
    required this.filename,
    required this.outputFile,
    required this.createdAt,
    required this.status,
  });

  ProposalHistoryEntry copyWith({
    String? id,
    String? filename,
    String? outputFile,
    DateTime? createdAt,
    ProposalStatus? status,
  }) =>
      ProposalHistoryEntry(
        id: id ?? this.id,
        filename: filename ?? this.filename,
        outputFile: outputFile ?? this.outputFile,
        createdAt: createdAt ?? this.createdAt,
        status: status ?? this.status,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'filename': filename,
        'outputFile': outputFile,
        'createdAt': createdAt.toIso8601String(),
        'status': status.name,
      };

  factory ProposalHistoryEntry.fromJson(Map<String, dynamic> json) =>
      ProposalHistoryEntry(
        id: json['id'],
        filename: json['filename'],
        outputFile: json['outputFile'],
        createdAt: DateTime.parse(json['createdAt']),
        status: ProposalStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => ProposalStatus.processing,
        ),
      );

  @override
  List<Object?> get props => [id, filename, outputFile, createdAt, status];
}
