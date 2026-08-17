import 'package:flutter_test/flutter_test.dart';

import 'package:skillforge/core/utils/date_utils.dart';
import 'package:skillforge/core/utils/json_utils.dart';

void main() {
  group('date_utils', () {
    test('dateKeyOf 生成 yyyymmdd', () {
      expect(dateKeyOf(DateTime(2026, 8, 16)), 20260816);
    });

    test('dateFromKey 往返一致', () {
      final d = dateFromKey(20260816);
      expect(d.year, 2026);
      expect(d.month, 8);
      expect(d.day, 16);
    });

    test('formatMinutes 格式', () {
      expect(formatMinutes(45), '45m');
      expect(formatMinutes(90), '1h30m');
      expect(formatMinutes(120), '2h');
    });

    test('weekStart 返回周一', () {
      final ws = weekStart(DateTime(2026, 8, 16)); // 周日
      expect(ws.weekday, DateTime.monday);
    });
  });

  group('json_utils', () {
    test('flattenTree 递归展平', () {
      final input = [
        {
          'name': '根',
          'children': [
            {'name': '子1'},
            {
              'name': '子2',
              'children': [
                {'name': '孙1'}
              ]
            },
          ],
        },
      ];
      final flat = JsonUtils.flattenTree(input);
      expect(flat.length, 4);
      expect(flat[0]['level'], 0);
      expect(flat[1]['level'], 1);
      expect(flat[3]['level'], 2);
      expect(flat[3]['parentId'], flat[2]['nodeId']);
    });

    test('tryDecodeList 容错', () {
      expect(JsonUtils.tryDecodeList('not json'), isEmpty);
      expect(JsonUtils.tryDecodeList('[{"a":1}]').length, 1);
    });
  });
}
