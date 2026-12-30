import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/services/storage_service.dart';
import 'package:lexicon_realms/features/guides/data/local_guides.dart';
import 'package:lexicon_realms/features/guides/domain/guide.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const id = GuideId.journey;
  late SharedPreferences prefs;
  late LocalGuides repo;
  final guest = GuideCubit.scopeFor(null, WorldMode.adult);
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'player_profile_v1': 'wallet',
      'app_settings_v1': 'settings',
      'offline': 'library',
    });
    prefs = await SharedPreferences.getInstance();
    repo = LocalGuides(SharedPreferencesStorageService(prefs));
  });
  GuideCubit open([String? scope]) {
    final c = GuideCubit(repo, scope ?? guest);
    addTearDown(c.close);
    return c;
  }

  test('a first look persists once without starting or skipping', () async {
    final c = open()..offer(id, 1);
    expect(c.state.offer?.id, id);
    c.withdraw(1);
    await c.flushed;
    final restarted = open()..offer(id, 2);
    expect(restarted.state.offer, isNull);
    expect(restarted.state.record(id), unopened);
    expect(restarted.begin(id, 2, 2), isTrue);
    restarted.end(2, interrupted: true);
    await restarted.flushed;
    final resume = open()..offer(id, 3);
    expect(resume.state.offer?.id, id);
    expect(resume.state.record(id).status, GuideStatus.inProgress);
    resume.reset();
    await resume.flushed;
    expect((open()..offer(id, 4)).state.offer?.id, id);
  });
  test(
    'legacy profile, interruption, resume, back, skip and replay offline',
    () async {
      final c = open();
      expect(c.state.record(id), unopened);
      expect(c.begin(id, 1, 3), isTrue);
      c.step(1, 1);
      c.step(1, 1);
      c.step(1, -1);
      c.end(1, interrupted: true);
      await c.flushed;
      final restored = open();
      expect(restored.state.record(id), (
        status: GuideStatus.inProgress,
        step: 1,
      ));
      expect(restored.begin(id, 2, 3), isTrue);
      expect(restored.state.run?.step, 1);
      restored.end(2, skip: true);
      await restored.flushed;
      final retry = open()..offer(id, 3);
      expect(retry.state.offer, isNull);
      retry.begin(id, 3, 2);
      expect(retry.state.run?.step, 0);
      retry.end(3, interrupted: true);
      expect(retry.state.record(id).status, GuideStatus.skipped);
      retry.begin(id, 4, 2);
      retry.step(4, 1);
      retry.end(4);
      await retry.flushed;
      expect(open().state.record(id).status, GuideStatus.completed);
    },
  );
  test(
    'only one visible, withdrawn and stale callers cannot progress a lesson',
    () {
      final c = open()
        ..offer(id, 1)
        ..offer(GuideId.map, 2)
        ..offer(GuideId.stage, 3);
      expect(c.state.offer?.owner, 1);
      c.withdraw(2);
      c.withdraw(1);
      expect(c.state.offer?.owner, 3);
      c.withdraw(3);
      c.offer(id, 4);
      expect(c.state.offer, isNull);
      expect(c.state.record(id), unopened);
      c.begin(id, 5, 2);
      expect(c.begin(GuideId.map, 6, 2), isFalse);
      c.step(6, 1);
      c.end(6, skip: true);
      expect(c.state.run?.step, 0);
    },
  );
  test(
    'reset is scoped to one learner and world and cannot touch other data',
    () async {
      for (final scope in [
        guest,
        GuideCubit.scopeFor('a', WorldMode.adult),
        GuideCubit.scopeFor(null, WorldMode.children),
      ]) {
        final c = open(scope)
          ..begin(id, 1, 1)
          ..end(1);
        await c.flushed;
      }
      final c = open()..reset();
      await c.flushed;
      expect(open().state.records, isEmpty);
      for (final scope in [
        GuideCubit.scopeFor('a', WorldMode.adult),
        GuideCubit.scopeFor(null, WorldMode.children),
      ]) {
        expect(open(scope).state.record(id).status, GuideStatus.completed);
      }
      expect(
        open(GuideCubit.scopeFor('b', WorldMode.adult)).state.records,
        isEmpty,
      );
      expect(prefs.getString('player_profile_v1'), 'wallet');
      expect(prefs.getString('app_settings_v1'), 'settings');
      expect(prefs.getString('offline'), 'library');
    },
  );
  test(
    'read old entries idempotently and invalidate only changed lessons',
    () async {
      final key = 'guided_tours.$guest';
      await prefs.setString(
        key,
        jsonEncode({
          'journey': {'status': 'completed'},
          'map': {'status': 'skipped', 'version': 0},
          'stage': {'status': 'inProgress', 'step': 100},
          'review': {'status': 'skipped', 'version': 1},
          'unknown': true,
        }),
      );
      expect(repo.read(guest), repo.read(guest));
      final c = open();
      expect(c.state.record(id).status, GuideStatus.completed);
      expect(c.state.record(GuideId.map), unopened);
      expect(c.state.record(GuideId.review).status, GuideStatus.skipped);
      c.begin(GuideId.stage, 1, 2);
      expect(c.state.run?.step, 1);
      await c.flushed;
      await prefs.setString(key, '{');
      expect(open().state.records, isEmpty);
      await prefs.setBool(key, true);
      expect(open().state.records, isEmpty);
    },
  );

  test(
    'a failed save is reported and the next step retries the full snapshot',
    () async {
      final device = _UnreliableDevice(repo);
      final c = GuideCubit(device, guest);
      addTearDown(c.close);
      c.begin(id, 7, 2);
      await c.flushed;
      expect(c.state.writeError, isTrue);
      expect(c.state.run?.step, 0);
      c.step(7, 1);
      await c.flushed;
      expect(c.state.writeError, isFalse);
      expect(open().state.record(id), (
        step: 1,
        status: GuideStatus.inProgress,
      ));
      c.end(7);
      c.reset();
      await c.flushed;
      expect(open().state.records, isEmpty);
    },
  );
}

class _UnreliableDevice implements GuideRepository {
  _UnreliableDevice(this.local);
  final GuideRepository local;
  bool fail = true;
  @override
  Map<GuideId, GuideRecord> read(String scope) => local.read(scope);
  @override
  Future<void> reset(String scope) => local.reset(scope);
  @override
  Future<void> save(String scope, Map<GuideId, GuideRecord> records) async {
    if (fail) {
      fail = false;
      throw StateError('Local writes blocked');
    }
    await local.save(scope, records);
  }
}
