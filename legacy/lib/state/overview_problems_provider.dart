import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/models.dart';
import 'conflicts_provider.dart';
import 'folder_status.dart';
import 'folders_provider.dart';
import 'peers_provider.dart';

enum ProblemKind { missingAccess, unshared, conflict }

class FolderProblem {
  const FolderProblem({required this.folder, required this.kind});
  final FolderConfig folder;
  final ProblemKind kind;
}

final overviewProblemsProvider = FutureProvider<List<FolderProblem>>((
  ref,
) async {
  final folders = await ref.watch(foldersProvider.future);
  final peers = await ref.watch(pairedPeersProvider.future);
  final problems = <FolderProblem>[];
  for (final folder in folders) {
    final exists = await ref.watch(
      folderExistsProvider(folder.localPath).future,
    );
    final conflicts = await ref.watch(
      folderConflictsProvider(folder.id).future,
    );
    final shared = peers.any((peer) => folder.peerIds.contains(peer.deviceId));
    final status = computeFolderStatus(
      exists: exists,
      scanning: false,
      hasConflicts: conflicts.isNotEmpty,
      shared: shared,
    );
    final kind = _problemKindOf(status);
    if (kind != null) problems.add(FolderProblem(folder: folder, kind: kind));
  }
  problems.sort(
    (a, b) => folderStatusPriority(
      _statusOf(a.kind),
    ).compareTo(folderStatusPriority(_statusOf(b.kind))),
  );
  return problems;
});

ProblemKind? _problemKindOf(FolderStatus status) => switch (status) {
  FolderStatus.missing => .missingAccess,
  FolderStatus.conflict => .conflict,
  FolderStatus.unshared => .unshared,
  FolderStatus.syncing || FolderStatus.synced => null,
};

FolderStatus _statusOf(ProblemKind kind) => switch (kind) {
  ProblemKind.missingAccess => .missing,
  ProblemKind.conflict => .conflict,
  ProblemKind.unshared => .unshared,
};
