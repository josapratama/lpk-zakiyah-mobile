import 'package:flutter/material.dart';
import '../../../../core/services/services_exports.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class InstructorAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback onRefresh;
  final AuthService authService;

  const InstructorAppBar({
    super.key,
    required this.onRefresh,
    required this.authService,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text('Instructor Dashboard'),
      backgroundColor: AppColors.primary,
      elevation: 0,
      actions: [
        IconButton(
          icon: const Icon(Icons.bug_report),
          tooltip: 'Debug Info',
          onPressed: () {
            Navigator.pushNamed(context, '/instructor/debug');
          },
        ),
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: onRefresh,
        ),
        IconButton(
          icon: const Icon(Icons.logout),
          onPressed: () async {
            await authService.signOut();
            if (context.mounted) {
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (route) => false,
              );
            }
          },
        ),
      ],
    );
  }
}
