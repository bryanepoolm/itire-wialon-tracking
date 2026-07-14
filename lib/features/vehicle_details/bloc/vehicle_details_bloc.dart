import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:tracking_app_itire/core/domain/models/vehicle_model.dart';
import 'package:tracking_app_itire/core/domain/usecases/vehicle_usecase.dart';

part 'vehicle_details_event.dart';
part 'vehicle_details_state.dart';

class VehicleDetailsBloc extends Bloc<VehicleDetailsEvent, VehicleDetailsState> {
  final GetVehicleDetailUseCase getVehicleDetailUseCase;

  VehicleDetailsBloc({required this.getVehicleDetailUseCase})
      : super(VehicleDetailsInitial()) {
    on<LoadVehicleGeneralDetails>(_onLoadVehicleGeneralDetails);
  }

  Future<void> _onLoadVehicleGeneralDetails(
    LoadVehicleGeneralDetails event,
    Emitter<VehicleDetailsState> emit,
  ) async {
    emit(VehicleGeneralDetailsLoading());
    final result = await getVehicleDetailUseCase(event.vehicleId);
    result.fold(
      (failure) => emit(VehicleDetailsError(
        failure.errorMessage,
        expiredSession: failure.expiredSession,
      )),
      (vehicle) => emit(VehicleGeneralDetailsSuccess(vehicle)),
    );
  }
}
