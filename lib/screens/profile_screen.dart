
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

import '../models/user_profile.dart';
import '../providers/profile_provider.dart';
import 'order_history_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  String imagePath = '';

  bool isEditing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final profile = context.read<ProfileProvider>().profile;

    if (profile != null && !isEditing) {
      loadFields(profile);
    }
  }

  void loadFields(UserProfile profile) {
    nameController.text = profile.name;
    emailController.text = profile.email;
    phoneController.text = profile.phone;
    addressController.text = profile.address;

    imagePath = profile.imagePath;
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();

    final image = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (image == null) return;

    final directory = await getApplicationDocumentsDirectory();

    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}_${path.basename(image.path)}';

    final savedImage = await File(image.path).copy(
      path.join(directory.path, fileName),
    );

    setState(() {
      imagePath = savedImage.path;
    });
  }

  Future<void> saveProfile() async {

    if (nameController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Name and email are required'),
        ),
      );

      return;
    }

    final profile = UserProfile(
      name: nameController.text.trim(),
      email: emailController.text.trim(),
      phone: phoneController.text.trim(),
      address: addressController.text.trim(),
      imagePath: imagePath,
    );

    await context.read<ProfileProvider>().saveProfile(profile);

    if (!mounted) return;

    setState(() {
      isEditing = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile saved successfully!'),
      ),
    );
  }

  Widget profileImage() {
    final hasImage = imagePath.isNotEmpty &&
        File(imagePath).existsSync();

    return CircleAvatar(
      radius: 55,
      backgroundColor: Colors.green.shade100,
      backgroundImage: hasImage
          ? FileImage(File(imagePath))
          : null,
      child: !hasImage
          ? const Icon(
        Icons.person,
        color: Colors.green,
        size: 55,
      )
          : null,
    );
  }

  Widget buildField(
      String label,
      TextEditingController controller,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget buildProfileDetails(UserProfile profile) {
    return Column(
      children: [

        profileImage(),

        const SizedBox(height: 15),

        Text(
          profile.name,
          style: const TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 25),

        detailTile(
          Icons.email,
          'Email',
          profile.email,
        ),

        detailTile(
          Icons.phone,
          'Phone',
          profile.phone,
        ),

        detailTile(
          Icons.location_on,
          'Address',
          profile.address,
        ),

        const SizedBox(height: 20),

        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            onPressed: () {
              setState(() {
                loadFields(profile);
                isEditing = true;
              });
            },
            icon: const Icon(Icons.edit),
            label: const Text('Edit Profile'),
          ),
        ),
      ],
    );
  }

  Widget detailTile(
      IconData icon,
      String title,
      String value,
      ) {
    return Card(
      color: Colors.white,
      child: ListTile(
        leading: Icon(
          icon,
          color: Colors.green,
        ),
        title: Text(title),
        subtitle: Text(
          value.isEmpty ? 'Not provided' : value,
        ),
      ),
    );
  }

  Widget buildEditForm() {
    return Column(
      children: [

        GestureDetector(
          onTap: pickImage,
          child: profileImage(),
        ),

        const SizedBox(height: 10),

        const Text('Tap image to change profile photo'),

        const SizedBox(height: 25),

        buildField('Full Name', nameController),
        buildField('Email', emailController),
        buildField('Phone', phoneController),
        buildField('Address', addressController),

        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: saveProfile,
            child: const Text('Save Profile'),
          ),
        ),

        const SizedBox(height: 10),

        TextButton(
          onPressed: () {
            final profile = context
                .read<ProfileProvider>()
                .profile;

            setState(() {
              if (profile != null) {
                loadFields(profile);
              }

              isEditing = false;
            });
          },
          child: const Text('Cancel'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {

    final profile = context.watch<ProfileProvider>().profile;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            if (profile == null && !isEditing) ...[
              const Icon(
                Icons.person_add_alt_1,
                size: 80,
                color: Colors.green,
              ),

              const SizedBox(height: 15),

              const Text('No profile found'),

              const SizedBox(height: 15),

              ElevatedButton(
                onPressed: () {
                  setState(() {
                    isEditing = true;
                  });
                },
                child: const Text('Create Profile'),
              ),
            ],

            if (profile != null && !isEditing)
              buildProfileDetails(profile),

            if (isEditing)
              buildEditForm(),

            const SizedBox(height: 30),

            // Order History
            Card(
              color: Colors.white,
              child: ListTile(
                leading: const Icon(
                  Icons.shopping_bag,
                  color: Colors.green,
                ),
                title: const Text(
                  'My Order History',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: const Text(
                  'View your previous orders',
                ),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                      const OrderHistoryScreen(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
