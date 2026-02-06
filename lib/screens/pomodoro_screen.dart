import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/timer_controller.dart';

class PomodoroScreen extends StatelessWidget {
  const PomodoroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TimerController controller = Get.put(TimerController());

    return Obx(
      () => AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        // Use a specific dark palette for the Pomodoro timer as requested
        decoration: BoxDecoration(
          color: controller.currentBackgroundColor, // Adaptive background
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  controller.currentMode.value == TimerMode.focus
                      ? 'Focus Session'
                      : 'Short Break',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: controller.currentTextColor,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  controller.motivationMessage.value,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontStyle: FontStyle.italic,
                    color: controller.currentTextColor.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 48),
                GestureDetector(
                  onTap: () => _showEditTimerSheet(context, controller),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 250,
                        height: 250,
                        child: CircularProgressIndicator(
                          value: controller.progress.value,
                          strokeWidth: 12,
                          backgroundColor: controller.currentTextColor
                              .withValues(alpha: 0.1),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            controller.currentAccentColor,
                          ),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            controller.timeString,
                            style: TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: controller.currentAccentColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.edit,
                                size: 16,
                                color: controller.currentTextColor.withValues(
                                  alpha: 0.5,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                "Tap to Edit",
                                style: TextStyle(
                                  color: controller.currentTextColor.withValues(
                                    alpha: 0.5,
                                  ),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 60),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (controller.isRunning.value)
                      _buildButton(
                        icon: Icons.pause,
                        label: 'PAUSE',
                        onPressed: controller.pauseTimer,
                        color: const Color(
                          0xFFEF5350,
                        ), // Reddish (Red-400) - Keep distinct
                        textColor: Colors.white,
                      )
                    else
                      _buildButton(
                        icon: Icons.play_arrow,
                        label: 'START',
                        onPressed: controller.startTimer,
                        // Use accent color for start button or green?
                        // User said "Green Start button" in previous verify.
                        // Let's keep Green for action clarity, or adapt?
                        // User asked "Entire Pomodoro screen must adapt".
                        // Let's try adapting Start button but keeping it distinct from BG.
                        // Actually, let's stick to Green for Start to imply "Go", but maybe a shade that works.
                        color: const Color(0xFF66BB6A),
                        textColor: Colors.white,
                      ),
                    const SizedBox(width: 24),
                    _buildButton(
                      icon: Icons.refresh,
                      label: 'RESET',
                      onPressed: controller.resetTimer,
                      color: Colors.transparent, // Outlined
                      textColor: controller.currentTextColor,
                      isOutlined: true,
                      context: context,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showEditTimerSheet(BuildContext context, TimerController controller) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Timer Settings",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
            const SizedBox(height: 24),
            // Mode Toggle
            Obx(
              () => Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text("Focus"),
                      selected: controller.currentMode.value == TimerMode.focus,
                      onSelected: (val) {
                        if (val) controller.switchMode(TimerMode.focus);
                      },
                      selectedColor: Colors.deepPurple.withOpacity(0.2),
                      labelStyle: TextStyle(
                        color: controller.currentMode.value == TimerMode.focus
                            ? Colors.deepPurple
                            : Colors.grey,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ChoiceChip(
                      label: const Text("Short Break"),
                      selected:
                          controller.currentMode.value == TimerMode.shortBreak,
                      onSelected: (val) {
                        if (val) controller.switchMode(TimerMode.shortBreak);
                      },
                      selectedColor: Colors.teal.withOpacity(0.2),
                      labelStyle: TextStyle(
                        color:
                            controller.currentMode.value == TimerMode.shortBreak
                            ? Colors.teal
                            : Colors.grey,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              "Duration (Minutes)",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).textTheme.bodyMedium?.color,
              ),
            ),
            const SizedBox(height: 12),
            Obx(() {
              final isFocus = controller.currentMode.value == TimerMode.focus;
              final options = isFocus ? [10, 15, 20, 25] : [5, 10, 15, 20];
              final currentVal = isFocus
                  ? controller.focusDuration.value
                  : controller.breakDuration.value;

              return Wrap(
                spacing: 12,
                children: options.map((min) {
                  return ActionChip(
                    label: Text("$min min"),
                    backgroundColor: currentVal == min
                        ? (isFocus ? Colors.deepPurple : Colors.teal)
                        : null,
                    labelStyle: TextStyle(
                      color: currentVal == min
                          ? Colors.white
                          : Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                    onPressed: () {
                      controller.setDuration(min);
                      Get.back();
                    },
                  );
                }).toList(),
              );
            }),
            const SizedBox(height: 12),
            const SizedBox(height: 24),
            Text(
              "Theme Color",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).textTheme.bodyMedium?.color,
              ),
            ),
            const SizedBox(height: 12),
            Obx(
              () => SizedBox(
                height: 50,
                child: ListView.builder(
                  key: ValueKey(
                    controller.selectedThemeIndex.value,
                  ), // Register dependency
                  scrollDirection: Axis.horizontal,
                  itemCount: controller.themePalette.length,
                  itemBuilder: (context, index) {
                    final isDark =
                        Theme.of(context).brightness == Brightness.dark;
                    final color = isDark
                        ? controller.themePalette[index]['dark']!
                        : controller.themePalette[index]['light']!;
                    final isSelected =
                        controller.selectedThemeIndex.value == index;

                    return GestureDetector(
                      onTap: () => controller.selectedThemeIndex.value = index,
                      child: Container(
                        width: 40,
                        height: 40,
                        margin: const EdgeInsets.only(right: 12),
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? Colors.deepPurpleAccent
                                : Colors.grey.withValues(alpha: 0.3),
                            width: isSelected ? 3 : 1,
                          ),
                        ),
                        child: isSelected
                            ? Icon(
                                Icons.check,
                                size: 20,
                                color: isDark ? Colors.white : Colors.black87,
                              )
                            : null,
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required Color color,
    Color? textColor,
    bool isOutlined = false,
    BuildContext? context,
  }) {
    return SizedBox(
      width: 140,
      height: 50,
      child: isOutlined
          ? OutlinedButton.icon(
              onPressed: onPressed,
              icon: Icon(icon, color: textColor ?? Colors.white),
              label: Text(
                label,
                style: TextStyle(color: textColor ?? Colors.white),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Colors.white.withValues(alpha: 0.5)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            )
          : FilledButton.icon(
              onPressed: onPressed,
              icon: Icon(icon, color: Colors.white),
              label: Text(label, style: const TextStyle(color: Colors.white)),
              style: FilledButton.styleFrom(
                backgroundColor: color,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
    );
  }
}
