import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import 'home_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  String _selectedRole = 'user'; // Default role

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _register() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    String name = _nameController.text.trim();
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();
    String phone = _phoneController.text.trim();
    String location = _locationController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty || phone.isEmpty || location.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    bool success = await authProvider.signUp(
      name: name,
      email: email,
      password: password,
      phone: phone,
      role: _selectedRole,
      location: location,
    );

    if (success) {
      if (!mounted) return;
      // Navigate to Home or specific dashboard
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registration failed.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Create Account',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              
              // Role Selection
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ChoiceChip(
                    label: const Text('Donor'),
                    selected: _selectedRole == 'user',
                    onSelected: (selected) {
                      setState(() => _selectedRole = 'user');
                    },
                  ),
                  ChoiceChip(
                    label: const Text('NGO'),
                    selected: _selectedRole == 'ngo',
                    onSelected: (selected) {
                      setState(() => _selectedRole = 'ngo');
                    },
                  ),
                  ChoiceChip(
                    label: const Text('Volunteer'),
                    selected: _selectedRole == 'volunteer',
                    onSelected: (selected) {
                      setState(() => _selectedRole = 'volunteer');
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              
              CustomTextField(
                controller: _nameController,
                hintText: 'Full Name / NGO Name',
              ),
              CustomTextField(
                controller: _emailController,
                hintText: 'Email',
                keyboardType: TextInputType.emailAddress,
              ),
              CustomTextField(
                controller: _phoneController,
                hintText: 'Phone Number',
                keyboardType: TextInputType.phone,
              ),
              CustomTextField(
                controller: _locationController,
                hintText: 'Location (City, Area)',
              ),
              CustomTextField(
                controller: _passwordController,
                hintText: 'Password',
                isPassword: true,
              ),
              
              const SizedBox(height: 30),
              CustomButton(
                text: 'Register',
                isLoading: authProvider.isLoading,
                onPressed: _register,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
