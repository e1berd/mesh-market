enum FolderStatus { missing, conflict, unshared, syncing, synced }

FolderStatus computeFolderStatus({
  required bool exists,
  required bool scanning,
  required bool hasConflicts,
  required bool shared,
}) {
  if (!exists) return .missing;
  if (hasConflicts) return .conflict;
  if (!shared) return .unshared;
  if (scanning) return .syncing;
  return .synced;
}

int folderStatusPriority(FolderStatus status) => switch (status) {
  FolderStatus.missing => 0,
  FolderStatus.conflict => 1,
  FolderStatus.unshared => 2,
  FolderStatus.syncing => 3,
  FolderStatus.synced => 4,
};
