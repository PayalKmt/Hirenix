import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hirenix/cubit/auth/auth_cubit.dart';
import 'package:hirenix/cubit/auth/auth_state.dart';
import 'package:hirenix/utils/app_constants.dart';

class CustomTopBar extends StatelessWidget {
  final VoidCallback? onAvatarTap;

  const CustomTopBar({super.key, this.onAvatarTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "HireNix",
          style: TextStyle(
            fontSize: 26.sp,
            fontWeight: FontWeight.bold,
            color: AppConstants.primaryColor,
          ),
        ),

        BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) {
            final user = state is Authenticated ? state.user : null;
            final hasPhoto = (user?.profilePics ?? '').isNotEmpty;

            return GestureDetector(
              onTap: onAvatarTap,
              child: CircleAvatar(
                radius: 24.r,
                backgroundColor: AppConstants.primaryColor.withValues(
                  alpha: .12,
                ),
                backgroundImage: hasPhoto
                    ? NetworkImage(user!.profilePics!)
                    : null,
                child: hasPhoto
                    ? null
                    : Text(
                        _initials(user?.fullname ?? ''),
                        style: TextStyle(
                          color: AppConstants.primaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 16.sp,
                        ),
                      ),
              ),
            );
          },
        ),
      ],
    );
  }

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}
