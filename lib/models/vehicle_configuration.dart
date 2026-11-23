enum SeatPosition {
  frontPassenger('Front passenger'),
  rearLeft('Rear left'),
  rearMiddle('Rear middle'),
  rearRight('Rear right'),
  motorcyclePassenger('Passenger seat');

  const SeatPosition(this.label);
  final String label;
}

enum LuggageAllowance {
  none('No luggage', 'No extra bags'),
  small('Small', 'Backpack or handbag'),
  medium('Medium', 'Small suitcase'),
  extraLarge('Extra Large', 'Oversized / multiple bags');

  const LuggageAllowance(this.label, this.description);

  final String label;
  final String description;
}

class VehicleOption {
  final int id;
  final String name;
  final String registrationNumber;
  final int year;
  final int passengerCapacity;
  final bool isMotorcycle;

  const VehicleOption({
    required this.id,
    required this.name,
    required this.registrationNumber,
    required this.year,
    required this.passengerCapacity,
    this.isMotorcycle = false,
  });

  // Bike mein 1 passenger seat, car mein 4 seats.
  List<SeatPosition> get availableSeats {
    if (isMotorcycle) {
      return const [SeatPosition.motorcyclePassenger];
    }

    return const [
      SeatPosition.frontPassenger,
      SeatPosition.rearLeft,
      SeatPosition.rearMiddle,
      SeatPosition.rearRight,
    ].take(passengerCapacity).toList();
  }
}

class VehicleConfiguration {
  final VehicleOption vehicle;
  final Set<SeatPosition> offeredSeats;
  final LuggageAllowance luggage;

  VehicleConfiguration({
    required this.vehicle,
    required Set<SeatPosition> offeredSeats,
    required this.luggage,
  }) : offeredSeats = Set.unmodifiable(offeredSeats) {
    // Invalid seat selections save nahi honi chahiye.
    if (this.offeredSeats.isEmpty ||
        this.offeredSeats.length > vehicle.passengerCapacity ||
        !this.offeredSeats.every(vehicle.availableSeats.contains)) {
      throw ArgumentError('Invalid seat configuration');
    }
  }

  int get seatsCount => offeredSeats.length;
}
