part of 'vehicle_details_bloc.dart';

@immutable
sealed class VehicleDetailsState {}

final class VehicleDetailsInitial extends VehicleDetailsState {}

final class VehicleGeneralDetailsLoading extends VehicleDetailsState {}

final class VehicleGeneralDetailsSuccess extends VehicleDetailsState {
  final VehicleModel vehicle;
  VehicleGeneralDetailsSuccess(this.vehicle);
}

final class VehicleDetailsError extends VehicleDetailsState {
  final String errorMessage;
  final bool expiredSession;
  VehicleDetailsError(this.errorMessage, {this.expiredSession = false});
}
