import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'db_leaky_snap_entity.dart';
class LeakySnapDatabase extends GetxService {
  static Database? _database;
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }
  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'leaky_snap.db');
    return await openDatabase(
      path,
      version: 4,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE camera ADD COLUMN color_tone_preview_path TEXT NOT NULL DEFAULT ""',
      );
      final cameras = _getDefaultCameras();
      for (final camera in cameras) {
        await db.update(
          'camera',
          {'color_tone_preview_path': camera.colorTonePreviewPath},
          where: 'camera_id = ?',
          whereArgs: [camera.cameraId],
        );
      }
    }
    if (oldVersion < 3) {
      await db.execute(
        'ALTER TABLE photo ADD COLUMN preview_image_path TEXT',
      );
    }
    if (oldVersion < 4) {
      final templates = _getDefaultCollageTemplates();
      for (final template in templates) {
        await db.update(
          'collage_template',
          {
            'layout_description': template.layoutDescription,
            'is_pro': template.isPro ? 1 : 0,
          },
          where: 'template_id = ?',
          whereArgs: [template.templateId],
        );
      }
    }
  }
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE camera (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        camera_id TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        series TEXT NOT NULL,
        color_tone TEXT NOT NULL,
        body_image_path TEXT NOT NULL,
        color_tone_preview_path TEXT NOT NULL,
        is_pro INTEGER NOT NULL DEFAULT 0,
        is_unlocked INTEGER NOT NULL DEFAULT 0,
        sort_order INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE paper (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        paper_id TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        color_hex TEXT NOT NULL,
        frame_image_path TEXT NOT NULL,
        preview_vertical_path TEXT NOT NULL,
        preview_circle_path TEXT NOT NULL,
        preview_square_path TEXT NOT NULL,
        is_pro INTEGER NOT NULL DEFAULT 0,
        is_unlocked INTEGER NOT NULL DEFAULT 0,
        sort_order INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE photo (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        photo_id TEXT NOT NULL UNIQUE,
        image_path TEXT NOT NULL,
        preview_image_path TEXT,
        camera_id TEXT,
        paper_id TEXT,
        lens_ratio TEXT NOT NULL,
        has_light_leak INTEGER NOT NULL DEFAULT 0,
        background_type TEXT,
        background_ratio TEXT,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE collage_template (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        template_id TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        grid_count INTEGER NOT NULL,
        layout_description TEXT NOT NULL,
        thumbnail_path TEXT NOT NULL,
        is_pro INTEGER NOT NULL DEFAULT 0,
        sort_order INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE user_preference (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        key TEXT NOT NULL UNIQUE,
        value TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_camera_series ON camera(series)');
    await db.execute('CREATE INDEX idx_camera_unlocked ON camera(is_unlocked)');
    await db.execute('CREATE INDEX idx_paper_category ON paper(category)');
    await db.execute('CREATE INDEX idx_paper_unlocked ON paper(is_unlocked)');
    await db.execute(
      'CREATE INDEX idx_photo_created_at ON photo(created_at DESC)',
    );
    await db.execute(
      'CREATE INDEX idx_user_preference_key ON user_preference(key)',
    );
  }
  Future<List<CameraEntity>> getCameras() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'camera',
        orderBy: 'sort_order ASC, id ASC',
      );
      return maps.map((map) => CameraEntity.fromMap(map)).toList();
    } catch (e) {
      return [];
    }
  }
  Future<List<CameraEntity>> getCamerasBySeries(String series) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'camera',
        where: 'series = ?',
        whereArgs: [series],
        orderBy: 'sort_order ASC, id ASC',
      );
      return maps.map((map) => CameraEntity.fromMap(map)).toList();
    } catch (e) {
      return [];
    }
  }
  Future<CameraEntity?> getCameraById(String cameraId) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'camera',
        where: 'camera_id = ?',
        whereArgs: [cameraId],
        limit: 1,
      );
      if (maps.isEmpty) return null;
      return CameraEntity.fromMap(maps.first);
    } catch (e) {
      return null;
    }
  }
  Future<int> insertCamera(CameraEntity camera) async {
    try {
      final db = await database;
      return await db.insert('camera', camera.toMap());
    } catch (e) {
      return -1;
    }
  }
  Future<int> updateCamera(CameraEntity camera) async {
    try {
      final db = await database;
      return await db.update(
        'camera',
        camera.toMap(),
        where: 'camera_id = ?',
        whereArgs: [camera.cameraId],
      );
    } catch (e) {
      return -1;
    }
  }
  Future<int> unlockCamera(String cameraId) async {
    try {
      final db = await database;
      return await db.update(
        'camera',
        {'is_unlocked': 1},
        where: 'camera_id = ?',
        whereArgs: [cameraId],
      );
    } catch (e) {
      return -1;
    }
  }
  Future<List<PaperEntity>> getPapers() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'paper',
        orderBy: 'sort_order ASC, id ASC',
      );
      return maps.map((map) => PaperEntity.fromMap(map)).toList();
    } catch (e) {
      return [];
    }
  }
  Future<List<PaperEntity>> getPapersByCategory(String category) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'paper',
        where: 'category = ?',
        whereArgs: [category],
        orderBy: 'sort_order ASC, id ASC',
      );
      return maps.map((map) => PaperEntity.fromMap(map)).toList();
    } catch (e) {
      return [];
    }
  }
  Future<PaperEntity?> getPaperById(String paperId) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'paper',
        where: 'paper_id = ?',
        whereArgs: [paperId],
        limit: 1,
      );
      if (maps.isEmpty) return null;
      return PaperEntity.fromMap(maps.first);
    } catch (e) {
      return null;
    }
  }
  Future<int> insertPaper(PaperEntity paper) async {
    try {
      final db = await database;
      return await db.insert('paper', paper.toMap());
    } catch (e) {
      return -1;
    }
  }
  Future<int> updatePaper(PaperEntity paper) async {
    try {
      final db = await database;
      return await db.update(
        'paper',
        paper.toMap(),
        where: 'paper_id = ?',
        whereArgs: [paper.paperId],
      );
    } catch (e) {
      return -1;
    }
  }
  Future<int> unlockPaper(String paperId) async {
    try {
      final db = await database;
      return await db.update(
        'paper',
        {'is_unlocked': 1},
        where: 'paper_id = ?',
        whereArgs: [paperId],
      );
    } catch (e) {
      return -1;
    }
  }
  Future<List<PhotoEntity>> getPhotos() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'photo',
        orderBy: 'created_at DESC, id DESC',
      );
      return maps.map((map) => PhotoEntity.fromMap(map)).toList();
    } catch (e) {
      return [];
    }
  }
  Future<PhotoEntity?> getPhotoById(String photoId) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'photo',
        where: 'photo_id = ?',
        whereArgs: [photoId],
        limit: 1,
      );
      if (maps.isEmpty) return null;
      return PhotoEntity.fromMap(maps.first);
    } catch (e) {
      return null;
    }
  }
  Future<int> insertPhoto(PhotoEntity photo) async {
    try {
      final db = await database;
      return await db.insert('photo', photo.toMap());
    } catch (e) {
      return -1;
    }
  }
  Future<int> updatePhoto(PhotoEntity photo) async {
    try {
      final db = await database;
      return await db.update(
        'photo',
        photo.toMap(),
        where: 'photo_id = ?',
        whereArgs: [photo.photoId],
      );
    } catch (e) {
      return -1;
    }
  }
  Future<int> deletePhoto(String photoId) async {
    try {
      final db = await database;
      return await db.delete(
        'photo',
        where: 'photo_id = ?',
        whereArgs: [photoId],
      );
    } catch (e) {
      return -1;
    }
  }
  Future<int> deletePhotos(List<String> photoIds) async {
    try {
      final db = await database;
      final batch = db.batch();
      for (final photoId in photoIds) {
        batch.delete('photo', where: 'photo_id = ?', whereArgs: [photoId]);
      }
      final results = await batch.commit();
      return results.length;
    } catch (e) {
      return -1;
    }
  }
  Future<List<CollageTemplateEntity>> getCollageTemplates() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'collage_template',
        orderBy: 'sort_order ASC, id ASC',
      );
      return maps.map((map) => CollageTemplateEntity.fromMap(map)).toList();
    } catch (e) {
      return [];
    }
  }
  Future<CollageTemplateEntity?> getCollageTemplateById(
    String templateId,
  ) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'collage_template',
        where: 'template_id = ?',
        whereArgs: [templateId],
        limit: 1,
      );
      if (maps.isEmpty) return null;
      return CollageTemplateEntity.fromMap(maps.first);
    } catch (e) {
      return null;
    }
  }
  Future<int> insertCollageTemplate(CollageTemplateEntity template) async {
    try {
      final db = await database;
      return await db.insert('collage_template', template.toMap());
    } catch (e) {
      return -1;
    }
  }
  Future<String?> getUserPreference(String key) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'user_preference',
        where: 'key = ?',
        whereArgs: [key],
        limit: 1,
      );
      if (maps.isEmpty) return null;
      return maps.first['value'] as String;
    } catch (e) {
      return null;
    }
  }
  Future<int> setUserPreference(String key, String value) async {
    try {
      final db = await database;
      final now = DateTime.now().toIso8601String();
      final existing = await getUserPreference(key);
      if (existing != null) {
        return await db.update(
          'user_preference',
          {'value': value, 'updated_at': now},
          where: 'key = ?',
          whereArgs: [key],
        );
      } else {
        return await db.insert('user_preference', {
          'key': key,
          'value': value,
          'updated_at': now,
        });
      }
    } catch (e) {
      return -1;
    }
  }
  Future<bool> isOnboardingCompleted() async {
    final value = await getUserPreference('onboarding_completed');
    return value == 'true';
  }
  Future<void> setOnboardingCompleted(bool completed) async {
    await setUserPreference('onboarding_completed', completed.toString());
  }
  Future<String?> getCurrentCameraId() async {
    return await getUserPreference('current_camera_id');
  }
  Future<void> setCurrentCameraId(String cameraId) async {
    await setUserPreference('current_camera_id', cameraId);
  }
  Future<String?> getCurrentPaperId() async {
    return await getUserPreference('current_paper_id');
  }
  Future<void> setCurrentPaperId(String paperId) async {
    await setUserPreference('current_paper_id', paperId);
  }
  Future<bool> isFlashEnabled() async {
    final value = await getUserPreference('flash_enabled');
    return value == 'true';
  }
  Future<void> setFlashEnabled(bool enabled) async {
    await setUserPreference('flash_enabled', enabled.toString());
  }
  Future<bool> isTimerEnabled() async {
    final value = await getUserPreference('timer_enabled');
    return value == 'true';
  }
  Future<void> setTimerEnabled(bool enabled) async {
    await setUserPreference('timer_enabled', enabled.toString());
  }
  Future<String> getCurrentLensRatio() async {
    final value = await getUserPreference('current_lens_ratio');
    return value ?? 'mini';
  }
  Future<void> setCurrentLensRatio(String ratio) async {
    await setUserPreference('current_lens_ratio', ratio);
  }
  Future<bool> isProUser() async {
    final value = await getUserPreference('is_pro_user');
    return value == 'true';
  }
  Future<void> setProUser(bool isPro) async {
    await setUserPreference('is_pro_user', isPro.toString());
  }
  Future<bool> shouldShowPaperSwitchTip() async {
    final value = await getUserPreference('show_paper_switch_tip');
    return value != 'false';
  }
  Future<void> setPaperSwitchTipShown() async {
    await setUserPreference('show_paper_switch_tip', 'false');
  }
  Future<bool> shouldShowFirstPhotoTip() async {
    final value = await getUserPreference('show_first_photo_tip');
    return value != 'false';
  }
  Future<void> setFirstPhotoTipShown() async {
    await setUserPreference('show_first_photo_tip', 'false');
  }
  Future<int> unlockCameras(List<String> cameraIds) async {
    try {
      final db = await database;
      final batch = db.batch();
      for (final cameraId in cameraIds) {
        batch.update(
          'camera',
          {'is_unlocked': 1},
          where: 'camera_id = ?',
          whereArgs: [cameraId],
        );
      }
      final results = await batch.commit();
      return results.length;
    } catch (e) {
      return -1;
    }
  }
  Future<int> unlockPapers(List<String> paperIds) async {
    try {
      final db = await database;
      final batch = db.batch();
      for (final paperId in paperIds) {
        batch.update(
          'paper',
          {'is_unlocked': 1},
          where: 'paper_id = ?',
          whereArgs: [paperId],
        );
      }
      final results = await batch.commit();
      return results.length;
    } catch (e) {
      return -1;
    }
  }
  Future<List<String>> getCameraSeries() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.rawQuery(
        'SELECT DISTINCT series FROM camera ORDER BY sort_order ASC',
      );
      return maps.map((map) => map['series'] as String).toList();
    } catch (e) {
      return [];
    }
  }
  Future<List<String>> getPaperCategories() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.rawQuery(
        'SELECT DISTINCT category FROM paper ORDER BY sort_order ASC',
      );
      return maps.map((map) => map['category'] as String).toList();
    } catch (e) {
      return [];
    }
  }
  Future<int> getPhotoCount() async {
    try {
      final db = await database;
      final result = await db.rawQuery('SELECT COUNT(*) as count FROM photo');
      return Sqflite.firstIntValue(result) ?? 0;
    } catch (e) {
      return 0;
    }
  }
  Future<List<PhotoEntity>> getPhotosPaginated({
    required int offset,
    required int limit,
  }) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'photo',
        orderBy: 'created_at DESC, id DESC',
        limit: limit,
        offset: offset,
      );
      return maps.map((map) => PhotoEntity.fromMap(map)).toList();
    } catch (e) {
      return [];
    }
  }
  Future<List<PhotoEntity>> getPhotosByDateRange({
    required String startDate,
    required String endDate,
  }) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'photo',
        where: 'created_at >= ? AND created_at <= ?',
        whereArgs: [startDate, endDate],
        orderBy: 'created_at DESC, id DESC',
      );
      return maps.map((map) => PhotoEntity.fromMap(map)).toList();
    } catch (e) {
      return [];
    }
  }
  Future<List<PhotoEntity>> getPhotosByCamera(String cameraId) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'photo',
        where: 'camera_id = ?',
        whereArgs: [cameraId],
        orderBy: 'created_at DESC, id DESC',
      );
      return maps.map((map) => PhotoEntity.fromMap(map)).toList();
    } catch (e) {
      return [];
    }
  }
  Future<List<PhotoEntity>> getPhotosByPaper(String paperId) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'photo',
        where: 'paper_id = ?',
        whereArgs: [paperId],
        orderBy: 'created_at DESC, id DESC',
      );
      return maps.map((map) => PhotoEntity.fromMap(map)).toList();
    } catch (e) {
      return [];
    }
  }
  Future<List<CameraEntity>> getUnlockedCameras() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'camera',
        where: 'is_unlocked = ?',
        whereArgs: [1],
        orderBy: 'sort_order ASC, id ASC',
      );
      return maps.map((map) => CameraEntity.fromMap(map)).toList();
    } catch (e) {
      return [];
    }
  }
  Future<List<PaperEntity>> getUnlockedPapers() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'paper',
        where: 'is_unlocked = ?',
        whereArgs: [1],
        orderBy: 'sort_order ASC, id ASC',
      );
      return maps.map((map) => PaperEntity.fromMap(map)).toList();
    } catch (e) {
      return [];
    }
  }
  Future<void> initializeDefaultData() async {
    try {
      final db = await database;
      final cameraCount = Sqflite.firstIntValue(
        await db.rawQuery('SELECT COUNT(*) FROM camera'),
      );
      if (cameraCount != null && cameraCount > 0) {
        return;
      }
      final cameras = _getDefaultCameras();
      final batch = db.batch();
      for (final camera in cameras) {
        batch.insert('camera', camera.toMap());
      }
      final papers = _getDefaultPapers();
      for (final paper in papers) {
        batch.insert('paper', paper.toMap());
      }
      final templates = _getDefaultCollageTemplates();
      for (final template in templates) {
        batch.insert('collage_template', template.toMap());
      }
      await batch.commit();
    } catch (e) {
    }
  }
  List<CameraEntity> _getDefaultCameras() {
    return [
      const CameraEntity(
        cameraId: 'c1',
        name: 'C1',
        series: 'C Series',
        colorTone: 'Cold/Low Saturation',
        bodyImagePath: 'assets/images/cameras/c1.jpg',
        colorTonePreviewPath: 'assets/images/leaks/leak_01.png',
        isPro: false,
        isUnlocked: true,
        sortOrder: 1,
      ),
      const CameraEntity(
        cameraId: 'c2',
        name: 'C2',
        series: 'C Series',
        colorTone: 'Fresh/Natural',
        bodyImagePath: 'assets/images/cameras/c2.jpg',
        colorTonePreviewPath: 'assets/images/leaks/leak_02.png',
        isPro: false,
        isUnlocked: true,
        sortOrder: 2,
      ),
      const CameraEntity(
        cameraId: 'c3',
        name: 'C3',
        series: 'C Series',
        colorTone: 'Warm/Vintage',
        bodyImagePath: 'assets/images/cameras/c3.jpg',
        colorTonePreviewPath: 'assets/images/leaks/leak_03.png',
        isPro: false,
        isUnlocked: true,
        sortOrder: 3,
      ),
      const CameraEntity(
        cameraId: 'c4',
        name: 'C4',
        series: 'C Series',
        colorTone: 'Bright/Vivid',
        bodyImagePath: 'assets/images/cameras/c4.jpg',
        colorTonePreviewPath: 'assets/images/leaks/leak_01.png',
        isPro: false,
        isUnlocked: true,
        sortOrder: 4,
      ),
      const CameraEntity(
        cameraId: 'lc1',
        name: 'LC1',
        series: 'LC Series',
        colorTone: 'High Contrast',
        bodyImagePath: 'assets/images/cameras/lc1.jpg',
        colorTonePreviewPath: 'assets/images/leaks/leak_04.png',
        isPro: true,
        isUnlocked: false,
        sortOrder: 11,
      ),
      const CameraEntity(
        cameraId: 'lc2',
        name: 'LC2',
        series: 'LC Series',
        colorTone: 'Soft/Dreamy',
        bodyImagePath: 'assets/images/cameras/lc2.jpg',
        colorTonePreviewPath: 'assets/images/leaks/leak_05.png',
        isPro: true,
        isUnlocked: false,
        sortOrder: 12,
      ),
      const CameraEntity(
        cameraId: 'se1',
        name: 'SE1',
        series: 'SE Series',
        colorTone: 'Retro/Film',
        bodyImagePath: 'assets/images/cameras/se1.jpg',
        colorTonePreviewPath: 'assets/images/leaks/leak_06.png',
        isPro: true,
        isUnlocked: false,
        sortOrder: 21,
      ),
      const CameraEntity(
        cameraId: 'se2',
        name: 'SE2',
        series: 'SE Series',
        colorTone: 'Vintage/Faded',
        bodyImagePath: 'assets/images/cameras/se2.jpg',
        colorTonePreviewPath: 'assets/images/leaks/leak_01_副本2.png',
        isPro: true,
        isUnlocked: false,
        sortOrder: 22,
      ),
      const CameraEntity(
        cameraId: 'fp1',
        name: 'FP1',
        series: 'FP Series',
        colorTone: 'Vibrant/Saturated',
        bodyImagePath: 'assets/images/cameras/fp1.jpg',
        colorTonePreviewPath: 'assets/images/leaks/leak_01_副本2.png',
        isPro: true,
        isUnlocked: false,
        sortOrder: 31,
      ),
      const CameraEntity(
        cameraId: 'fp2',
        name: 'FP2',
        series: 'FP Series',
        colorTone: 'Rich/Deep',
        bodyImagePath: 'assets/images/cameras/fp2.jpg',
        colorTonePreviewPath: 'assets/images/leaks/leak_02_副本2.png',
        isPro: true,
        isUnlocked: false,
        sortOrder: 32,
      ),
      const CameraEntity(
        cameraId: 'bw1',
        name: 'BW1',
        series: 'BW Series',
        colorTone: 'Classic B&W',
        bodyImagePath: 'assets/images/cameras/bw1.jpg',
        colorTonePreviewPath: 'assets/images/leaks/leak_02_副本2.png',
        isPro: true,
        isUnlocked: false,
        sortOrder: 41,
      ),
      const CameraEntity(
        cameraId: 'bw2',
        name: 'BW2',
        series: 'BW Series',
        colorTone: 'High Contrast B&W',
        bodyImagePath: 'assets/images/cameras/bw2.jpg',
        colorTonePreviewPath: 'assets/images/leaks/leak_01.png',
        isPro: true,
        isUnlocked: false,
        sortOrder: 42,
      ),
    ];
  }
  List<PaperEntity> _getDefaultPapers() {
    return [
      const PaperEntity(
        paperId: 'basic_red',
        name: 'Red',
        category: 'Basic',
        colorHex: '#FF0000',
        frameImagePath: '',
        previewVerticalPath:
            'assets/images/frames/preview/basic_red_vertical.png',
        previewCirclePath: 'assets/images/frames/preview/basic_red_circle.png',
        previewSquarePath: 'assets/images/frames/preview/basic_red_square.png',
        isPro: false,
        isUnlocked: true,
        sortOrder: 1,
      ),
      const PaperEntity(
        paperId: 'basic_rose',
        name: 'Rose',
        category: 'Basic',
        colorHex: '#FF69B4',
        frameImagePath: '',
        previewVerticalPath:
            'assets/images/frames/preview/basic_rose_vertical.png',
        previewCirclePath: 'assets/images/frames/preview/basic_rose_circle.png',
        previewSquarePath: 'assets/images/frames/preview/basic_rose_square.png',
        isPro: false,
        isUnlocked: true,
        sortOrder: 2,
      ),
      const PaperEntity(
        paperId: 'basic_pink',
        name: 'Pink',
        category: 'Basic',
        colorHex: '#FFC0CB',
        frameImagePath: '',
        previewVerticalPath:
            'assets/images/frames/preview/basic_pink_vertical.png',
        previewCirclePath: 'assets/images/frames/preview/basic_pink_circle.png',
        previewSquarePath: 'assets/images/frames/preview/basic_pink_square.png',
        isPro: false,
        isUnlocked: true,
        sortOrder: 3,
      ),
      const PaperEntity(
        paperId: 'basic_purple',
        name: 'Purple',
        category: 'Basic',
        colorHex: '#800080',
        frameImagePath: '',
        previewVerticalPath:
            'assets/images/frames/preview/basic_purple_vertical.png',
        previewCirclePath:
            'assets/images/frames/preview/basic_purple_circle.png',
        previewSquarePath:
            'assets/images/frames/preview/basic_purple_square.png',
        isPro: false,
        isUnlocked: true,
        sortOrder: 4,
      ),
      const PaperEntity(
        paperId: 'basic_blue',
        name: 'Blue',
        category: 'Basic',
        colorHex: '#0000FF',
        frameImagePath: '',
        previewVerticalPath:
            'assets/images/frames/preview/basic_blue_vertical.png',
        previewCirclePath: 'assets/images/frames/preview/basic_blue_circle.png',
        previewSquarePath: 'assets/images/frames/preview/basic_blue_square.png',
        isPro: false,
        isUnlocked: true,
        sortOrder: 5,
      ),
      const PaperEntity(
        paperId: 'basic_cyan',
        name: 'Cyan',
        category: 'Basic',
        colorHex: '#00FFFF',
        frameImagePath: '',
        previewVerticalPath:
            'assets/images/frames/preview/basic_cyan_vertical.png',
        previewCirclePath: 'assets/images/frames/preview/basic_cyan_circle.png',
        previewSquarePath: 'assets/images/frames/preview/basic_cyan_square.png',
        isPro: false,
        isUnlocked: true,
        sortOrder: 6,
      ),
      const PaperEntity(
        paperId: 'basic_green',
        name: 'Green',
        category: 'Basic',
        colorHex: '#00FF00',
        frameImagePath: '',
        previewVerticalPath:
            'assets/images/frames/preview/basic_green_vertical.png',
        previewCirclePath:
            'assets/images/frames/preview/basic_green_circle.png',
        previewSquarePath:
            'assets/images/frames/preview/basic_green_square.png',
        isPro: false,
        isUnlocked: true,
        sortOrder: 7,
      ),
      const PaperEntity(
        paperId: 'basic_yellow',
        name: 'Yellow',
        category: 'Basic',
        colorHex: '#FFFF00',
        frameImagePath: '',
        previewVerticalPath:
            'assets/images/frames/preview/basic_yellow_vertical.png',
        previewCirclePath:
            'assets/images/frames/preview/basic_yellow_circle.png',
        previewSquarePath:
            'assets/images/frames/preview/basic_yellow_square.png',
        isPro: false,
        isUnlocked: true,
        sortOrder: 8,
      ),
      const PaperEntity(
        paperId: 'basic_orange',
        name: 'Orange',
        category: 'Basic',
        colorHex: '#FFA500',
        frameImagePath: '',
        previewVerticalPath:
            'assets/images/frames/preview/basic_orange_vertical.png',
        previewCirclePath:
            'assets/images/frames/preview/basic_orange_circle.png',
        previewSquarePath:
            'assets/images/frames/preview/basic_orange_square.png',
        isPro: false,
        isUnlocked: true,
        sortOrder: 9,
      ),
      const PaperEntity(
        paperId: 'basic_brown',
        name: 'Brown',
        category: 'Basic',
        colorHex: '#A52A2A',
        frameImagePath: '',
        previewVerticalPath:
            'assets/images/frames/preview/basic_brown_vertical.png',
        previewCirclePath:
            'assets/images/frames/preview/basic_brown_circle.png',
        previewSquarePath:
            'assets/images/frames/preview/basic_brown_square.png',
        isPro: false,
        isUnlocked: true,
        sortOrder: 10,
      ),
      const PaperEntity(
        paperId: 'basic_white',
        name: 'White',
        category: 'Basic',
        colorHex: '#FFFFFF',
        frameImagePath: '',
        previewVerticalPath:
            'assets/images/frames/preview/basic_white_vertical.png',
        previewCirclePath:
            'assets/images/frames/preview/basic_white_circle.png',
        previewSquarePath:
            'assets/images/frames/preview/basic_white_square.png',
        isPro: false,
        isUnlocked: true,
        sortOrder: 11,
      ),
      const PaperEntity(
        paperId: 'basic_gray',
        name: 'Gray',
        category: 'Basic',
        colorHex: '#808080',
        frameImagePath: '',
        previewVerticalPath:
            'assets/images/frames/preview/basic_gray_vertical.png',
        previewCirclePath: 'assets/images/frames/preview/basic_gray_circle.png',
        previewSquarePath: 'assets/images/frames/preview/basic_gray_square.png',
        isPro: false,
        isUnlocked: true,
        sortOrder: 12,
      ),
      const PaperEntity(
        paperId: 'basic_black',
        name: 'Black',
        category: 'Basic',
        colorHex: '#000000',
        frameImagePath: '',
        previewVerticalPath:
            'assets/images/frames/preview/basic_black_vertical.png',
        previewCirclePath:
            'assets/images/frames/preview/basic_black_circle.png',
        previewSquarePath:
            'assets/images/frames/preview/basic_black_square.png',
        isPro: false,
        isUnlocked: true,
        sortOrder: 13,
      ),
      const PaperEntity(
        paperId: 'basic_beige',
        name: 'Beige',
        category: 'Basic',
        colorHex: '#F5F5DC',
        frameImagePath: '',
        previewVerticalPath:
            'assets/images/frames/preview/basic_beige_vertical.png',
        previewCirclePath:
            'assets/images/frames/preview/basic_beige_circle.png',
        previewSquarePath:
            'assets/images/frames/preview/basic_beige_square.png',
        isPro: false,
        isUnlocked: true,
        sortOrder: 14,
      ),
      const PaperEntity(
        paperId: 'festival_navratri',
        name: 'Navratri',
        category: 'Festival',
        colorHex: '#F5A962',
        frameImagePath: 'assets/images/papers/festival/navratri_durga.jpg',
        previewVerticalPath: 'assets/images/papers/festival/navratri_durga.jpg',
        previewCirclePath: 'assets/images/papers/festival/navratri_durga.jpg',
        previewSquarePath: 'assets/images/papers/festival/navratri_durga.jpg',
        isPro: false,
        isUnlocked: true,
        sortOrder: 101,
      ),
      const PaperEntity(
        paperId: 'festival_diwali_yellow',
        name: 'Diwali Gold',
        category: 'Festival',
        colorHex: '#FFC107',
        frameImagePath: 'assets/images/papers/festival/diwali_yellow.png',
        previewVerticalPath: 'assets/images/papers/festival/diwali_yellow.png',
        previewCirclePath: 'assets/images/papers/festival/diwali_yellow.png',
        previewSquarePath: 'assets/images/papers/festival/diwali_yellow.png',
        isPro: false,
        isUnlocked: true,
        sortOrder: 102,
      ),
      const PaperEntity(
        paperId: 'festival_diwali_red',
        name: 'Diwali Red',
        category: 'Festival',
        colorHex: '#A52A2A',
        frameImagePath: 'assets/images/papers/festival/diwali_red.png',
        previewVerticalPath: 'assets/images/papers/festival/diwali_red.png',
        previewCirclePath: 'assets/images/papers/festival/diwali_red.png',
        previewSquarePath: 'assets/images/papers/festival/diwali_red.png',
        isPro: false,
        isUnlocked: true,
        sortOrder: 103,
      ),
      const PaperEntity(
        paperId: 'festival_diwali_fireworks',
        name: 'Diwali Fireworks',
        category: 'Festival',
        colorHex: '#D35400',
        frameImagePath: 'assets/images/papers/festival/diwali_fireworks.jpg',
        previewVerticalPath:
            'assets/images/papers/festival/diwali_fireworks.jpg',
        previewCirclePath: 'assets/images/papers/festival/diwali_fireworks.jpg',
        previewSquarePath: 'assets/images/papers/festival/diwali_fireworks.jpg',
        isPro: false,
        isUnlocked: true,
        sortOrder: 104,
      ),
      const PaperEntity(
        paperId: 'birthday_celebration',
        name: 'Birthday Party',
        category: 'Birthday',
        colorHex: '#C9A88A',
        frameImagePath:
            'assets/images/papers/birthday/birthday_celebration.png',
        previewVerticalPath:
            'assets/images/papers/birthday/birthday_celebration.png',
        previewCirclePath:
            'assets/images/papers/birthday/birthday_celebration.png',
        previewSquarePath:
            'assets/images/papers/birthday/birthday_celebration.png',
        isPro: false,
        isUnlocked: true,
        sortOrder: 201,
      ),
      const PaperEntity(
        paperId: 'birthday_balloons',
        name: 'Birthday Balloons',
        category: 'Birthday',
        colorHex: '#87CEEB',
        frameImagePath: 'assets/images/papers/birthday/birthday_balloons.png',
        previewVerticalPath:
            'assets/images/papers/birthday/birthday_balloons.png',
        previewCirclePath:
            'assets/images/papers/birthday/birthday_balloons.png',
        previewSquarePath:
            'assets/images/papers/birthday/birthday_balloons.png',
        isPro: false,
        isUnlocked: true,
        sortOrder: 202,
      ),
      const PaperEntity(
        paperId: 'newyear_chinese',
        name: 'Chinese New Year',
        category: 'New Year',
        colorHex: '#DC143C',
        frameImagePath: 'assets/images/papers/new_year/chinese_new_year.jpg',
        previewVerticalPath:
            'assets/images/papers/new_year/chinese_new_year.jpg',
        previewCirclePath: 'assets/images/papers/new_year/chinese_new_year.jpg',
        previewSquarePath: 'assets/images/papers/new_year/chinese_new_year.jpg',
        isPro: false,
        isUnlocked: true,
        sortOrder: 301,
      ),
      const PaperEntity(
        paperId: 'newyear_lion_dance',
        name: 'Lion Dance',
        category: 'New Year',
        colorHex: '#FF6B6B',
        frameImagePath: 'assets/images/papers/new_year/lion_dance.jpg',
        previewVerticalPath: 'assets/images/papers/new_year/lion_dance.jpg',
        previewCirclePath: 'assets/images/papers/new_year/lion_dance.jpg',
        previewSquarePath: 'assets/images/papers/new_year/lion_dance.jpg',
        isPro: false,
        isUnlocked: true,
        sortOrder: 302,
      ),
      const PaperEntity(
        paperId: 'newyear_champagne_toast',
        name: 'Champagne Toast',
        category: 'New Year',
        colorHex: '#1A1A2E',
        frameImagePath: 'assets/images/papers/new_year/champagne_toast.png',
        previewVerticalPath:
            'assets/images/papers/new_year/champagne_toast.png',
        previewCirclePath: 'assets/images/papers/new_year/champagne_toast.png',
        previewSquarePath: 'assets/images/papers/new_year/champagne_toast.png',
        isPro: false,
        isUnlocked: true,
        sortOrder: 303,
      ),
      const PaperEntity(
        paperId: 'newyear_celebration',
        name: 'New Year Celebration',
        category: 'New Year',
        colorHex: '#2C3E50',
        frameImagePath:
            'assets/images/papers/new_year/celebration_champagne.jpg',
        previewVerticalPath:
            'assets/images/papers/new_year/celebration_champagne.jpg',
        previewCirclePath:
            'assets/images/papers/new_year/celebration_champagne.jpg',
        previewSquarePath:
            'assets/images/papers/new_year/celebration_champagne.jpg',
        isPro: false,
        isUnlocked: true,
        sortOrder: 304,
      ),
      const PaperEntity(
        paperId: 'christmas_santa',
        name: 'Santa Claus',
        category: 'Christmas',
        colorHex: '#C41E3A',
        frameImagePath: 'assets/images/papers/christmas/santa_claus.png',
        previewVerticalPath: 'assets/images/papers/christmas/santa_claus.png',
        previewCirclePath: 'assets/images/papers/christmas/santa_claus.png',
        previewSquarePath: 'assets/images/papers/christmas/santa_claus.png',
        isPro: false,
        isUnlocked: true,
        sortOrder: 401,
      ),
      const PaperEntity(
        paperId: 'party_carnival',
        name: 'Carnival',
        category: 'Party',
        colorHex: '#FF6F00',
        frameImagePath: 'assets/images/papers/party/carnival_celebration.png',
        previewVerticalPath:
            'assets/images/papers/party/carnival_celebration.png',
        previewCirclePath:
            'assets/images/papers/party/carnival_celebration.png',
        previewSquarePath:
            'assets/images/papers/party/carnival_celebration.png',
        isPro: false,
        isUnlocked: true,
        sortOrder: 501,
      ),
    ];
  }
  List<CollageTemplateEntity> _getDefaultCollageTemplates() {
    return [
      const CollageTemplateEntity(
        templateId: 'horizontal_2',
        name: '2-Grid Horizontal',
        gridCount: 2,
        layoutDescription: '1x2',
        thumbnailPath: 'assets/images/collage/horizontal_2.png',
        isPro: false,
        sortOrder: 1,
      ),
      const CollageTemplateEntity(
        templateId: 'vertical_2',
        name: '2-Grid Vertical',
        gridCount: 2,
        layoutDescription: '2x1',
        thumbnailPath: 'assets/images/collage/vertical_2.png',
        isPro: false,
        sortOrder: 2,
      ),
      const CollageTemplateEntity(
        templateId: 'grid_4',
        name: '4-Grid Square',
        gridCount: 4,
        layoutDescription: '2x2',
        thumbnailPath: 'assets/images/collage/grid_4.png',
        isPro: false,
        sortOrder: 3,
      ),
      const CollageTemplateEntity(
        templateId: 'vertical_3',
        name: '3-Grid Vertical',
        gridCount: 3,
        layoutDescription: '3x1',
        thumbnailPath: 'assets/images/collage/vertical_3.png',
        isPro: false,
        sortOrder: 4,
      ),
      const CollageTemplateEntity(
        templateId: 'grid_6',
        name: '6-Grid',
        gridCount: 6,
        layoutDescription: '2x3',
        thumbnailPath: 'assets/images/collage/grid_6.png',
        isPro: false,
        sortOrder: 5,
      ),
    ];
  }
}
