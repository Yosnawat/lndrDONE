enum MachineStatus { available, inUse, broken }

class Machine {
  final int id;
  final String label;
  final String floor;
  MachineStatus status;
  int? timeLeft; // seconds
  String? reportedBy;

  Machine({
    required this.id,
    required this.label,
    required this.floor,
    required this.status,
    this.timeLeft,
    this.reportedBy,
  });

  Machine copyWith({
    MachineStatus? status,
    int? timeLeft,
    bool clearTime = false,
    String? reportedBy,
  }) {
    return Machine(
      id: id,
      label: label,
      floor: floor,
      status: status ?? this.status,
      timeLeft: clearTime ? null : (timeLeft ?? this.timeLeft),
      reportedBy: reportedBy ?? this.reportedBy,
    );
  }
}