import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/database/app_database.dart';
import '../repositories/settings_repository.dart';
import '../services/notification_service.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(ref.watch(appDatabaseProvider));
});

final userSettingsProvider = StreamProvider<UserSetting>((ref) {
  return ref.watch(settingsRepositoryProvider).watchSettings();
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});
