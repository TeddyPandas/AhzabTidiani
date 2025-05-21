class DailyZikr {
  final DateTime date;
  final int count;

  DailyZikr({required this.date, required this.count});

  factory DailyZikr.fromJson(Map<String, dynamic> json) {
    return DailyZikr(
      date: DateTime.parse(json['date']),
      count: json['count'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'count': count,
    };
  }
}

