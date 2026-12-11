import 'package:localsend_app/provider/persistence_provider.dart';
import 'package:refena_flutter/refena_flutter.dart';

const maxSendHistoryEntries = 500;

final sendHistoryProvider = ReduxProvider<SendHistoryService, List<Map<String, dynamic>>>((ref) {
  return SendHistoryService(ref.read(persistenceProvider));
});

class SendHistoryService extends ReduxNotifier<List<Map<String, dynamic>>> {
  final PersistenceService _persistence;
  SendHistoryService(this._persistence);

  @override
  List<Map<String, dynamic>> init() => _persistence.getSendHistory();
}

class AddSendHistoryAction extends AsyncReduxAction<SendHistoryService, List<Map<String, dynamic>>> {
  final Map<String, dynamic> entry;
  AddSendHistoryAction(this.entry);

  @override
  Future<List<Map<String, dynamic>>> reduce() async {
    // Replace by session id to avoid duplicate entries when a failed file is retried.
    final updated = [
      entry,
      ...state.where((e) => e['sessionId'] != entry['sessionId']),
    ].take(maxSendHistoryEntries).toList();
    await notifier._persistence.setSendHistory(updated);
    return updated;
  }
}

class ClearSendHistoryAction extends AsyncReduxAction<SendHistoryService, List<Map<String, dynamic>>> {
  @override
  Future<List<Map<String, dynamic>>> reduce() async {
    await notifier._persistence.setSendHistory([]);
    return [];
  }
}
