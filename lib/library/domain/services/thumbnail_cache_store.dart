/// The library's thumbnails on disk, as something to measure and clear.
/// They are only a cache: cleared thumbnails are made again when needed.
abstract class ThumbnailCacheStore {
  /// Bytes used by the stored thumbnails (0 if there are none), or null if
  /// they couldn't be read.
  Future<int?> sizeInBytes();

  /// Deletes every stored thumbnail. Returns false if any had to be left.
  Future<bool> clear();
}
