import 'package:SusTrack/services/firebase_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

class ForgotPasswordScreen extends StatelessWidget {
  static String routeName = '/reset';

  // Inject FirebaseService instance using GetIt
  final FirebaseService fbService = GetIt.instance<FirebaseService>();

  // Form key to validate and save form state
  final _formKey = GlobalKey<FormState>();

  // Variable to hold the user's email input
  String? email;

  // Function to handle password reset logic
  void reset(BuildContext context) async {
    // Validate form inputs
    bool isValid = _formKey.currentState!.validate();
    if (isValid) {
      // Save form state to get the email value
      _formKey.currentState!.save();

      print('Sending reset for: $email'); // Debug print

      try {
        // Call FirebaseService to send password reset email
        await fbService.forgotPassword(email);
        // Dismiss keyboard
        FocusScope.of(context).unfocus();
        // Show success snackbar message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please check your email to reset your password!'),
          ),
        );
      } on FirebaseAuthException catch (e) {
        // Show error snackbar with FirebaseAuthException message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? 'Something went wrong')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Background stack with leaf images on bottom corners for decoration
      body: Stack(
        children: [
          Positioned(
            bottom: 0,
            left: 0,
            child: Image.asset('assets/images/leaf_left.png', width: 100),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Image.asset('assets/images/leaf_right.png', width: 100),
          ),
          // Main form content with padding
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 550), // Limit max width on larger screens
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      // Makes sure the content scrolls if viewport is too small
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: constraints.maxHeight),
                        child: IntrinsicHeight(
                          child: Form(
                            key: _formKey, // Assign the form key
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Back button aligned left
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: IconButton(
                                    icon: Icon(Icons.arrow_back, size: 22),
                                    onPressed: () => Navigator.pop(context),
                                  ),
                                ),
                                SizedBox(height: 16),

                                // Screen title
                                Text(
                                  'Forgot Your Password?',
                                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                                ),
                                SizedBox(height: 12),

                                // Instruction text
                                Text(
                                  'No worries, just enter your email address and we’ll send you a link to reset your password.',
                                  style: TextStyle(fontSize: 14),
                                ),
                                SizedBox(height: 32),

                                // Email input field
                                TextFormField(
                                  style: TextStyle(fontSize: 14),
                                  decoration: InputDecoration(
                                    hintText: 'Email',
                                    filled: true,
                                    fillColor: Color(0xFFF4F8F2),
                                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(20),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                  keyboardType: TextInputType.emailAddress,
                                  validator: (value) {
                                    // Validate email is not empty and contains '@'
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter your email address.';
                                    } else if (!value.contains('@')) {
                                      return 'Please enter a valid email address.';
                                    }
                                    return null;
                                  },
                                  onSaved: (value) {
                                    // Save trimmed email to variable
                                    email = value?.trim();
                                  },
                                ),
                                SizedBox(height: 32),

                                // Reset button
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Color(0xFF0D5127), // Dark green background
                                    padding: EdgeInsets.symmetric(vertical: 18),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'RESET MY PASSWORD',
                                      style: TextStyle(color: Colors.white, fontSize: 15),
                                    ),
                                  ),
                                  onPressed: () => reset(context), // Trigger reset on press
                                ),

                                // Spacer to push content up if there's extra space
                                Expanded(child: Container()),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
