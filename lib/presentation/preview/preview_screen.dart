import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/errors/failures.dart';
import '../widgets/loading_indicator.dart';
import 'preview_provider.dart';

/// Çekilen veya seçilen fotoğrafın önizlendiği ve analiz başlatılan ekran
class PreviewScreen extends ConsumerWidget {
  final String imagePath;

  const PreviewScreen({super.key, required this.imagePath});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(previewProvider);

    ref.listen(previewProvider, (previous, next) {
      next.whenOrNull(
        data: (report) {
          if (report != null) {
            context.push('/result', extra: report);
          }
        },
        error: (e, _) {
          final message =
              e is Failure ? e.message : AppStrings.errorAnalysis;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message)),
          );
        },
      );
    });

    final report = state.valueOrNull;
    final hasReport = report != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Önizleme')),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.file(File(imagePath), fit: BoxFit.contain),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  children: [
                    ElevatedButton.icon(
                      onPressed: state.isLoading
                          ? null
                          : hasReport
                              ? () => context.push('/result', extra: report)
                              : () => ref
                                  .read(previewProvider.notifier)
                                  .analyze(imagePath),
                      icon: Icon(hasReport ? Icons.description : Icons.search),
                      label: Text(
                        hasReport ? AppStrings.showReport : AppStrings.inspect,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed:
                          state.isLoading ? null : () => context.pop(),
                      icon: const Icon(Icons.camera_alt),
                      label: const Text(AppStrings.retakePhoto),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (state.isLoading)
            LoadingOverlay(
              onCancel: () => ref.read(previewProvider.notifier).cancel(),
            ),
        ],
      ),
    );
  }
}
