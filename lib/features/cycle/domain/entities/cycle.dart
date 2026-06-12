class Cycle {
  final int id;
  final DateTime startDate;
  final DateTime? endDate;

  const Cycle({required this.id, required this.startDate, this.endDate});

  Cycle copyWith({int? id, DateTime? startDate, DateTime? endDate}) => Cycle(
    id: id ?? this.id,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Cycle &&
          other.id == id &&
          other.startDate == startDate &&
          other.endDate == endDate);

  @override
  int get hashCode => Object.hash(id, startDate, endDate);
}
