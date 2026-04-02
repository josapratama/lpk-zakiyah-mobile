import 'package:flutter/material.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class RegisterFormFields extends StatelessWidget {
  final TextEditingController displayNameController;
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final TextEditingController addressController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final bool obscurePassword;
  final bool obscureConfirmPassword;
  final VoidCallback onTogglePassword;
  final VoidCallback onToggleConfirmPassword;
  final bool isIndonesian;

  const RegisterFormFields({
    super.key,
    required this.displayNameController,
    required this.emailController,
    required this.phoneController,
    required this.addressController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.obscurePassword,
    required this.obscureConfirmPassword,
    required this.onTogglePassword,
    required this.onToggleConfirmPassword,
    required this.isIndonesian,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Full Name
        _buildTextField(
          controller: displayNameController,
          label: isIndonesian ? 'Nama Lengkap' : 'Full Name',
          icon: Icons.person_outline_rounded,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return isIndonesian
                  ? 'Nama lengkap harus diisi'
                  : 'Full name is required';
            }
            return null;
          },
        ),
        SizedBox(height: AppSpacing.lg),

        // Email
        _buildTextField(
          controller: emailController,
          label: 'Email',
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return isIndonesian ? 'Email harus diisi' : 'Email is required';
            }
            if (!value.contains('@')) {
              return isIndonesian
                  ? 'Format email tidak valid'
                  : 'Invalid email format';
            }
            return null;
          },
        ),
        SizedBox(height: AppSpacing.lg),

        // Phone
        _buildTextField(
          controller: phoneController,
          label: isIndonesian ? 'Nomor Telepon' : 'Phone Number',
          icon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return isIndonesian
                  ? 'Nomor telepon harus diisi'
                  : 'Phone number is required';
            }
            return null;
          },
        ),
        SizedBox(height: AppSpacing.lg),

        // Address
        _buildTextField(
          controller: addressController,
          label: isIndonesian ? 'Alamat' : 'Address',
          icon: Icons.location_on_outlined,
          maxLines: 3,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return isIndonesian
                  ? 'Alamat harus diisi'
                  : 'Address is required';
            }
            return null;
          },
        ),
        SizedBox(height: AppSpacing.lg),

        // Password
        _buildTextField(
          controller: passwordController,
          label: 'Password',
          icon: Icons.lock_outline_rounded,
          obscureText: obscurePassword,
          suffixIcon: IconButton(
            icon: Icon(
              obscurePassword
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: AppColors.textSecondary,
            ),
            onPressed: onTogglePassword,
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return isIndonesian
                  ? 'Password harus diisi'
                  : 'Password is required';
            }
            if (value.length < 6) {
              return isIndonesian
                  ? 'Password minimal 6 karakter'
                  : 'Password must be at least 6 characters';
            }
            return null;
          },
        ),
        SizedBox(height: AppSpacing.lg),

        // Confirm Password
        _buildTextField(
          controller: confirmPasswordController,
          label: isIndonesian ? 'Konfirmasi Password' : 'Confirm Password',
          icon: Icons.lock_outline_rounded,
          obscureText: obscureConfirmPassword,
          suffixIcon: IconButton(
            icon: Icon(
              obscureConfirmPassword
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: AppColors.textSecondary,
            ),
            onPressed: onToggleConfirmPassword,
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return isIndonesian
                  ? 'Konfirmasi password harus diisi'
                  : 'Confirm password is required';
            }
            if (value != passwordController.text) {
              return isIndonesian
                  ? 'Password tidak cocok'
                  : 'Passwords do not match';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundGrey,
        borderRadius: AppSpacing.roundedLg,
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        maxLines: maxLines,
        style: const TextStyle(fontSize: AppTypography.titleMedium),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppColors.primary),
          suffixIcon: suffixIcon,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
          labelStyle: TextStyle(color: AppColors.textSecondary),
        ),
        validator: validator,
      ),
    );
  }
}
