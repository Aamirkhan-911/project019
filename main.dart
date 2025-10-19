import 'package:flutter/material.dart';

// The main entry point for the application.
void main() {
  runApp(const MyApp());
}

// A simple data model class to hold user profile information.
// Using a class like this makes it easier to pass user data around the app.
class UserModel {
  String name;
  String email;
  String phone;
  String bio;

  UserModel({
    required this.name,
    required this.email,
    required this.phone,
    required this.bio,
  });
}

// The root widget of the application.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'User Profile Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.teal,
        // Define a clean, consistent theme for the app.
        scaffoldBackgroundColor: Colors.grey.shade100,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
        ),
      ),
      // The app starts with the ProfilePage.
      home: const ProfilePage(),
    );
  }
}

// --------------------------------------
// 1. PROFILE DISPLAY SCREEN
// --------------------------------------
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // --- STATE ---
  // We start with some dummy data for our user.
  // In a real app, this would be fetched from a server or local storage.
  late UserModel _user;

  @override
  void initState() {
    super.initState();
    // Initialize the dummy user data.
    _user = UserModel(
      name: 'Aamir khan',
      email: 'amerkhan@example.com',
      phone: '+1 234 567 890',
      bio: 'An amazing Flutter developer and tech enthusiast. Loves to build beautiful and functional mobile apps.',
    );
  }

  // --- NAVIGATION ---
  // This function navigates to the EditProfilePage and waits for a result.
  void _navigateToEditProfile() async {
    // We use `await` to wait for the EditProfilePage to be closed.
    // The result will be the updated UserModel if changes were saved.
    final updatedUser = await Navigator.push(
      context,
      MaterialPageRoute(
        // We pass the current user data to the edit screen.
        builder: (context) => EditProfilePage(currentUser: _user),
      ),
    );

    // If the edit screen returned an updated user, we update our state.
    if (updatedUser != null) {
      setState(() {
        _user = updatedUser;
      });
      // Show a confirmation message (Bonus Feature).
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1a. Profile Picture
            const Center(
              child: CircleAvatar(
                radius: 60,
                // Using a placeholder image from a URL.
                backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=12'),
                backgroundColor: Colors.transparent,
              ),
            ),
            const SizedBox(height: 24),

            // 1b. User Info Section
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildInfoRow(Icons.person_outline, 'Name', _user.name),
                    _buildInfoRow(Icons.email_outlined, 'Email', _user.email),
                    _buildInfoRow(Icons.phone_outlined, 'Phone', _user.phone),
                    _buildInfoRow(Icons.description_outlined, 'Bio', _user.bio),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // 2. Edit Profile Button
            ElevatedButton(
              onPressed: _navigateToEditProfile,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Edit Profile', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }

  // Helper widget to build a consistent row for displaying user info.
  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.teal, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------
// 3. EDIT PROFILE SCREEN
// --------------------------------------
class EditProfilePage extends StatefulWidget {
  final UserModel currentUser;

  const EditProfilePage({super.key, required this.currentUser});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  // A GlobalKey to manage the form's state, used for validation.
  final _formKey = GlobalKey<FormState>();

  // Controllers to manage the text in the input fields.
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _bioController;

  @override
  void initState() {
    super.initState();
    // Pre-fill the controllers with the current user's data.
    _nameController = TextEditingController(text: widget.currentUser.name);
    _emailController = TextEditingController(text: widget.currentUser.email);
    _phoneController = TextEditingController(text: widget.currentUser.phone);
    _bioController = TextEditingController(text: widget.currentUser.bio);
  }

  @override
  void dispose() {
    // Clean up the controllers when the widget is removed from the tree.
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  // --- SAVE CHANGES LOGIC ---
  void _saveChanges() {
    // First, validate the form. If it's not valid, do nothing.
    if (_formKey.currentState!.validate()) {
      // Create a new UserModel with the updated data from the controllers.
      final updatedUser = UserModel(
        name: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        bio: _bioController.text,
      );

      // Close the EditProfilePage and send the updatedUser object back
      // to the ProfilePage.
      Navigator.pop(context, updatedUser);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey, // Assign the key to the form.
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Form fields with validation.
              _buildTextFormField(
                controller: _nameController,
                labelText: 'Full Name',
                icon: Icons.person,
              ),
              const SizedBox(height: 20),
              _buildTextFormField(
                controller: _emailController,
                labelText: 'Email',
                icon: Icons.email,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  // Email format validation.
                  if (value == null || value.isEmpty) {
                    return 'Please enter an email';
                  }
                  if (!RegExp(r'\S+@\S+\.\S+').hasMatch(value)) {
                    return 'Please enter a valid email address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              _buildTextFormField(
                controller: _phoneController,
                labelText: 'Phone Number',
                icon: Icons.phone,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 20),
              _buildTextFormField(
                controller: _bioController,
                labelText: 'Bio',
                icon: Icons.description,
                maxLines: 4, // Make this a multi-line field.
              ),
              const SizedBox(height: 32),

              // "Save Changes" button.
              ElevatedButton(
                onPressed: _saveChanges,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Save Changes', style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper widget for building consistent form fields.
  Widget _buildTextFormField({
    required TextEditingController controller,
    required String labelText,
    required IconData icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: labelText,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
      ),
      // Use the provided validator, or a default one for non-empty fields.
      validator: validator ??
              (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your $labelText';
            }
            return null;
          },
    );
  }
}

