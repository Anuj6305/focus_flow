import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/profile_controller.dart';
import '../controllers/auth_controller.dart';

class ProfileMenu extends StatelessWidget {
  const ProfileMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileController controller = Get.find<ProfileController>();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: theme.dividerColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Profile Image
          GestureDetector(
            onTap: () => _showPhotoOptions(context, controller),
            child: Obx(() {
              final imagePath = controller.profileImagePath.value;
              return CircleAvatar(
                radius: 40,
                backgroundColor: colorScheme.primaryContainer,
                backgroundImage: imagePath.isNotEmpty
                    ? (imagePath.startsWith('http')
                          ? NetworkImage(imagePath)
                          : FileImage(File(imagePath)) as ImageProvider)
                    : null,
                child: imagePath.isEmpty
                    ? Icon(
                        Icons.person,
                        size: 40,
                        color: colorScheme.onPrimaryContainer,
                      )
                    : null,
              );
            }),
          ),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Column(
                children: [
                  Obx(
                    () => Text(
                      controller.userName.value,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Obx(
                    () => Text(
                      controller.userEmail.value,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Edit Name
          ListTile(
            leading: Icon(Icons.edit, color: colorScheme.primary),
            title: const Text('Edit Name'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Get.back(); // Close sheet first
              _showNameEditDialog(context, controller);
            },
          ),

          // Theme Toggle
          Obx(
            () => SwitchListTile(
              secondary: Icon(
                controller.isDarkMode.value
                    ? Icons.dark_mode
                    : Icons.light_mode,
                color: colorScheme.primary,
              ),
              title: const Text('Dark Mode'),
              value: controller.isDarkMode.value,
              activeThumbColor: colorScheme.primary,
              activeTrackColor: colorScheme.primaryContainer,
              onChanged: (val) {
                controller.toggleTheme();
              },
            ),
          ),

          // App Info
          ListTile(
            leading: Icon(Icons.info_outline, color: colorScheme.primary),
            title: const Text('App Info'),
            onTap: () {
              Get.snackbar('Focus Flow', 'Version 1.0.0');
            },
          ),

          const Divider(),

          // Logout
          ListTile(
            leading: Icon(Icons.logout, color: colorScheme.error),
            title: Text('Logout', style: TextStyle(color: colorScheme.error)),
            onTap: () {
              AuthController.instance.logout();
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  void _showPhotoOptions(BuildContext context, ProfileController controller) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Get.back();
                controller.pickProfileImage();
              },
            ),
            if (controller.profileImagePath.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text(
                  'Remove Photo',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () {
                  Get.back();
                  controller.removeProfileImage();
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showNameEditDialog(BuildContext context, ProfileController controller) {
    final TextEditingController textCtrl = TextEditingController(
      text: controller.userName.value,
    );
    Get.defaultDialog(
      title: 'Edit Name',
      content: TextField(
        controller: textCtrl,
        decoration: const InputDecoration(
          hintText: 'Enter your name',
          border: OutlineInputBorder(),
        ),
      ),
      textConfirm: 'Save',
      textCancel: 'Cancel',
      confirmTextColor: Colors.white,
      onConfirm: () {
        controller.updateName(textCtrl.text); // Save name persistently
        Get.back();
      },
    );
  }
}
