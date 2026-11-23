import 'package:latlong2/latlong.dart';

import 'package:fyp/models/stopover.dart';
import 'package:fyp/models/road_route.dart';
import 'package:fyp/models/vehicle_configuration.dart';
import 'package:fyp/models/ride_details_configuration.dart';

class RideDraft {
  final String pickupText;
  final String destinationText;

  final LatLng pickupPoint;
  final LatLng destinationPoint;

  final List<Stopover> stopovers;
  final RoadRoute selectedRoute;

  // Vehicle & Seats screen se aayegi
  final VehicleConfiguration? vehicleConfiguration;

  // Ride Details screen se aayegi
  final RideDetailsConfiguration? rideDetails;

  RideDraft({
    required this.pickupText,
    required this.destinationText,
    required this.pickupPoint,
    required this.destinationPoint,
    required List<Stopover> stopovers,
    required this.selectedRoute,
    this.vehicleConfiguration,
    this.rideDetails,
  }) : stopovers = List.unmodifiable(stopovers);

  // =====================================
  // VEHICLE CONFIGURATION SAVE KARO
  // =====================================

  RideDraft withVehicleConfiguration(VehicleConfiguration configuration) {
    // Vehicle change hone par previous
    // ride details dobara review karni hongi.
    final sameVehicle =
        vehicleConfiguration?.vehicle.id == configuration.vehicle.id;

    return RideDraft(
      pickupText: pickupText,
      destinationText: destinationText,
      pickupPoint: pickupPoint,
      destinationPoint: destinationPoint,
      stopovers: stopovers,
      selectedRoute: selectedRoute,
      vehicleConfiguration: configuration,
      rideDetails: sameVehicle ? rideDetails : null,
    );
  }

  // =====================================
  // RIDE DETAILS SAVE KARO
  // =====================================

  RideDraft withRideDetails(RideDetailsConfiguration details) {
    if (vehicleConfiguration == null) {
      throw StateError('Complete Vehicle & Seats first');
    }

    if (!details.isValid) {
      throw ArgumentError('Invalid ride details');
    }

    return RideDraft(
      pickupText: pickupText,
      destinationText: destinationText,
      pickupPoint: pickupPoint,
      destinationPoint: destinationPoint,
      stopovers: stopovers,
      selectedRoute: selectedRoute,
      vehicleConfiguration: vehicleConfiguration,
      rideDetails: details,
    );
  }
}
