/// Port for exporting and atomically restoring the local app archive.
abstract interface class BackupRepository {
  Future<String> exportBackup({DateTime? exportedAt});

  Future<void> restoreBackup(String contents);
}

/// Creates a versioned JSON archive of all local data.
class ExportBackup {
  const ExportBackup(this._repository);

  final BackupRepository _repository;

  Future<String> call({DateTime? exportedAt}) =>
      _repository.exportBackup(exportedAt: exportedAt);
}

/// Validates and restores a previously exported archive.
class RestoreBackup {
  const RestoreBackup(this._repository);

  final BackupRepository _repository;

  Future<void> call(String contents) => _repository.restoreBackup(contents);
}
