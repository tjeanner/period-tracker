import 'bleeding_intensity.dart';

class Cycle {
  final int id;
  final DateTime startDate;
  final DateTime? endDate;
  final BleedingIntensity? bleedingIntensity;

  const Cycle({
    required this.id,
    required this.startDate,
    this.endDate,
    this.bleedingIntensity,
  });

  Cycle copyWith({
    int? id,
    DateTime? startDate,
    DateTime? endDate,
    BleedingIntensity? bleedingIntensity,
  }) => Cycle(
    id: id ?? this.id,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    bleedingIntensity: bleedingIntensity ?? this.bleedingIntensity,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Cycle &&
          other.id == id &&
          other.startDate == startDate &&
          other.endDate == endDate &&
          other.bleedingIntensity == bleedingIntensity);

  @override
  int get hashCode => Object.hash(id, startDate, endDate, bleedingIntensity);
}
