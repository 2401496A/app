import 'dart:async';
import 'package:SusTrack/services/firebase_service.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

class VerifyEmailScreen extends StatefulWidget {
  static String routeName = '/verify-email';

  @override
  _VerifyEmailScreenState createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  // Inject FirebaseService instance via GetIt for easy access
  final FirebaseService fbService = GetIt.instance<FirebaseService>();

  // Tracks if the user's email has been verified
  bool isEmailVerified = false;

  // Tracks if a verification email is currently being sent (for loading UI)
  bool isSendingVerification = false;

  // Timer to periodically check verification status
  Timer? timer;

  @override
  void initState() {
    super.initState();

    // Initialize isEmailVerified from Firebase user data
    isEmailVerified = fbService.getCurrentUser()?.emailVerified ?? false;

    // If email is not verified yet, send verification email and start polling
    if (!isEmailVerified) {
      sendVerificationEmail();

      // Poll every 3 seconds to check if user has verified their email
      timer = Timer.periodic(Duration(seconds: 3), (_) async {
        final verified = await fbService.checkEmailVerified();
        if (verified) {
          // Stop polling once verified
          timer?.cancel();
          setState(() {
            isEmailVerified = true;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    // Cancel timer when widget is disposed to prevent memory leaks
    timer?.cancel();
    super.dispose();
  }

  // Sends a verification email and manages loading state + snackbar notifications
  Future<void> sendVerificationEmail() async {
    setState(() => isSendingVerification = true);
    try {
      await fbService.sendEmailVerification();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Verification email sent. Please check your inbox.')),
      );
    } catch (e) {
      // Show error snackbar if sending fails
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send verification email: $e')),
      );
    }
    setState(() => isSendingVerification = false);
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFFD9E5D4); // Soft background color
    const buttonColor = Color(0xFF0D5127); // Dark green button color

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Stack(
        children: [
          // Decorative leaf images positioned at bottom corners (optional)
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

          // Main content centered with scroll in case of small devices
          Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 500),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Back arrow button aligned to start
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          IconButton(
                            icon: Icon(Icons.arrow_back),
                            onPressed: () {
                              // Navigate back to root (or login) screen
                              Navigator.pushReplacementNamed(context, '/login');

                            },
                          ),
                        ],
                      ),
                      SizedBox(height: 12),

                      // Page title
                      Text(
                        'Verify Your Email',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 60),

                      // Show different UI based on verification state
                      if (isEmailVerified) ...[
                        // Verified state: show green check and continue button
                        Icon(Icons.check_circle, color: Colors.green[700], size: 100),
                        SizedBox(height: 24),
                        Text(
                          'Your email has been verified!',
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 40),
                        ElevatedButton(
                          onPressed: () {
                            // Navigate to home screen on continue
                            Navigator.pushReplacementNamed(context, '/home');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: buttonColor,
                            padding: EdgeInsets.symmetric(vertical: 20),
                            minimumSize: Size(double.infinity, 60),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          child: Text(
                            'CONTINUE TO HOME',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ] else ...[
                        // Not verified state: instructions + resend button or loading spinner
                        Text(
                          'A verification email has been sent to your email address.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 18),
                        ),
                        SizedBox(height: 40),
                        isSendingVerification
                            ? CircularProgressIndicator() // Show loading spinner when sending email
                            : ElevatedButton.icon(
                                icon: Icon(Icons.email, color: Colors.white),
                                label: Text(
                                  'Resend Verification Email',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                onPressed: sendVerificationEmail, // Resend email on press
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: buttonColor,
                                  padding: EdgeInsets.symmetric(vertical: 20),
                                  minimumSize: Size(double.infinity, 60),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                ),
                              ),
                      ],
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
