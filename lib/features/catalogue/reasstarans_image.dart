import 'package:flutter/foundation.dart';
import 'package:restaurant_finder/core/json_fields.dart';

/// The nested object {"path": "https://..."} inside "images" (R13).
@immutable
class ReasstaransImage {
  const ReasstaransImage({this.path});

  final String? path;

  factory ReasstaransImage.fromJson(Map<String, dynamic> json) =>
      ReasstaransImage(path: optionalField<String>(json, 'path'));

  Map<String, dynamic> toJson() => {'path': path};

  ReasstaransImage copyWith({String? path}) =>
      ReasstaransImage(path: path ?? this.path);
}
