import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/home_controller.dart';

class HomePage extends GetView<HomeController> {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Translate'),
        actions: [
          IconButton(
            icon: const Icon(Icons.swap_horiz),
            onPressed: controller.swapLanguages,
            tooltip: 'Swap',
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                    child: _LangField(
                        label: 'From',
                        controller: controller.fromController,
                        hint: 'en')),
                const SizedBox(width: 12),
                Expanded(
                    child: _LangField(
                        label: 'To',
                        controller: controller.toController,
                        hint: 'ar')),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Text',
              ),
              controller: controller.textController,
              onSubmitted: (_) => controller.translateWithMatches(),
              minLines: 1,
              maxLines: 4,
            ),
            const SizedBox(height: 8),
            Obx(() => SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: controller.suggestions
                        .map((s) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ActionChip(
                                label: Text(s),
                                onPressed: () {
                                  controller.text.value = s;
                                  controller.translateWithMatches();
                                },
                              ),
                            ))
                        .toList(),
                  ),
                )),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: controller.translateWithMatches,
              icon: const Icon(Icons.translate),
              label: const Text('Translate'),
            ),
            const SizedBox(height: 16),
            Obx(() => controller.isLoading.value
                ? const Center(child: CircularProgressIndicator())
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Result',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      SelectableText(controller.translated.value),
                      const SizedBox(height: 16),
                      Text('Matches',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: controller.matches
                            .map((m) => Chip(label: Text(m)))
                            .toList(),
                      )
                    ],
                  )),
          ],
        ),
      ),
    );
  }
}

class _LangField extends StatelessWidget {
  const _LangField({
    required this.label,
    required this.controller,
    required this.hint,
  });

  final String label;
  final TextEditingController controller;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return TextField(
      decoration: InputDecoration(
        border: const OutlineInputBorder(),
        labelText: label,
        hintText: hint,
      ),
      controller: controller,
    );
  }
}
