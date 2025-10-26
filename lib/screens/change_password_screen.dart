import 'package:SusTrack/services/firebase_service.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

// screen for changing user password
class ChangePasswordScreen extends StatefulWidget {
  // route name for navigation
  static String routeName = '/change-password';

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  // firebase service instance for auth operations
  final FirebaseService fbService = GetIt.instance<FirebaseService>();

  // key to identify the form for validation
  final _formKey = GlobalKey<FormState>();

  // controllers for password input fields
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // loading state while password is being changed
  bool _isLoading = false;

  // flags to toggle password visibility
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  // colors used in the screen
  final Color greenColor = const Color(0xFF0D5127);
  final Color lightGreen = const Color(0xFFA0D0A8);

  // function to handle password change after validation
  void _changePassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // call service to change password
      await fbService.changePassword(_newPasswordController.text.trim());

      // show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password changed successfully, please re-login!')),
      );

      // navigate to login screen after password change
      Navigator.pushReplacementNamed(context, '/login');
    } on FirebaseAuthException catch (e) {
      // show error message if something goes wrong
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? 'Something went wrong!')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    // dispose controllers to free resources
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // app bar with back button and title
      appBar: AppBar(
        backgroundColor: greenColor,
        elevation: 0,
        title: const Text(
          'Change Password',
          style: TextStyle(color: Colors.white),  // white text color for title
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white), // white back arrow
          onPressed: () {
            // navigate back to settings screen on back press
            Navigator.pushReplacementNamed(context, '/settings');
          },
        ),
      ),
      body: Stack(
        children: [
          // background image filling entire screen
          Positioned.fill(
            child: Image.asset(
              'assets/images/background.png',
              fit: BoxFit.cover,
            ),
          ),
          SafeArea(
            child: Center(
              child: Container(
                // constrain width on wider screens
                constraints: const BoxConstraints(maxWidth: 400),
                margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: lightGreen,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 6,
                      offset: Offset(2, 4),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // input field for new password
                      TextFormField(
                        controller: _newPasswordController,
                        obscureText: _obscureNewPassword,
                        keyboardType: TextInputType.visiblePassword,
                        decoration: InputDecoration(
                          hintText: 'New Password',
                          prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF0D5127)),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureNewPassword ? Icons.visibility_off : Icons.visibility,
                              color: greenColor,
                            ),
                            // toggle password visibility
                            onPressed: () {
                              setState(() {
                                _obscureNewPassword = !_obscureNewPassword;
                              });
                            },
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        // validate that password is not empty and long enough
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your new password.';
                          } else if (value.length < 6) {
                            return 'Password must be at least 6 characters.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      // input field for confirming new password
                      TextFormField(
                        controller: _confirmPasswordController,
                        obscureText: _obscureConfirmPassword,
                        keyboardType: TextInputType.visiblePassword,
                        decoration: InputDecoration(
                          hintText: 'Confirm New Password',
                          prefixIcon: const Icon(Icons.lock, color: Color(0xFF0D5127)),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                              color: greenColor,
                            ),
                            // toggle confirm password visibility
                            onPressed: () {
                              setState(() {
                                _obscureConfirmPassword = !_obscureConfirmPassword;
                              });
                            },
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        // validate that confirmation matches new password
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please confirm your new password.';
                          }
                          if (value != _newPasswordController.text) {
                            return 'Passwords do not match.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 30),
                      // show loading spinner or submit button depending on loading state
                      _isLoading
                          ? const CircularProgressIndicator(color: Color(0xFF0D5127))
                          : SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.check, color: Colors.white),
                                label: const Text(
                                  'Change Password',
                                  style: TextStyle(color: Colors.white),
                                ),
                                onPressed: _changePassword,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: greenColor,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 6,
                                ),
                              ),
                            ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
