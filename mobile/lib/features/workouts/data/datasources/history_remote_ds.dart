import 'package:dio/dio.dart';

import '../../domain/entities/workout_record.dart';

class HistoryRemoteDs {
  final Dio _dio;
  HistoryRemoteDs(this._dio);

  Map<String, dynamic> _payload(WorkoutRecord r) =>
      {...r.toJson(), 'date': r.date.toUtc().toIso8601String()};

  Future<List<WorkoutRecord>> fetchAll() async {
    final res = await _dio.get('/workouts/records');
    return (res.data as List).map((e) {
      final m = Map<String, dynamic>.from(e as Map);
      m['date'] =
          DateTime.parse(m['date'] as String).toLocal().toIso8601String();
      return WorkoutRecord.fromJson(m);
    }).toList();
  }

  Future<void> push(WorkoutRecord r) =>
      _dio.post('/workouts/records', data: _payload(r));

  Future<void> pushMany(List<WorkoutRecord> records) => _dio.post(
        '/workouts/records/bulk',
        data: {'records': records.map(_payload).toList()},
      );
}