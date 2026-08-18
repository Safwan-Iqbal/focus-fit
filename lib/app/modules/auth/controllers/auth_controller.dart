// lib/app/modules/auth/controllers/auth_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/repositories/user_repository.dart';
import '../../../data/models/user_model.dart';
import '../../../routes/app_pages.dart';

class AuthController extends GetxController {
  final UserRepository _userRepository = UserRepository();

  // Login form
  final loginFormKey = GlobalKey<FormState>();
  final emailController = TextEditingController().obs;
  final passwordController = TextEditingController().obs;
  var isLoading = false.obs;
  var obscurePassword = true.obs;

  // Register form
  final registerFormKey = GlobalKey<FormState>();
  final nameController = TextEditingController().obs;
  final registerEmailController = TextEditingController().obs;
  final registerPasswordController = TextEditingController().obs;
  final confirmPasswordController = TextEditingController().obs;
  var isRegisterLoading = false.obs;
  var obscureRegisterPassword = true.obs;
  var obscureConfirmPassword = true.obs;

  UserModel? currentUser;

  @override
  void onInit() {
    super.onInit();
    checkAuthStatus();
  }

  @override
  void onClose() {
    super.onClose();
  }

  void checkAuthStatus() {
    currentUser = UserRepository().getCurrentUser();
  }

  // Login Methods
  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  Future<void> login() async {
    if (!loginFormKey.currentState!.validate()) return;

    isLoading.value = true;

    try {
      final user = await _userRepository.login(
        email: emailController.value.text.trim(),
        password: passwordController.value.text.trim(),
      );

      isLoading.value = false;

      Get.snackbar(
        'Success',
        'Welcome back, ${user.name}!',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      Get.offAllNamed(Routes.HOME);
    } catch (e) {
      isLoading.value = false;
      Get.snackbar(
        'Login Failed',
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );
    }
  }

  // Register Methods
  void toggleRegisterPasswordVisibility() {
    obscureRegisterPassword.value = !obscureRegisterPassword.value;
  }

  void toggleConfirmPasswordVisibility() {
    obscureConfirmPassword.value = !obscureConfirmPassword.value;
  }

  Future<void> register() async {
    if (!registerFormKey.currentState!.validate()) return;

    isRegisterLoading.value = true;

    try {
      final user = await _userRepository.register(
        name: nameController.value.text,
        email: registerEmailController.value.text,
        password: registerPasswordController.value.text,
      );

      isRegisterLoading.value = false;

      Get.snackbar(
        'Success',
        'Account created successfully! Please login ${user.name}.',
        backgroundColor: Colors.green,
        colorText: const Color.fromARGB(255, 212, 154, 154),
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );
      switchToLogin();
    } catch (e, st) {
      isRegisterLoading.value = false;
      print(e.toString());
      print(st.toString());
      Get.snackbar(
        'Registration Failed',
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );
    }
  }

  void resetRegisterForm() {
    registerFormKey.currentState?.reset();

    nameController.value.clear();
    registerEmailController.value.clear();
    registerPasswordController.value.clear();
    confirmPasswordController.value.clear();

    FocusManager.instance.primaryFocus?.unfocus();
  }

  void switchToRegister() {
    Get.toNamed(Routes.REGISTER);
  }

  void switchToLogin() {
    Get.offNamed(Routes.LOGIN);
  }

  // Logout
  Future<void> logout() async {
    // Clear all controllers
    emailController.value.clear();
    passwordController.value.clear();
    nameController.value.clear();
    registerEmailController.value.clear();
    registerPasswordController.value.clear();
    confirmPasswordController.value.clear();
    try {
      await _userRepository.logout();
      isLoading.value = false;

      // Navigate to login
      Get.offAllNamed(Routes.LOGIN);

      Get.snackbar(
        'Logged Out',
        'You have been logged out successfully.',
        backgroundColor: Colors.blue,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      isLoading.value = false;
      Get.snackbar(
        'Error',
        'Failed to logout. Please try again.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // Validation Helpers
  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != registerPasswordController.value.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }
    if (value.length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  String? validateLoginEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  // Get current user (for Home screen)
  UserModel? getCurrentUser() {
    return _userRepository.getCurrentUser();
  }
}
