part of 'vehicle_details_bloc.dart';

@immutable
sealed class VehicleDetailsEvent {}

class LoadVehicleGeneralDetails extends VehicleDetailsEvent {
  final int vehicleId;
  LoadVehicleGeneralDetails(this.vehicleId);
}
