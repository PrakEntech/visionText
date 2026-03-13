import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/text_test_viewmodel.dart';
import '../widgets/font_sample_text.dart';
import '../widgets/large_button.dart';

class TextTestScreen extends StatefulWidget {
  final double distanceCm;

  const TextTestScreen({super.key, required this.distanceCm});

  @override
  State<TextTestScreen> createState() => _TextTestScreenState();
}

class _TextTestScreenState extends State<TextTestScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TextTestViewModel>().startNewSession();
    });
  }

  void _checkCompletion(TextTestViewModel vm) {
    if (vm.isDone) {
      // Must use a post-frame callback to navigate during build cycle / notify listeners
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.pushReplacementNamed(
          context,
          '/result',
          arguments: {
            'distanceCm': widget.distanceCm,
            'minFontSize': vm.minimumReadableFontSize,
          },
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Calibration Test"),
      ),
      body: Consumer<TextTestViewModel>(
        builder: (context, vm, child) {
          _checkCompletion(vm);

          if (vm.isDone) {
            return const Center(child: CircularProgressIndicator());
          }

          // Compute rough progress 
          final progress = (vm.round / vm.estimatedTotalRounds).clamp(0.0, 1.0);

          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LinearProgressIndicator(value: progress),
                const SizedBox(height: 16),
                Text(
                  "Round ${vm.round}",
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                const Text(
                  "Can you read the text below comfortably?",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: FontSampleText(
                        fontSize: vm.currentFontSize,
                        text: "The quick brown fox jumps over the lazy dog.",
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: LargeButton(
                        label: "Too Small",
                        icon: Icons.close,
                        isSecondary: true,
                        onPressed: () => vm.answerNo(),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: LargeButton(
                        label: "Yes",
                        icon: Icons.check,
                        onPressed: () => vm.answerYes(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
