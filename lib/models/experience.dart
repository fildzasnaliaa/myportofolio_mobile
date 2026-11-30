import 'package:json_annotation/json_annotation.dart';

part 'experience.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Experience {
  const Experience({
    required this.title,
    required this.description,
    required this.category,
    required this.startedAt,
    this.thumbnail = '',
    this.endedAt,
    this.id,
    this.categoryDisplay = '',
    this.isOngoing = false,
    this.starCount = 0,
  });

  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;
  final String title;
  final String description;
  final String category;
  @JsonKey(includeToJson: false, defaultValue: '')
  final String categoryDisplay;
  @JsonKey(defaultValue: '')
  final String thumbnail;
  final DateTime startedAt;
  final DateTime? endedAt;
  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isOngoing;
  @JsonKey(includeToJson: false, defaultValue: 0)
  final int starCount;

  Map<String, dynamic> toJson() => _$ExperienceToJson(this);
}
