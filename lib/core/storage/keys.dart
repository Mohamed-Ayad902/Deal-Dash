enum StorageKey {
  isFirstAppRun,
  token,
}


extension StorageKeyExt on StorageKey {
  String get key {
    switch (this) {
      case StorageKey.isFirstAppRun:
        return 'isFirstAppRun';
      case StorageKey.token:
        return "token";
    }
  }
}