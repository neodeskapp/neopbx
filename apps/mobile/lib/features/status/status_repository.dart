import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/widgets/avatar.dart';

/// A status the person can set, as the server names it.
@immutable
class StatusChoice {
  const StatusChoice({required this.id, required this.kind});

  /// The server's word: "available", "away", "dnd" (forwarding.md).
  final String id;
  final PresenceKind kind;
}

/// The person's status. The screens workstream connects it to the server's
/// statuses (`GET /api/me/status`); until then [FakeStatusRepository].
abstract interface class StatusRepository {
  Future<List<StatusChoice>> choices();
  Future<String> current();
  Future<void> set(String id);
}

class FakeStatusRepository implements StatusRepository {
  FakeStatusRepository([this._current = 'available']);

  String _current;

  static const all = [
    StatusChoice(id: 'available', kind: PresenceKind.available),
    StatusChoice(id: 'away', kind: PresenceKind.away),
    StatusChoice(id: 'dnd', kind: PresenceKind.doNotDisturb),
  ];

  @override
  Future<List<StatusChoice>> choices() async => all;

  @override
  Future<String> current() async => _current;

  @override
  Future<void> set(String id) async => _current = id;
}

final statusRepositoryProvider = Provider<StatusRepository>((ref) => FakeStatusRepository());

/// The person's status and its choices.
final myStatusProvider = AsyncNotifierProvider<MyStatusController, (String, List<StatusChoice>)>(
  MyStatusController.new,
);

class MyStatusController extends AsyncNotifier<(String, List<StatusChoice>)> {
  @override
  Future<(String, List<StatusChoice>)> build() async {
    final repo = ref.watch(statusRepositoryProvider);
    return (await repo.current(), await repo.choices());
  }

  Future<void> set(String id) async {
    final now = await future;
    state = AsyncData((id, now.$2));
    await ref.read(statusRepositoryProvider).set(id);
  }
}
