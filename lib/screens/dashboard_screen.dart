import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../widgets/task_card.dart';
import 'add_task_screen.dart';
import 'pomodoro_screen.dart';
import 'summary_screen.dart';
import '../controllers/task_controller.dart';
import '../controllers/profile_controller.dart';
import '../widgets/profile_menu.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  final TaskController taskController = Get.find<TaskController>();
  final ProfileController profileController = Get.put(ProfileController());

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _showProfileMenu() {
    Get.bottomSheet(
      const ProfileMenu(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: _selectedIndex == 0
          ? PreferredSize(
              preferredSize: const Size.fromHeight(
                120, // Increased height
              ), // Taller app bar for greeting
              child: AppBar(
                backgroundColor:
                    theme.appBarTheme.backgroundColor ?? colorScheme.surface,
                surfaceTintColor:
                    Colors.transparent, // Avoid tint on scroll if desired
                elevation: 0,
                flexibleSpace: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Obx(
                          () => Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.center, // Center align
                              children: [
                                Text(
                                  profileController.greeting.value,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontSize: 16, // Slightly larger
                                    fontWeight: FontWeight.w500,
                                    color: theme.textTheme.bodyMedium?.color
                                        ?.withValues(alpha: 0.8),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  profileController.userName.value,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontSize: 26, // Larger username
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment
                                      .center, // Center streak row
                                  children: [
                                    const Icon(
                                      Icons.local_fire_department,
                                      size: 18,
                                      color: Colors.orange,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${profileController.focusStreak} day streak',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(fontSize: 13),
                                    ),
                                    const SizedBox(width: 16),
                                    const Icon(
                                      Icons.timer,
                                      size: 18,
                                      color: Colors.blue,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      profileController.todayFocusTime.value,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(fontSize: 13),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: _showProfileMenu,
                          child: Obx(() {
                            final imagePath =
                                profileController.profileImagePath.value;
                            return CircleAvatar(
                              radius: 24,
                              backgroundColor: colorScheme.primaryContainer,
                              backgroundImage: imagePath.isNotEmpty
                                  ? FileImage(File(imagePath))
                                  : null,
                              child: imagePath.isEmpty
                                  ? Icon(
                                      Icons.person,
                                      color: colorScheme.onPrimaryContainer,
                                    )
                                  : null, // No icon if image exists
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          : AppBar(
              title: const Text(
                'Focus Flow',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              backgroundColor:
                  theme.appBarTheme.backgroundColor ?? colorScheme.surface,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
            ),
      body: _buildBody(),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
              onPressed: () {
                Get.to(() => const AddTaskScreen());
              },
              backgroundColor: Colors.deepPurple,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onItemTapped,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            selectedIcon: Icon(Icons.list_alt),
            label: 'Tasks',
          ),
          NavigationDestination(
            icon: Icon(Icons.timer_outlined),
            selectedIcon: Icon(Icons.timer),
            label: 'Pomodoro',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Summary',
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_selectedIndex == 0) {
      return Obx(() {
        final tasks = taskController.tasks;
        if (tasks.isEmpty) {
          return Center(
            child: Text(
              'No tasks yet. Add one!',
              style: TextStyle(color: Colors.grey[600]),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: tasks.length,
          itemBuilder: (context, index) {
            final task = tasks[index];
            return TaskCard(
              title: task.title,
              isCompleted: task.isCompleted,
              isImportant: task.isImportant,
              isPinned: task.isPinned,
              colorValue: task.colorValue,
              onStatusToggle: () => taskController.toggleTaskStatus(task.id),
              onPinToggle: () => taskController.togglePinned(task.id),
              onImportantToggle: () => taskController.toggleImportant(task.id),
              onTap: () => Get.to(() => AddTaskScreen(task: task)),
            );
          },
        );
      });
    } else if (_selectedIndex == 1) {
      return const PomodoroScreen();
    } else {
      return const SummaryScreen();
    }
  }
}
