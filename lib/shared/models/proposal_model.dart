import 'package:equatable/equatable.dart';

class ProposalModel extends Equatable {
  final String client;
  final String summary;
  final List<RequirementModel> requirements;
  final List<TechnicalMappingModel> technicalMapping;
  final PricingModel? pricing;
  final List<SectionModel> sections;

  const ProposalModel({
    required this.client,
    required this.summary,
    required this.requirements,
    required this.technicalMapping,
    this.pricing,
    required this.sections,
  });

  factory ProposalModel.fromJson(Map<String, dynamic> json) => ProposalModel(
        client: json['client'] ?? 'Unknown Client',
        summary: json['summary'] ?? '',
        requirements: (json['requirements'] as List? ?? [])
            .map((e) => RequirementModel.fromJson(e))
            .toList(),
        technicalMapping: (json['technical_mapping'] as List? ?? [])
            .map((e) => TechnicalMappingModel.fromJson(e))
            .toList(),
        pricing: json['pricing'] != null
            ? PricingModel.fromJson(json['pricing'])
            : null,
        sections: (json['sections'] as List? ?? [])
            .map((e) => SectionModel.fromJson(e))
            .toList(),
      );

  @override
  List<Object?> get props =>
      [client, summary, requirements, technicalMapping, pricing, sections];
}

class RequirementModel extends Equatable {
  final String id;
  final String text;

  const RequirementModel({required this.id, required this.text});

  factory RequirementModel.fromJson(Map<String, dynamic> json) =>
      RequirementModel(
        id: json['id'] ?? '',
        text: json['text'] ?? '',
      );

  @override
  List<Object?> get props => [id, text];
}

class TechnicalMappingModel extends Equatable {
  final String requirementId;
  final List<String> services;
  final String approach;
  final int complianceScore;
  final String evidence;

  const TechnicalMappingModel({
    required this.requirementId,
    required this.services,
    required this.approach,
    required this.complianceScore,
    required this.evidence,
  });

  factory TechnicalMappingModel.fromJson(Map<String, dynamic> json) =>
      TechnicalMappingModel(
        requirementId: json['requirement_id'] ?? '',
        services: List<String>.from(json['services'] ?? []),
        approach: json['approach'] ?? '',
        complianceScore: json['compliance_score'] ?? 0,
        evidence: json['evidence'] ?? '',
      );

  @override
  List<Object?> get props =>
      [requirementId, services, approach, complianceScore, evidence];
}

class PricingModel extends Equatable {
  final List<LineItemModel> lineItems;
  final int totalHours;
  final double baseline;
  final double competitive;
  final double premium;
  final double ratePerHour;

  const PricingModel({
    required this.lineItems,
    required this.totalHours,
    required this.baseline,
    required this.competitive,
    required this.premium,
    required this.ratePerHour,
  });

  factory PricingModel.fromJson(Map<String, dynamic> json) {
    final scenarios = json['scenarios'] as Map<String, dynamic>? ?? {};
    return PricingModel(
      lineItems: (json['line_items'] as List? ?? [])
          .map((e) => LineItemModel.fromJson(e))
          .toList(),
      totalHours: json['total_hours'] ?? 0,
      baseline: (scenarios['baseline'] ?? 0).toDouble(),
      competitive: (scenarios['competitive'] ?? 0).toDouble(),
      premium: (scenarios['premium'] ?? 0).toDouble(),
      ratePerHour: (json['rate_per_hour'] ?? 0).toDouble(),
    );
  }

  @override
  List<Object?> get props =>
      [lineItems, totalHours, baseline, competitive, premium, ratePerHour];
}

class LineItemModel extends Equatable {
  final String requirementId;
  final int hours;
  final double cost;
  final String notes;

  const LineItemModel({
    required this.requirementId,
    required this.hours,
    required this.cost,
    required this.notes,
  });

  factory LineItemModel.fromJson(Map<String, dynamic> json) => LineItemModel(
        requirementId: json['requirement_id'] ?? '',
        hours: json['hours'] ?? 0,
        cost: (json['cost'] ?? 0).toDouble(),
        notes: json['notes'] ?? '',
      );

  @override
  List<Object?> get props => [requirementId, hours, cost, notes];
}

class SectionModel extends Equatable {
  final String title;
  final String content;

  const SectionModel({required this.title, required this.content});

  factory SectionModel.fromJson(Map<String, dynamic> json) => SectionModel(
        title: json['title'] ?? '',
        content: json['content'] ?? '',
      );

  @override
  List<Object?> get props => [title, content];
}
