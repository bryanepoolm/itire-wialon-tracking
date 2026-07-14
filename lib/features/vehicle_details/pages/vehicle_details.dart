import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tracking_app_itire/core/blocs/auth/auth_bloc.dart';
import 'package:tracking_app_itire/features/vehicle_details/bloc/vehicle_details_bloc.dart';
import 'package:tracking_app_itire/core/domain/models/vehicle_model.dart';
import 'package:tracking_app_itire/core/domain/usecases/vehicle_usecase.dart';
import 'package:tracking_app_itire/features/vehicle_details/widgets/info_card.dart';
import 'package:tracking_app_itire/features/vehicle_details/widgets/row_info_tile.dart';
import 'package:tracking_app_itire/core/themes/colors.dart';
import 'package:tracking_app_itire/main.dart';

class VehicleDetails extends StatefulWidget {
  const VehicleDetails({super.key});

  @override
  State<VehicleDetails> createState() => _VehicleDetailsState();
}

class _VehicleDetailsState extends State<VehicleDetails> {
  final int _vehicleId = 734455; // ID vehiculo

  double? _currentMileage;
  double? _engineHours;
  String? _mileageStatusMessage;
  bool _isMileageLoading = false;
  // final bool _simulateMovement = false;

  @override
  void initState() {
    super.initState();
    // Auth de Wialon
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthBloc>().add(StartAuth());
    });
  }

  Future<void> _refreshMileage() async {
    if (_isMileageLoading) return;

    setState(() {
      _isMileageLoading = true;
      _mileageStatusMessage = null;
    });

    try {
      final getVehicleDetailUseCase = getIt<GetVehicleDetailUseCase>();
      final result = await getVehicleDetailUseCase(_vehicleId);

      result.fold(
        (failure) {
          setState(() {
            _isMileageLoading = false;
            _mileageStatusMessage = 'Error: ${failure.errorMessage}';
          });
        },
        (updatedVehicle) {
          final double? oldMileage = _currentMileage;
          double? newMileage = updatedVehicle.mileage;

          // if (_simulateMovement && newMileage != null) {
          //   newMileage = (oldMileage ?? newMileage) + 1.2;
          // }

          setState(() {
            _isMileageLoading = false;
            _currentMileage = newMileage;
            _engineHours = updatedVehicle.engineHours;

            if (oldMileage != null && newMileage != null) {
              if (newMileage != oldMileage) {
                _mileageStatusMessage = 'El kilometraje ha cambiado';
              } else {
                _mileageStatusMessage =
                    'El kilometraje se ha mantenido constante';
              }
            } else {
              _mileageStatusMessage = 'Kilometraje obtenido con éxito';
            }
          });
        },
      );
    } catch (e) {
      setState(() {
        _isMileageLoading = false;
        _mileageStatusMessage = 'Ocurrió un error inesperado al consultar';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0.5,
        title: Column(
          children: [
            const Text(
              'Rastreo Vehicular',
              style: TextStyle(
                color: AppColors.textDark,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Text(
              'iTire',
              style: const TextStyle(
                color: AppColors.textLight,
                fontSize: 12,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<AuthBloc, AuthState>(
            listener: (context, authState) {
              if (authState is AuthSuccess) {
                context.read<VehicleDetailsBloc>().add(
                  LoadVehicleGeneralDetails(_vehicleId),
                );
              }
            },
          ),
          BlocListener<VehicleDetailsBloc, VehicleDetailsState>(
            listener: (context, vehicleState) {
              if (vehicleState is VehicleGeneralDetailsSuccess) {
                // Inicializar datos locales al iniciar
                if (_currentMileage == null) {
                  setState(() {
                    _currentMileage = vehicleState.vehicle.mileage;
                    _engineHours = vehicleState.vehicle.engineHours;
                  });
                }
              }
            },
          ),
        ],
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, authState) {
            if (authState is AuthLoading || authState is AuthInitial) {
              return _buildLoadingState('Conectando con el servidor ...');
            } else if (authState is AuthError) {
              return _buildErrorState(
                'Fallo de Conexión',
                authState.errorMessage,
                onRetry: () => context.read<AuthBloc>().add(StartAuth()),
              );
            }

            return BlocBuilder<VehicleDetailsBloc, VehicleDetailsState>(
              builder: (context, vehicleState) {
                if (vehicleState is VehicleGeneralDetailsLoading ||
                    vehicleState is VehicleDetailsInitial) {
                  return _buildLoadingState('Obteniendo telemetría del GPS...');
                } else if (vehicleState is VehicleDetailsError) {
                  return _buildErrorState(
                    'Error al cargar vehículo',
                    vehicleState.errorMessage,
                    onRetry: () {
                      context.read<VehicleDetailsBloc>().add(
                        LoadVehicleGeneralDetails(_vehicleId),
                      );
                    },
                  );
                } else if (vehicleState is VehicleGeneralDetailsSuccess) {
                  return _buildVehicleDetailsContent(
                    context,
                    vehicleState.vehicle,
                  );
                }

                return const SizedBox.shrink();
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildLoadingState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            color: AppColors.primary,
            strokeWidth: 3,
          ),
          const SizedBox(height: 20),
          Text(
            message,
            style: const TextStyle(
              color: AppColors.textMedium,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(
    String title,
    String description, {
    required VoidCallback onRetry,
  }) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Color(0xFFEF4444),
              size: 56,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                color: AppColors.textDark,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textLight, fontSize: 14),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.replay_rounded),
              label: const Text('Reintentar'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleDetailsContent(
    BuildContext context,
    VehicleModel vehicle,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadowOpaque,
                  blurRadius: 20,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.chipBackground,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'ID: ${vehicle.id}',
                      style: const TextStyle(
                        color: AppColors.textLight,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Image.asset(
                  'assets/vehicles/vehicle_1.png',
                  height: 120,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 16),
                Text(
                  vehicle.name,
                  style: const TextStyle(
                    color: AppColors.textDark,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Text(
              'TELEMETRÍA DE VIAJE',
              style: TextStyle(
                color: AppColors.textMedium,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ),

          InfoCard(
            icon: Icons.car_crash,
            iconColor: AppColors.mileageIcon,
            iconBackgroundColor: AppColors.mileageIconBg,
            title: 'Kilometraje Recorrido',
            subtitle: 'Valor en tiempo real',
            trailing: Text(
              _currentMileage != null
                  ? '${_currentMileage!.toStringAsFixed(0)} km'
                  : 'No cargado',
              style: const TextStyle(
                color: AppColors.textDark,
                fontSize: 32,
                fontWeight: FontWeight.w900,
              ),
            ),
            bottomWidget: _mileageStatusMessage != null
                ? Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color:
                          _mileageStatusMessage == 'El kilometraje ha cambiado'
                          ? AppColors.alertChangeBg
                          : _mileageStatusMessage ==
                                'El kilometraje se ha mantenido constante'
                          ? AppColors.alertConstantBg
                          : AppColors.alertDefaultBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _mileageStatusMessage == 'El kilometraje ha cambiado'
                              ? Icons.warning_amber_rounded
                              : _mileageStatusMessage ==
                                    'El kilometraje se ha mantenido constante'
                              ? Icons.check_circle_outline_rounded
                              : Icons.info_outline_rounded,
                          color:
                              _mileageStatusMessage ==
                                  'El kilometraje ha cambiado'
                              ? AppColors.alertChangeIcon
                              : _mileageStatusMessage ==
                                    'El kilometraje se ha mantenido constante'
                              ? AppColors.alertConstantIcon
                              : AppColors.alertDefaultIcon,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _mileageStatusMessage!,
                            style: TextStyle(
                              color:
                                  _mileageStatusMessage ==
                                      'El kilometraje ha cambiado'
                                  ? AppColors.alertChangeText
                                  : _mileageStatusMessage ==
                                        'El kilometraje se ha mantenido constante'
                                  ? AppColors.alertConstantText
                                  : AppColors.alertDefaultText,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : null,
          ),
          const SizedBox(height: 16),

          RowInfoTile(
            icon: Icons.hourglass_bottom_rounded,
            iconColor: AppColors.engineHoursIcon,
            label: 'Horas de motor:',
            value: _engineHours != null
                ? '${_engineHours!.toStringAsFixed(0)} hrs'
                : 'No cargado',
          ),
          const SizedBox(height: 16),

          RowInfoTile(
            icon: Icons.access_time_rounded,
            iconColor: AppColors.lastConnectionIcon,
            label: 'Última conexión:',
            value: _formatDateTime(vehicle.position?.dateTime),
          ),
          const SizedBox(height: 16),

          // Padding(
          //   padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          //   child: Row(
          //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //     children: [
          //       const Row(
          //         children: [
          //           Icon(
          //             Icons.directions_run_rounded,
          //             color: AppColors.textMedium,
          //             size: 20,
          //           ),
          //           SizedBox(width: 8),
          //           Text(
          //             'Movimiento Fake',
          //             style: TextStyle(
          //               color: AppColors.textMedium,
          //               fontSize: 13,
          //               fontWeight: FontWeight.w500,
          //             ),
          //           ),
          //         ],
          //       ),
          //       Switch(
          //         value: _simulateMovement,
          //         activeThumbColor: AppColors.primary,
          //         onChanged: (value) {
          //           setState(() {
          //             _simulateMovement = value;
          //           });
          //         },
          //       ),
          //     ],
          //   ),
          // ),
          // const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _isMileageLoading ? null : _refreshMileage,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_isMileageLoading) ...[
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: AppColors.white,
                      strokeWidth: 2,
                    ),
                  ),
                ] else ...[
                  const Icon(Icons.directions_car_rounded),
                  const SizedBox(width: 8),
                  const Text(
                    'Consultar Kilometraje',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime? dateTime) {
    if (dateTime == null) return 'Sin fecha';
    final day = dateTime.day.toString().padLeft(2, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final year = dateTime.year;
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$day/$month/$year $hour:$minute';
  }
}
