class CameraEntity {
  final int? id;
  final String cameraId;
  final String name;
  final String series;
  final String colorTone;
  final String bodyImagePath;
  final String colorTonePreviewPath;
  final bool isPro;
  final bool isUnlocked;
  final int sortOrder;
  const CameraEntity({
    this.id,
    required this.cameraId,
    required this.name,
    required this.series,
    required this.colorTone,
    required this.bodyImagePath,
    required this.colorTonePreviewPath,
    required this.isPro,
    required this.isUnlocked,
    required this.sortOrder,
  });
  factory CameraEntity.fromMap(Map<String, dynamic> map) {
    return CameraEntity(
      id: map['id'] as int?,
      cameraId: map['camera_id'] as String,
      name: map['name'] as String,
      series: map['series'] as String,
      colorTone: map['color_tone'] as String,
      bodyImagePath: map['body_image_path'] as String,
      colorTonePreviewPath: map['color_tone_preview_path'] as String,
      isPro: map['is_pro'] == 1,
      isUnlocked: map['is_unlocked'] == 1,
      sortOrder: map['sort_order'] as int,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'camera_id': cameraId,
      'name': name,
      'series': series,
      'color_tone': colorTone,
      'body_image_path': bodyImagePath,
      'color_tone_preview_path': colorTonePreviewPath,
      'is_pro': isPro ? 1 : 0,
      'is_unlocked': isUnlocked ? 1 : 0,
      'sort_order': sortOrder,
    };
  }
}
class PaperEntity {
  final int? id;
  final String paperId;
  final String name;
  final String category;
  final String colorHex;
  final String frameImagePath;
  final String previewVerticalPath;
  final String previewCirclePath;
  final String previewSquarePath;
  final bool isPro;
  final bool isUnlocked;
  final int sortOrder;
  const PaperEntity({
    this.id,
    required this.paperId,
    required this.name,
    required this.category,
    required this.colorHex,
    required this.frameImagePath,
    required this.previewVerticalPath,
    required this.previewCirclePath,
    required this.previewSquarePath,
    required this.isPro,
    required this.isUnlocked,
    required this.sortOrder,
  });
  factory PaperEntity.fromMap(Map<String, dynamic> map) {
    return PaperEntity(
      id: map['id'] as int?,
      paperId: map['paper_id'] as String,
      name: map['name'] as String,
      category: map['category'] as String,
      colorHex: map['color_hex'] as String,
      frameImagePath: map['frame_image_path'] as String,
      previewVerticalPath: map['preview_vertical_path'] as String,
      previewCirclePath: map['preview_circle_path'] as String,
      previewSquarePath: map['preview_square_path'] as String,
      isPro: map['is_pro'] == 1,
      isUnlocked: map['is_unlocked'] == 1,
      sortOrder: map['sort_order'] as int,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'paper_id': paperId,
      'name': name,
      'category': category,
      'color_hex': colorHex,
      'frame_image_path': frameImagePath,
      'preview_vertical_path': previewVerticalPath,
      'preview_circle_path': previewCirclePath,
      'preview_square_path': previewSquarePath,
      'is_pro': isPro ? 1 : 0,
      'is_unlocked': isUnlocked ? 1 : 0,
      'sort_order': sortOrder,
    };
  }
}
class PhotoEntity {
  final int? id;
  final String photoId;
  final String imagePath;
  final String? previewImagePath;
  final String? cameraId;
  final String? paperId;
  final String lensRatio;
  final bool hasLightLeak;
  final String? backgroundType;
  final String? backgroundRatio;
  final String createdAt;
  const PhotoEntity({
    this.id,
    required this.photoId,
    required this.imagePath,
    this.previewImagePath,
    this.cameraId,
    this.paperId,
    required this.lensRatio,
    required this.hasLightLeak,
    this.backgroundType,
    this.backgroundRatio,
    required this.createdAt,
  });
  factory PhotoEntity.fromMap(Map<String, dynamic> map) {
    return PhotoEntity(
      id: map['id'] as int?,
      photoId: map['photo_id'] as String,
      imagePath: map['image_path'] as String,
      previewImagePath: map['preview_image_path'] as String?,
      cameraId: map['camera_id'] as String?,
      paperId: map['paper_id'] as String?,
      lensRatio: map['lens_ratio'] as String,
      hasLightLeak: map['has_light_leak'] == 1,
      backgroundType: map['background_type'] as String?,
      backgroundRatio: map['background_ratio'] as String?,
      createdAt: map['created_at'] as String,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'photo_id': photoId,
      'image_path': imagePath,
      'preview_image_path': previewImagePath,
      'camera_id': cameraId,
      'paper_id': paperId,
      'lens_ratio': lensRatio,
      'has_light_leak': hasLightLeak ? 1 : 0,
      'background_type': backgroundType,
      'background_ratio': backgroundRatio,
      'created_at': createdAt,
    };
  }
}
class CollageTemplateEntity {
  final int? id;
  final String templateId;
  final String name;
  final int gridCount;
  final String layoutDescription;
  final String thumbnailPath;
  final bool isPro;
  final int sortOrder;
  const CollageTemplateEntity({
    this.id,
    required this.templateId,
    required this.name,
    required this.gridCount,
    required this.layoutDescription,
    required this.thumbnailPath,
    required this.isPro,
    required this.sortOrder,
  });
  factory CollageTemplateEntity.fromMap(Map<String, dynamic> map) {
    return CollageTemplateEntity(
      id: map['id'] as int?,
      templateId: map['template_id'] as String,
      name: map['name'] as String,
      gridCount: map['grid_count'] as int,
      layoutDescription: map['layout_description'] as String,
      thumbnailPath: map['thumbnail_path'] as String,
      isPro: map['is_pro'] == 1,
      sortOrder: map['sort_order'] as int,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'template_id': templateId,
      'name': name,
      'grid_count': gridCount,
      'layout_description': layoutDescription,
      'thumbnail_path': thumbnailPath,
      'is_pro': isPro ? 1 : 0,
      'sort_order': sortOrder,
    };
  }
}
class UserPreferenceEntity {
  final int? id;
  final String key;
  final String value;
  final String updatedAt;
  const UserPreferenceEntity({
    this.id,
    required this.key,
    required this.value,
    required this.updatedAt,
  });
  factory UserPreferenceEntity.fromMap(Map<String, dynamic> map) {
    return UserPreferenceEntity(
      id: map['id'] as int?,
      key: map['key'] as String,
      value: map['value'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'key': key,
      'value': value,
      'updated_at': updatedAt,
    };
  }
}
