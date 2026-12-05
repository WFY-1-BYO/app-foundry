/// T-101 · 提醒存储与模型单测。
import 'package:test/test.dart';

import '../lib/core.dart';
import '../lib/reminders.dart';

void main() {
  group('Reminder 模型', () {
    test('合法字段构造', () {
      final r = Reminder(
        taskId: 'task-0001',
        title: '背单词',
        body: '30 分钟',
        triggerAt: 1700000000000,
        mode: 'vibration',
      );
      expect(r.taskId, 'task-0001');
      expect(r.title, '背单词');
      expect(r.body, '30 分钟');
      expect(r.mode, 'vibration');
      expect(r.exact, false);
    });

    test('空 taskId 抛 ValidationError', () {
      expect(
        () => Reminder(
          taskId: '',
          title: 'x',
          triggerAt: 1,
          mode: 'sound',
        ),
        throwsA(isA<ValidationError>()),
      );
    });

    test('triggerAt 非正抛 ValidationError', () {
      expect(
        () => Reminder(taskId: 't-1', title: 'x', triggerAt: 0, mode: 'sound'),
        throwsA(isA<ValidationError>()),
      );
    });

    test('非法 mode 抛 ValidationError', () {
      expect(
        () => Reminder(taskId: 't-1', title: 'x', triggerAt: 1, mode: 'bogus'),
        throwsA(isA<ValidationError>()),
      );
    });

    test('三种合法 mode 均可构造', () {
      for (final m in const ['vibration', 'sound', 'none']) {
        final r = Reminder(taskId: 't-$m', title: 'x', triggerAt: 1, mode: m);
        expect(r.mode, m);
      }
    });

    test('JSON 往返无损', () {
      final r = Reminder(
        taskId: 'task-9',
        title: 'A',
        body: 'B',
        triggerAt: 123,
        mode: 'sound',
        exact: true,
      );
      final r2 = Reminder.fromJson(r.toJson());
      expect(r2.taskId, r.taskId);
      expect(r2.title, r.title);
      expect(r2.body, r.body);
      expect(r2.triggerAt, r.triggerAt);
      expect(r2.mode, r.mode);
      expect(r2.exact, true);
    });

    test('copyWith 只改 exact', () {
      final r = Reminder(
          taskId: 't', title: 'x', triggerAt: 1, mode: 'none');
      final r2 = r.copyWith(exact: true);
      expect(r2.taskId, r.taskId);
      expect(r2.mode, r.mode);
      expect(r2.exact, true);
      expect(r.exact, false);
    });
  });

  group('ReminderStore', () {
    Reminder mk(String id, int at, [String mode = 'vibration']) => Reminder(
          taskId: id,
          title: 'T-$id',
          triggerAt: at,
          mode: mode,
        );

    test('upsert 同 taskId 覆盖（只保留一个）', () {
      final s = ReminderStore();
      s.schedule(mk('a', 100));
      s.schedule(mk('a', 200));
      expect(s.length, 1);
      expect(s.get('a')!.triggerAt, 200);
    });

    test('cancel 移除指定项', () {
      final s = ReminderStore();
      s.schedule(mk('a', 1));
      s.schedule(mk('b', 2));
      s.cancel('a');
      expect(s.length, 1);
      expect(s.get('a'), isNull);
      expect(s.get('b'), isNotNull);
    });

    test('list 按 triggerAt 升序', () {
      final s = ReminderStore();
      s.schedule(mk('a', 300));
      s.schedule(mk('b', 100));
      s.schedule(mk('c', 200));
      expect(s.list().map((r) => r.taskId).toList(), ['b', 'c', 'a']);
    });

    test('takeDue 只取到期、排序、并移除', () {
      final s = ReminderStore();
      s.schedule(mk('a', 100));
      s.schedule(mk('b', 500));
      s.schedule(mk('c', 300));
      final due = s.takeDue(400);
      expect(due.map((r) => r.taskId).toList(), ['a', 'c']);
      expect(s.length, 1);
      expect(s.get('b'), isNotNull);
      expect(s.get('a'), isNull);
      expect(s.get('c'), isNull);
    });

    test('toPreferencesJson 使用 reminder.<taskId> key', () {
      final s = ReminderStore();
      s.schedule(mk('task-0001', 1700000000000, 'sound'));
      final prefs = s.toPreferencesJson();
      expect(prefs.containsKey('reminder.task-0001'), isTrue);
      expect(prefs['reminder.task-0001'], contains('"taskId":"task-0001"'));
      expect(prefs['reminder.task-0001'], contains('"mode":"sound"'));
    });

    test('fromPreferencesJson 只处理 reminder. 前缀', () {
      final s = ReminderStore.fromPreferencesJson({
        'reminder.a':
            '{"taskId":"a","title":"T","body":"","triggerAt":1,"mode":"sound","exact":false}',
        'other.key': 'ignored',
        'reminder.b': 'not-json',
      });
      expect(s.length, 1);
      expect(s.get('a')!.mode, 'sound');
      expect(s.get('b'), isNull);
    });

    test('toPreferencesJson ↔ fromPreferencesJson 往返一致', () {
      final s = ReminderStore();
      s.schedule(mk('t-1', 100, 'vibration'));
      s.schedule(mk('t-2', 200, 'none'));
      final round = ReminderStore.fromPreferencesJson(
        Map<String, dynamic>.from(s.toPreferencesJson()),
      );
      expect(round.length, 2);
      expect(round.get('t-1')!.mode, 'vibration');
      expect(round.get('t-2')!.mode, 'none');
      expect(round.list().map((r) => r.taskId).toList(), ['t-1', 't-2']);
    });

    test('stableStringify 用于值序列化：同 key 顺序稳定', () {
      final s = ReminderStore();
      s.schedule(mk('t-1', 100));
      final v1 = s.toPreferencesJson()['reminder.t-1'];
      final s2 = ReminderStore();
      s2.schedule(mk('t-1', 100));
      final v2 = s2.toPreferencesJson()['reminder.t-1'];
      expect(v1, v2);
    });
  });
}
