import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:camera/camera.dart';
import '../viewmodels/distance_calibration_viewmodel.dart';
import '../widgets/large_button.dart';

class DistanceCalibrationScreen extends StatefulWidget {
  const DistanceCalibrationScreen({super.key});

  @override
  State<DistanceCalibrationScreen> createState() => _DistanceCalibrationScreenState();
}

class _DistanceCalibrationScreenState extends State<DistanceCalibrationScreen> {
  late DistanceCalibrationViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = context.read<DistanceCalibrationViewModel>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.startCapture();
    });
  }

  @override
  void dispose() {
    _viewModel.stopCapture();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Hold Normally"),
      ),
      body: Consumer<DistanceCalibrationViewModel>(
        builder: (context, vm, child) {
          if (!vm.isCapturing || vm.cameraService.controller == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CameraPreview(vm.cameraService.controller!),
                        
                        // Distance Overlay overlay
                        Positioned(
                          top: 24,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                              decoration: BoxDecoration(
                                color: vm.isStable ? Colors.green.withOpacity(0.9) : Colors.black87,
                                borderRadius: BorderRadius.circular(32),
                              ),
                              child: Text(
                                vm.currentDistanceCm != null
                                    ? "📏 ${vm.currentDistanceCm!.toStringAsFixed(1)} cm"
                                    : "Looking for face...",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Text(
                  "Hold your phone at a comfortable reading distance. Keep it steady for a moment.",
                  style: Theme.of(context).textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: LargeButton(
                  label: "Capture Distance",
                  onPressed: vm.isStable
                      ? () {
                          final distance = vm.currentDistanceCm!;
                          vm.stopCapture();
                          Navigator.pushReplacementNamed(
                            context,
                            '/test',
                            arguments: distance,
                          );
                        }
                      : null,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
