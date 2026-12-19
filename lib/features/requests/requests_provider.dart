import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../auth/auth_provider.dart';
import 'request_model.dart';

final sentRequestsProvider = StreamProvider<List<RequestModel>>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) return const Stream.empty();
  return ref.watch(firestoreServiceProvider).sentRequests(uid).map(
        (list) => list.map((m) => RequestModel.fromMap(m['id'], m)).toList(),
  );
});

final incomingRequestsProvider = StreamProvider<List<RequestModel>>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) return const Stream.empty();
  return ref.watch(firestoreServiceProvider).incomingRequests(uid).map(
        (list) => list.map((m) => RequestModel.fromMap(m['id'], m)).toList(),
  );
});

final pendingIncomingCountProvider = Provider<int>((ref) {
  final async = ref.watch(incomingRequestsProvider);
  return async.whenOrNull(
    data: (list) =>
    list.where((r) => r.status == RequestStatus.pending).length,
  ) ??
      0;
});

class RequestFormController extends StateNotifier<AsyncValue<void>> {
  RequestFormController(this._ref) : super(const AsyncData(null));
  final Ref _ref;

  Future<bool> submit({
    required String toUid,
    required String toName,
    required String bloodGroup,
    required int units,
    required String hospitalName,
    required String reason,
  }) async {
    state = const AsyncLoading();
    try {
      final user = _ref.read(authStateProvider).value;
      if (user == null) throw Exception('Please log in first');
      if (user.uid == toUid) {
        throw Exception('You cannot send a request to yourself');
      }

      await _ref.read(firestoreServiceProvider).createBloodRequest({
        'fromUid': user.uid,
        'fromName': user.displayName ?? 'Someone',
        'toUid': toUid,
        'toName': toName,
        'bloodGroup': bloodGroup,
        'units': units,
        'hospitalName': hospitalName,
        'reason': reason,
        'status': 'pending',
      });

      await _ref.read(firestoreServiceProvider).createNotification(toUid, {
        'title': 'New Blood Request',
        'body':
        '${user.displayName ?? 'Someone'} has requested $bloodGroup blood from you.',
        'type': 'request',
      });

      state = const AsyncData(null);
      return true;
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      return false;
    }
  }
}

final requestFormControllerProvider =
StateNotifierProvider<RequestFormController, AsyncValue<void>>(
        (ref) => RequestFormController(ref));

/// Only the person who received the request (toUid) can call this.
/// Firestore Rules enforce it.
class RequestRespondController extends StateNotifier<AsyncValue<void>> {
  RequestRespondController(this._ref) : super(const AsyncData(null));
  final Ref _ref;

  Future<bool> respond(String requestId, RequestStatus newStatus) async {
    state = const AsyncLoading();
    try {
      await _ref
          .read(firestoreServiceProvider)
          .updateRequestStatus(requestId, requestStatusToString(newStatus));
      if (newStatus == RequestStatus.completed) {
        final uid = _ref.read(authStateProvider).value?.uid;
        if (uid != null) {
          await _ref.read(firestoreServiceProvider).incrementMyLivesSaved(uid);
        }
      }
      state = const AsyncData(null);
      return true;
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      return false;
    }
  }
}

final requestRespondControllerProvider =
StateNotifierProvider<RequestRespondController, AsyncValue<void>>(
        (ref) => RequestRespondController(ref));

/// Only the sender can delete / withdraw their own request.
class RequestDeleteController extends StateNotifier<AsyncValue<void>> {
  RequestDeleteController(this._ref) : super(const AsyncData(null));
  final Ref _ref;

  Future<bool> delete(String requestId) async {
    state = const AsyncLoading();
    try {
      await _ref.read(firestoreServiceProvider).deleteRequest(requestId);
      state = const AsyncData(null);
      return true;
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      return false;
    }
  }
}

final requestDeleteControllerProvider =
StateNotifierProvider<RequestDeleteController, AsyncValue<void>>(
        (ref) => RequestDeleteController(ref));