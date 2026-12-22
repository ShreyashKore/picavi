/// Which folders the library watches and hides, and how its sidebar looks.
abstract class LibrarySettingsRepository {
  Future<List<String>> watchedFolders();

  Future<void> setWatchedFolders(List<String> folders);

  Future<Set<String>> hiddenFolders();

  Future<void> setHiddenFolders(Set<String> folders);

  /// Folders collapsed in the sidebar; all others are expanded.
  Future<Set<String>> collapsedFolders();

  Future<void> setCollapsedFolders(Set<String> folders);

  /// The sidebar's width, or null for the default.
  Future<double?> sidebarWidth();

  Future<void> setSidebarWidth(double? width);

  /// Where imported photos go, or null for the default (Pictures).
  Future<String?> importDestination();

  Future<void> setImportDestination(String folder);
}
