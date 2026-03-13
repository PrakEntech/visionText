import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/result_viewmodel.dart';
import '../widgets/font_sample_text.dart';
import '../widgets/large_button.dart';

class ResultScreen extends StatefulWidget {
  final double distanceCm;
  final double minFontSize;

  const ResultScreen({
    super.key,
    required this.distanceCm,
    required this.minFontSize,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ResultViewModel>().computeAndSave(widget.distanceCm, widget.minFontSize);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Your Results"),
        automaticallyImplyLeading: false, 
      ),
      body: Consumer<ResultViewModel>(
        builder: (context, vm, child) {
          if (vm.isSaving || vm.latestResult == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final result = vm.latestResult!;

          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                const Text(
                  "Recommended Text Scale",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    "${result.textScaleFactor.toStringAsFixed(2)}x",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 64,
                      fontWeight: FontWeight.w900,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                      letterSpacing: -2,
                    ),
                  ),
                ),
                const SizedBox(height: 48),
                
                const Text(
                  "Visual Preview",
                  style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                
                FontSampleText(
                  fontSize: 14.0 * result.textScaleFactor, // 14.0 is standard base body size
                  text: "This is how standard text will look with your custom scale applied.",
                ),

                const Spacer(),
                
                LargeButton(
                  label: "Save & Finish",
                  icon: Icons.check_circle,
                  onPressed: () {
                    // Navigate back to Intro showing the new saved scale
                    Navigator.pushNamedAndRemoveUntil(context, '/', (r) => false);
                  },
                ),
                const SizedBox(height: 16),
                LargeButton(
                  label: "Retest",
                  isSecondary: true,
                  icon: Icons.refresh,
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, '/calibrate');
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
