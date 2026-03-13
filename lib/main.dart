import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_router.dart';
import 'services/camera_service.dart';
import 'services/face_detection_service.dart';
import 'services/storage_service.dart';
import 'viewmodels/distance_calibration_viewmodel.dart';
import 'viewmodels/result_viewmodel.dart';
import 'viewmodels/text_test_viewmodel.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VisionTextApp());
}

class VisionTextApp extends StatelessWidget {
  const VisionTextApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Services
        Provider<CameraService>(create: (_) => CameraService()),
        Provider<FaceDetectionService>(create: (_) => FaceDetectionService()),
        Provider<StorageService>(create: (_) => StorageService()),

        // ViewModels
        ChangeNotifierProxyProvider2<CameraService, FaceDetectionService, DistanceCalibrationViewModel>(
          create: (context) => DistanceCalibrationViewModel(
            context.read<CameraService>(),
            context.read<FaceDetectionService>(),
          ),
          update: (_, cameraService, faceDetectionService, previous) =>
              previous ?? DistanceCalibrationViewModel(cameraService, faceDetectionService),
        ),
        
        ChangeNotifierProvider<TextTestViewModel>(
          create: (_) => TextTestViewModel(),
        ),
        
        ChangeNotifierProxyProvider<StorageService, ResultViewModel>(
          create: (context) => ResultViewModel(context.read<StorageService>()),
          update: (_, storageService, previous) =>
              previous ?? ResultViewModel(storageService),
        ),
      ],
      child: MaterialApp(
        title: 'VisionText',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blueAccent,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          fontFamily: 'Roboto', // Default standard font
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blueAccent,
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
          fontFamily: 'Roboto',
        ),
        themeMode: ThemeMode.system,
        initialRoute: '/',
        onGenerateRoute: AppRouter.generateRoute,
      ),
    );
  }
}
