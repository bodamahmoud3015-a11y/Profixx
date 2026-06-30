import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:profix/Techincal/Auth/Login/Screen/LoginScreenTechical.dart';
import 'package:profix/Techincal/Auth/Register/Model/RegisterRequestTechincal.dart';
import 'package:profix/Techincal/Auth/Register/Screen/BottomCircleClipper.dart'
    show BottomCircleClipper;
import 'package:profix/Techincal/Auth/Register/Services/RegisterServiceTechical.dart';

import '../../../Techical Type/Model/TechnicianType.dart';
import '../../../Techical Type/Service/TechnicianTypeService.dart';

class RegisterScreenTechincal extends StatefulWidget {
  const RegisterScreenTechincal({super.key});

  @override
  State<RegisterScreenTechincal> createState() =>
      _RegisterScreenTechincalState();
}

class _RegisterScreenTechincalState extends State<RegisterScreenTechincal> {
  int _currentStep = 1;

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _countryController = TextEditingController();

  double? _latitude;
  double? _longitude;
  bool _isFetchingLocation = false;
  String? _locationStatus;

  List<TechnicianType> _availableTypes = [];
  bool _isLoadingTypes = false;
  TechnicianType? _selectedType;

  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchTechnicianTypes();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  Future<void> _fetchTechnicianTypes() async {
    setState(() => _isLoadingTypes = true);
    try {
      final types = await TechnicianTypeService.fetchAll();
      setState(() => _availableTypes = types);
    } catch (e) {
      print('[RegisterScreen] Failed to load technician types → $e');
    } finally {
      if (mounted) setState(() => _isLoadingTypes = false);
    }
  }

  Future<void> _fetchLocation() async {
    setState(() {
      _isFetchingLocation = true;
      _locationStatus = null;
      _errorMessage = null;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _locationStatus = 'Location service is disabled. Please enable GPS.';
          _isFetchingLocation = false;
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _locationStatus = 'Location permission denied.';
            _isFetchingLocation = false;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _locationStatus =
              'Location permission permanently denied. Please enable from settings.';
          _isFetchingLocation = false;
        });
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _locationStatus = 'Location detected';
        _isFetchingLocation = false;
      });
    } catch (e) {
      setState(() {
        _locationStatus = 'Failed to get location: $e';
        _isFetchingLocation = false;
      });
    }
  }

  bool _validateStep1() {
    if (_nameController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty ||
        _passwordController.text.trim().isEmpty) {
      setState(() => _errorMessage = 'Please fill in all fields');
      return false;
    }
    if (!_emailController.text.contains('@')) {
      setState(() => _errorMessage = 'Please enter a valid email');
      return false;
    }
    if (_passwordController.text.trim().length < 6) {
      setState(() => _errorMessage = 'Password must be at least 6 characters');
      return false;
    }
    return true;
  }

  bool _validateStep2() {
    if (_phoneController.text.trim().isEmpty ||
        _addressController.text.trim().isEmpty ||
        _cityController.text.trim().isEmpty ||
        _countryController.text.trim().isEmpty) {
      setState(() => _errorMessage = 'Please fill in all fields');
      return false;
    }
    if (_selectedType == null) {
      setState(() => _errorMessage = 'Please select your specialization');
      return false;
    }
    if (_latitude == null || _longitude == null) {
      setState(() => _errorMessage = 'Please detect your location first');
      return false;
    }
    return true;
  }

  void _goToStep2() {
    setState(() => _errorMessage = null);
    if (_validateStep1()) setState(() => _currentStep = 2);
  }

  Future<void> _handleRegister() async {
    setState(() => _errorMessage = null);
    if (!_validateStep2()) return;

    setState(() => _isLoading = true);

    try {
      final technicianType = _selectedType;

      final request = RegisterRequestTechincal(
        userName: _nameController.text.trim(),
        fullName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        city: _cityController.text.trim(),
        country: _countryController.text.trim(),
        latitude: _latitude!,
        longitude: _longitude!,
        technicianTypeId: technicianType!.id,
        profileImage: null,
      );

      final response = await RegisterServiceTechical.register(request);
      print('[RegisterScreen] Done → ${response.message}');

      if (mounted) _showSuccessDialog();
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Icon(
          Icons.check_circle,
          color: Color(0xFF1A3D8F),
          size: 56,
        ),
        content: const Text(
          'Account created successfully!',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1A3D8F),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            ),
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreenTechincal()),
              );
            },
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 217, 218, 220),
      body: SingleChildScrollView(
        child: Column(
          children: [
            ClipPath(
              clipper: BottomCircleClipper(),
              child: SizedBox(
                width: screenWidth,
                height: screenHeight * 0.44,
                child: Image.asset(
                  'assets/image/ph1.png',
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                ),
              ),
            ),

            Transform.translate(
              offset: const Offset(0, 45),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(35),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(35),
                        color: Colors.white.withOpacity(0.15),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.45),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 25,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 24,
                        ),
                        child: Column(
                          children: [
                            const SizedBox(height: 10),

                            const Text(
                              'Create your account',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF1A3D8F),
                              ),
                            ),

                            const SizedBox(height: 14),

                            _buildStepIndicator(),

                            const SizedBox(height: 20),

                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              transitionBuilder: (child, anim) =>
                                  SlideTransition(
                                    position: Tween<Offset>(
                                      begin: const Offset(1, 0),
                                      end: Offset.zero,
                                    ).animate(anim),
                                    child: child,
                                  ),
                              child: _currentStep == 1
                                  ? _buildStep1(key: const ValueKey(1))
                                  : _buildStep2(key: const ValueKey(2)),
                            ),

                            if (_errorMessage != null) ...[
                              const SizedBox(height: 12),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade50,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: Colors.red.shade200,
                                  ),
                                ),
                                child: Text(
                                  _errorMessage!,
                                  style: TextStyle(
                                    color: Colors.red.shade700,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],

                            const SizedBox(height: 24),

                            SizedBox(
                              width: 180,
                              height: 52,
                              child: ElevatedButton(
                                onPressed: _isLoading
                                    ? null
                                    : (_currentStep == 1
                                          ? _goToStep2
                                          : _handleRegister),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF1A3D8F),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                                child: _isLoading
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2.5,
                                        ),
                                      )
                                    : Text(
                                        _currentStep == 1
                                            ? 'Next →'
                                            : 'Sign up',
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            if (_currentStep == 2)
                              TextButton.icon(
                                onPressed: () => setState(() {
                                  _currentStep = 1;
                                  _errorMessage = null;
                                }),
                                icon: const Icon(
                                  Icons.arrow_back,
                                  size: 16,
                                  color: Color(0xFF1A3D8F),
                                ),
                                label: const Text(
                                  'Back',
                                  style: TextStyle(
                                    color: Color(0xFF1A3D8F),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),

                            if (_currentStep == 1) ...[
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text(
                                    'You have an account ',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      color: Color(0xFF555555),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const LoginScreenTechincal(),
                                      ),
                                    ),
                                    child: const Text(
                                      'Sign in',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        color: Color(0xFF1A3D8F),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              GestureDetector(
                                onTap: () => print('Reset identity tapped'),
                                child: const Text(
                                  'Reset identify',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    color: Color(0xFF1A3D8F),
                                    fontWeight: FontWeight.w600,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ],

                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _stepDot(1),
        Container(
          width: 40,
          height: 2,
          color: _currentStep == 2
              ? const Color(0xFF1A3D8F)
              : const Color(0xFFCCCCCC),
        ),
        _stepDot(2),
      ],
    );
  }

  Widget _stepDot(int step) {
    final isActive = _currentStep >= step;
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive ? const Color(0xFF1A3D8F) : const Color(0xFFDDDDDD),
      ),
      child: Center(
        child: Text(
          '$step',
          style: TextStyle(
            color: isActive ? Colors.white : const Color(0xFF888888),
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildStep1({Key? key}) {
    return Column(
      key: key,
      children: [
        _buildTextField(
          controller: _nameController,
          hint: 'name',
          keyboardType: TextInputType.name,
          prefixIcon: Icons.person_outline,
        ),
        const SizedBox(height: 14),
        _buildTextField(
          controller: _emailController,
          hint: 'email',
          keyboardType: TextInputType.emailAddress,
          prefixIcon: Icons.email_outlined,
        ),
        const SizedBox(height: 14),
        _buildTextField(
          controller: _passwordController,
          hint: 'create password',
          obscure: _obscurePassword,
          prefixIcon: Icons.lock_outline,
          suffix: IconButton(
            icon: Icon(
              _obscurePassword
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: const Color(0xFF1A3D8F),
              size: 20,
            ),
            onPressed: () =>
                setState(() => _obscurePassword = !_obscurePassword),
          ),
        ),
      ],
    );
  }

  Widget _buildStep2({Key? key}) {
    return Column(
      key: key,
      children: [
        _buildTextField(
          controller: _phoneController,
          hint: 'phone number',
          keyboardType: TextInputType.phone,
          prefixIcon: Icons.phone_outlined,
        ),
        const SizedBox(height: 14),
        _buildTextField(
          controller: _addressController,
          hint: 'address',
          keyboardType: TextInputType.streetAddress,
          prefixIcon: Icons.home_outlined,
        ),
        const SizedBox(height: 14),
        _buildTextField(
          controller: _cityController,
          hint: 'city',
          prefixIcon: Icons.location_city_outlined,
        ),
        const SizedBox(height: 14),
        _buildTextField(
          controller: _countryController,
          hint: 'country',
          prefixIcon: Icons.flag_outlined,
        ),

        const SizedBox(height: 14),

        // ====== Specialization (Select only) ======
        if (_isLoadingTypes)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white.withOpacity(0.35)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<TechnicianType>(
                isExpanded: true,
                hint: const Text('اختر التخصص'),
                value: _selectedType,
                icon: const Icon(
                  Icons.keyboard_arrow_down,
                  color: Color(0xFF1A3D8F),
                ),
                items: _availableTypes
                    .map(
                      (type) =>
                          DropdownMenuItem(value: type, child: Text(type.name)),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedType = value;
                  });
                },
              ),
            ),
          ),

        if (_selectedType != null) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 16),
                const SizedBox(width: 8),
                Text(
                  'تم اختيار: ${_selectedType!.name}',
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 18),

        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton.icon(
            onPressed: _isFetchingLocation ? null : _fetchLocation,
            style: OutlinedButton.styleFrom(
              side: BorderSide(
                color: _latitude != null
                    ? Colors.green
                    : const Color(0xFF1A3D8F),
                width: 1.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              backgroundColor: Colors.white,
            ),
            icon: _isFetchingLocation
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF1A3D8F),
                    ),
                  )
                : Icon(
                    _latitude != null ? Icons.location_on : Icons.my_location,
                    color: _latitude != null
                        ? Colors.green
                        : const Color(0xFF1A3D8F),
                    size: 20,
                  ),
            label: Text(
              _isFetchingLocation
                  ? 'Detecting location...'
                  : _latitude != null
                  ? 'Location detected ✓'
                  : 'Detect my location',
              style: TextStyle(
                color: _latitude != null
                    ? Colors.green
                    : const Color(0xFF1A3D8F),
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ),
        ),

        if (_locationStatus != null) ...[
          const SizedBox(height: 8),
          Text(
            _locationStatus!,
            style: TextStyle(
              fontSize: 12,
              color: _latitude != null
                  ? Colors.green.shade700
                  : Colors.orange.shade700,
            ),
            textAlign: TextAlign.center,
          ),
        ],

        if (_latitude != null && _longitude != null) ...[
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.pin_drop, size: 14, color: Colors.green),
                const SizedBox(width: 6),
                Text(
                  'Lat: ${_latitude!.toStringAsFixed(5)}  '
                  'Lng: ${_longitude!.toStringAsFixed(5)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.green,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    bool obscure = false,
    IconData? prefixIcon,
    Widget? suffix,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscure,
      style: const TextStyle(
        fontSize: 15,
        color: Color(0xFF333333),
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.black.withOpacity(0.45)),

        filled: true,
        fillColor: Colors.white.withOpacity(0.18),

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 16,
        ),

        prefixIcon: prefixIcon != null
            ? Icon(
                prefixIcon,
                color: const Color(0xFF1A3D8F).withOpacity(.7),
                size: 20,
              )
            : null,

        suffixIcon: suffix,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide(
            color: Colors.white.withOpacity(0.35),
            width: 1.2,
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(color: Color(0xFF1A3D8F), width: 1.8),
        ),

        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
      ),
    );
  }
}
