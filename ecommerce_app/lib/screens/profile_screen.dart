import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // 1. Get Firebase instances
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final User? _currentUser = FirebaseAuth.instance.currentUser;

  // 2. Form key and controllers for changing password
  // These manage the text input fields for the password change form
  final _formKey = GlobalKey<FormState>();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // 3. State variable for loading
  // This controls the loading spinner on the "Change Password" button
  bool _isLoading = false;

  // 4. Clean up controllers
  // This prevents memory leaks by disposing of the text controllers when the widget is destroyed
  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // 1. This is the "Change Password" logic
  // This function handles the password change process using Firebase Auth
  Future<void> _changePassword() async {
    // 2. Validate the form
    // This checks that all fields are filled correctly and passwords match
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // 3. This is the Firebase command to update the password
      // Firebase Auth will securely update the user's password
      await _currentUser!.updatePassword(_newPasswordController.text);

      // 4. Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password changed successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      // Clear the fields after successful password change
      _formKey.currentState!.reset();
      _newPasswordController.clear();
      _confirmPasswordController.clear();

    } on FirebaseAuthException catch (e) {
      // 5. Handle errors
      // Firebase may reject password changes if the user's token is old (requires-recent-login)
      // This is a security feature to prevent unauthorized password changes
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to change password: ${e.message}'),
          backgroundColor: Colors.red,
        ),
      );
      print("Error changing password: ${e.code}");
      // e.code 'requires-recent-login' is a common error
      // This means the user's token is old.
      // You can prompt them to log out and log back in.
    } finally {
      // Always stop loading, even if an error occurred
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // 1. --- THIS IS THE LOGOUT BUTTON FIX ---
  // This fixes the "stuck screen" bug where the ProfileScreen stays visible after logout
  // When called, this signs the user out and clears the navigation stack
  Future<void> _signOut() async {
    // 2. Get the Navigator *before* the async call
    //    (This avoids a "don't use BuildContext" warning)
    final navigator = Navigator.of(context);
    
    // 3. This is your existing code
    //    Sign out the user from Firebase Auth
    await _auth.signOut();
    
    // 4. --- THIS IS THE FIX ---
    //    After signing out, pop all screens until we are
    //    back at the very first screen (which is our AuthWrapper).
    //    The AuthWrapper will then correctly show the LoginScreen.
    //    This prevents the ProfileScreen from staying on top of the navigation stack
    navigator.popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. User Info Section
            // Display the user's email address at the top of the screen
            Text(
              'Logged in as:',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              _currentUser?.email ?? 'Not logged in',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 16),

            // 2. Change Password Form
            // This section allows users to change their password
            Text(
              'Change Password',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  // 3. New Password Field
                  // This field captures the user's desired new password
                  TextFormField(
                    controller: _newPasswordController,
                    obscureText: true, // Hide the password as the user types
                    decoration:
                        const InputDecoration(labelText: 'New Password'),
                    validator: (value) {
                      // Validate that the password is not empty
                      if (value == null || value.isEmpty) {
                        return 'Please enter a password';
                      }
                      // Validate that the password is at least 6 characters (Firebase requirement)
                      if (value.length < 6) {
                        return 'Password must be at least 6 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  // 4. Confirm Password Field
                  // This field ensures the user typed their password correctly
                  TextFormField(
                    controller: _confirmPasswordController,
                    obscureText: true, // Hide the password as the user types
                    decoration:
                        const InputDecoration(labelText: 'Confirm Password'),
                    validator: (value) {
                      // Validate that the confirmation is not empty
                      if (value == null || value.isEmpty) {
                        return 'Please confirm your password';
                      }
                      // 5. Check if it matches the other field
                      // This is the key validation: passwords must match
                      if (value != _newPasswordController.text) {
                        return 'Passwords do not match';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // 6. "Change Password" Button
            // This button triggers the password change process
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              // Disable the button while processing to prevent multiple submissions
              onPressed: _isLoading ? null : _changePassword,
              child: _isLoading
                  ? const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    )
                  : const Text('Change Password'),
            ),
            
            const SizedBox(height: 40),
            const Divider(),
            const SizedBox(height: 20),

            // 7. The "Logout" Button
            // This button signs the user out and returns them to the login screen
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC143C), // Brand red
                foregroundColor: Colors.white,
              ),
              onPressed: _signOut,
              child: const Text('Log Out'),
            ),
          ],
        ),
      ),
    );
  }
}

