import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:tracking_app_itire/core/blocs/auth/auth_bloc.dart';
import 'package:tracking_app_itire/core/routes/routes.dart';
import 'package:tracking_app_itire/core/repositories/auth/auth_repository.dart';
import 'package:tracking_app_itire/core/domain/usecases/auth_usecase.dart';
import 'package:tracking_app_itire/core/repositories/vehicle/vehicle_repository.dart';
import 'package:tracking_app_itire/core/domain/usecases/vehicle_usecase.dart';
import 'package:tracking_app_itire/features/vehicle_details/bloc/vehicle_details_bloc.dart';

final getIt = GetIt.instance;

Future<void> main() async {
  setupDependencies();
  runApp(const MyApp());
}

void setupDependencies() {
  // Repositories
  getIt.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl());
  getIt.registerLazySingleton<VehicleRepository>(
    () => VehicleRepositoryImpl(authRepository: getIt()),
  );

  // Use Cases
  getIt.registerLazySingleton<AuthUsecase>(
    () => AuthUsecase(authRepository: getIt()),
  );
  getIt.registerLazySingleton<GetVehicleDetailUseCase>(
    () => GetVehicleDetailUseCase(vehicleRepository: getIt()),
  );

  // Blocs
  getIt.registerFactory(() => AuthBloc(usecase: getIt()));
  getIt.registerFactory(() => VehicleDetailsBloc(getVehicleDetailUseCase: getIt()));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(create: (_) => getIt<AuthBloc>()),
        BlocProvider<VehicleDetailsBloc>(create: (_) => getIt<VehicleDetailsBloc>()),
      ],

      child: MaterialApp(
        title: 'Flutter Demo',
        theme: ThemeData(
          // This is the theme of your application.
          //
          // TRY THIS: Try running your application with "flutter run". You'll see
          // the application has a purple toolbar. Then, without quitting the app,
          // try changing the seedColor in the colorScheme below to Colors.green
          // and then invoke "hot reload" (save your changes or press the "hot
          // reload" button in a Flutter-supported IDE, or press "r" if you used
          // the command line to start the app).
          //
          // Notice that the counter didn't reset back to zero; the application
          // state is not lost during the reload. To reset the state, use hot
          // restart instead.
          //
          // This works for code too, not just values: Most code changes can be
          // tested with just a hot reload.
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        ),
        routes: routes,
        initialRoute: '/vehicle_details',
      ),
    );
  }
}

