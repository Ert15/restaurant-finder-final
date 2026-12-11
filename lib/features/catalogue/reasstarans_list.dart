import 'package:flutter/foundation.dart';
import 'package:restaurant_finder/core/json_fields.dart';
import 'package:restaurant_finder/features/catalogue/reasstarans_image.dart';

@immutable
class ReasstaransList {
  const ReasstaransList({
    required this.id,
    this.name,
    this.images = const [],
    this.detal,
    this.address,
  });

  final String id;
  final String? name;
  final List<ReasstaransImage> images;
  final String? detal; // "description" in the JSON
  final String? address;

  String? get imageurl {
    for (final image in images) {
      final path = image.path;
      if (path != null && path.isNotEmpty) return path;
    }
    return null;
  }

  factory ReasstaransList.fromJson(Map<String, dynamic> json) {
    final rawImages = optionalField<List<dynamic>>(json, 'images') ?? const [];
    return ReasstaransList(
      id: requiredField<Object>(json, 'id').toString(),
      name: optionalField<String>(json, 'name') ?? 'Неизвестное название',
      images: [
        for (final item in rawImages)
          ReasstaransImage.fromJson(asJsonMap(item, 'image')),
      ],
      detal: optionalField<String>(json, 'description') ?? 'Нет описания',
      address: optionalField<String>(json, 'address') ?? 'Неизвестный адрес',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'images': images.map((image) => image.toJson()).toList(),
    'description': detal,
    'address': address,
  };

  ReasstaransList copyWith({
    String? id,
    String? name,
    List<ReasstaransImage>? images,
    String? detal,
    String? address,
  }) => ReasstaransList(
    id: id ?? this.id,
    name: name ?? this.name,
    images: images ?? this.images,
    detal: detal ?? this.detal,
    address: address ?? this.address,
  );
}
