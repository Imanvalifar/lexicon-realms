import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';

import '../domain/guide.dart';

typedef GuideOffer = ({GuideId id, Object owner});
typedef GuideRun = ({
  GuideId id,
  int step,
  int length,
  Object owner,
  bool replay,
});

class GuideState {
  const GuideState(
    this.records, {
    this.offer,
    this.run,
    this.writeError = false,
  });
  final Map<GuideId, GuideRecord> records;
  final GuideOffer? offer;
  final GuideRun? run;
  final bool writeError;
  GuideRecord record(GuideId id) => records[id] ?? unopened;
}

/// One instance for the active learner and world. Offers don't count as
/// progress. Interrupting a replay never resurrects a dismissed first visit.
class GuideCubit extends Cubit<GuideState> {
  GuideCubit(this.repository, this.scope)
    : super(GuideState(repository.read(scope))) {
    // Presence of an unopened entry means the invitation was already shown.
    // Keep it separate from starting, skipping or completing the lesson.
    _shown.addAll(
      state.records.keys.where(
        (id) => state.record(id).status == GuideStatus.notStarted,
      ),
    );
  }
  static String scopeFor(String? account, WorldMode world) {
    final user = account == null
        ? 'guest'
        : sha256.convert(utf8.encode(account)).toString();
    return '$user.${world.isAdult ? 'citadel' : 'kingdom'}';
  }

  final GuideRepository repository;
  final String scope;
  final _queue = <GuideOffer>[];
  final _shown = <GuideId>{};
  Timer? _timer;
  Future<void> _writes = Future.value();
  Future<void> get flushed => _writes;

  void _publish({
    GuideOffer? offer,
    GuideRun? run,
    Map<GuideId, GuideRecord>? records,
    bool? error,
  }) {
    if (isClosed) return;
    emit(
      GuideState(
        records ?? state.records,
        offer: offer,
        run: run,
        writeError: error ?? state.writeError,
      ),
    );
  }

  void offer(GuideId id, Object owner) {
    if (isClosed ||
        state.record(id).status.finished ||
        _shown.contains(id) ||
        _queue.any((q) => q.owner == owner)) {
      return;
    }
    _queue.add((id: id, owner: owner));
    _next();
  }

  void _next() {
    if (isClosed || state.run != null || state.offer != null) return;
    while (_queue.isNotEmpty) {
      final next = _queue.removeAt(0);
      if (state.record(next.id).status.finished || !_shown.add(next.id)) {
        continue;
      }
      if (state.records.containsKey(next.id)) {
        _publish(offer: next);
      } else {
        final records = {...state.records, next.id: unopened};
        _publish(offer: next, records: records);
        _write(() => repository.save(scope, records));
      }
      _timer = Timer(const Duration(seconds: 5), () => withdraw(next.owner));
      return;
    }
  }

  void withdraw(Object owner) {
    if (isClosed) return;
    _queue.removeWhere((q) => q.owner == owner);
    if (state.offer?.owner != owner) return;
    _timer?.cancel();
    _publish();
    _next();
  }

  bool begin(GuideId id, Object owner, int length, {bool restart = false}) {
    if (isClosed || state.run != null || length < 1) return false;
    _timer?.cancel();
    _queue.clear();
    _shown.add(id);
    final old = state.record(id);
    final step = !restart && old.status == GuideStatus.inProgress
        ? old.step.clamp(0, length - 1)
        : 0;
    final run = (
      id: id,
      step: step,
      length: length,
      owner: owner,
      replay: old.status.finished,
    );
    _move(run);
    return true;
  }

  void _move(GuideRun run) {
    if (run.replay) {
      _publish(run: run);
      return;
    }
    _record(run, GuideStatus.inProgress);
  }

  void step(Object owner, int delta) {
    final r = state.run;
    if (r == null || r.owner != owner || delta.abs() != 1) return;
    final index = r.step + delta;
    if (index < 0 || index >= r.length) return;
    _move((
      id: r.id,
      owner: owner,
      step: index,
      length: r.length,
      replay: r.replay,
    ));
  }

  void end(Object owner, {bool skip = false, bool interrupted = false}) {
    final r = state.run;
    if (isClosed || r == null || r.owner != owner) return;
    if (interrupted || (skip && r.replay)) {
      _publish();
    } else {
      _record(r, skip ? GuideStatus.skipped : GuideStatus.completed);
    }
    _next();
  }

  void _record(GuideRun r, GuideStatus status) {
    final records = {...state.records, r.id: (step: r.step, status: status)};
    _publish(records: records, run: status.finished ? null : r);
    _write(() => repository.save(scope, records));
  }

  void _write(Future<void> Function() action) {
    _writes = _writes.then((_) async {
      var error = false;
      try {
        await action();
      } catch (_) {
        error = true;
      }
      if (!isClosed && state.writeError != error) {
        _publish(offer: state.offer, run: state.run, error: error);
      }
    });
  }

  void reset() {
    if (state.run != null || isClosed) return;
    _timer?.cancel();
    _queue.clear();
    _shown.clear();
    _publish(records: {});
    _write(() => repository.reset(scope));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    _queue.clear();
    return super.close();
  }
}
