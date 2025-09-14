import 'package:deal_dash/core/storage/storage.dart';

abstract class IStorageKeyValueFile {
  IStorageKeyValue get storageKV;
  Future<void> clearStorageFile();
  Future<bool> deleteStorageFile();
}
