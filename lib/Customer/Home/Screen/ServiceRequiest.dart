import 'dart:io';
import 'dart:ui';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as latlng;
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:profix/Customer/Home/Models/ServiceRequestModel.dart';
import 'package:profix/Customer/Home/Services/HomeServiceRequestApi.dart';
import 'package:profix/Customer/Home/Widget/LiquidGlass.dart';
import 'package:profix/Customer/Home/Widget/Palette.dart';
import 'package:flutter/material.dart';
import 'package:profix/Customer/Home/Widget/PulsingLocationDot.dart';

class CreateServiceRequestScreen extends StatefulWidget {
  const CreateServiceRequestScreen({super.key});

  @override
  State<CreateServiceRequestScreen> createState() =>
      _CreateServiceRequestScreenState();
}

class _CreateServiceRequestScreenState extends State<CreateServiceRequestScreen>
    with TickerProviderStateMixin {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  List<TechnicianTypeModel> _technicianTypes = [];
  TechnicianTypeModel? _selectedTechnicianType;
  bool _isLoadingTypes = true;
  String? _typesError;

  final MapController _mapController = MapController();
  Position? _currentPosition;
  bool _isLoadingLocation = true;
  String? _locationError;
  late AnimationController _pulseController;

  bool _letProfixChoose = false;

  String _priority = 'Normal';
  final List<String> _priorities = const ['Low', 'Normal', 'High', 'Urgent'];

  File? _pickedImage;
  final ImagePicker _imagePicker = ImagePicker();

  bool _isSubmitting = false;

  late AnimationController _entranceController;
  late Animation<double> _headerFade;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _headerFade = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOutCubic,
    );
    _entranceController.forward();

    _loadTechnicianTypes();
    _determineCurrentLocation();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _pulseController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  Future<void> _loadTechnicianTypes() async {
    setState(() {
      _isLoadingTypes = true;
      _typesError = null;
    });
    try {
      final types = await ServiceRequestApi.getTechnicianTypes();
      setState(() {
        _technicianTypes = types;
        _isLoadingTypes = false;
      });
    } catch (e) {
      setState(() {
        _typesError = 'Failed to load service types';
        _isLoadingTypes = false;
      });
    }
  }

  Future<void> _determineCurrentLocation() async {
    setState(() {
      _isLoadingLocation = true;
      _locationError = null;
    });
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _locationError = 'Please enable Location Services (GPS)';
          _isLoadingLocation = false;
        });
        return;
      }
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _locationError = 'Location access was denied';
            _isLoadingLocation = false;
          });
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _locationError =
              'Location access is permanently denied. Please enable it from Settings';
          _isLoadingLocation = false;
        });
        return;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      setState(() {
        _currentPosition = position;
        _isLoadingLocation = false;
      });
      try {
        _mapController.move(
          latlng.LatLng(position.latitude, position.longitude),
          16,
        );
      } catch (_) {}
    } catch (e) {
      setState(() {
        _locationError = 'Could not determine current location';
        _isLoadingLocation = false;
      });
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1600,
      );
      if (picked != null) setState(() => _pickedImage = File(picked.path));
    } catch (e) {
      _showSnackBar('Could not select the image');
    }
  }

  void _showImageSourceSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 45, sigmaY: 45),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.78),
                border: const Border(
                  top: BorderSide(color: Palette.glassLine, width: 0.5),
                ),
              ),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 36,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Palette.textFaint,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    _sheetTile(
                      icon: Icons.photo_camera_outlined,
                      label: 'Take Photo',
                      onTap: () {
                        Navigator.pop(context);
                        _pickImage(ImageSource.camera);
                      },
                    ),
                    _sheetTile(
                      icon: Icons.photo_library_outlined,
                      label: 'Choose from Library',
                      onTap: () {
                        Navigator.pop(context);
                        _pickImage(ImageSource.gallery);
                      },
                    ),
                    if (_pickedImage != null)
                      _sheetTile(
                        icon: Icons.delete_outline,
                        label: 'Remove Photo',
                        color: Palette.danger,
                        onTap: () {
                          Navigator.pop(context);
                          setState(() => _pickedImage = null);
                        },
                      ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _sheetTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? color,
  }) {
    return ListTile(
      leading: Icon(icon, color: color ?? Palette.textPrimary),
      title: Text(
        label,
        style: TextStyle(
          color: color ?? Palette.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  Future<void> _submitRequest() async {
    if (_titleController.text.trim().isEmpty) {
      _showSnackBar('Please enter a request title');
      return;
    }
    if (!_letProfixChoose && _selectedTechnicianType == null) {
      _showSnackBar(
        'Please choose a technician type or select "Let Profix Choose"',
      );
      return;
    }
    if (_descriptionController.text.trim().isEmpty) {
      _showSnackBar('Please describe the issue');
      return;
    }
    if (_currentPosition == null) {
      _showSnackBar('Location not detected yet, please try again');
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      final request = ServiceRequestModel(
        Title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        technicianTypeId: _letProfixChoose
            ? ''
            : (_selectedTechnicianType?.id ?? ''),
        latitude: _currentPosition!.latitude,
        longitude: _currentPosition!.longitude,
        priority: _priority,
        scheduledDate: DateTime.now(),
        imagePath: _pickedImage?.path,
      );
      final response = await ServiceRequestApi.createServiceRequestWithImage(
        request,
      );
      if (response.isSuccess) {
        _showSnackBar('Your request was created successfully');
      } else {
        _showSnackBar(
          response.message.isNotEmpty
              ? response.message
              : 'Something went wrong',
        );
      }
    } catch (e) {
      _showSnackBar('Failed to submit request: $e');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: Palette.textPrimary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Palette.bgTop,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Palette.bgTop, Palette.bgBottom],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -80,
              right: -60,
              child: _glowOrb(240, Palette.signal.withOpacity(0.10)),
            ),
            Positioned(
              top: 320,
              left: -80,
              child: _glowOrb(200, Palette.success.withOpacity(0.07)),
            ),
            Positioned(
              bottom: 140,
              right: -60,
              child: _glowOrb(220, Palette.signal.withOpacity(0.08)),
            ),

            SafeArea(
              bottom: false,
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: FadeTransition(
                      opacity: _headerFade,
                      child: _buildHeader(),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        _buildTechnicianTypesSection(),
                        const SizedBox(height: 16),
                        _buildChooseButtons(),
                        const SizedBox(height: 26),
                        _sectionLabel('Request Title', 'TITLE'),
                        const SizedBox(height: 12),
                        _buildTitleField(),
                        const SizedBox(height: 26),
                        const Text(
                          'Describe the Problem',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Palette.textPrimary,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildDescriptionField(),
                        const SizedBox(height: 26),
                        _sectionLabel('Priority', 'PRIORITY'),
                        const SizedBox(height: 12),
                        _buildPrioritySelector(),
                        const SizedBox(height: 26),
                        _sectionLabel('Photo of the Issue', 'OPTIONAL'),
                        const SizedBox(height: 12),
                        _buildImagePicker(),
                        const SizedBox(height: 26),
                        const Text(
                          'Your location',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Palette.textPrimary,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildMapCard(),
                        const SizedBox(height: 34),
                        _buildSubmitButton(),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _glowOrb(double size, Color color) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, color.withOpacity(0)]),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Text(
        'Select Service',
        style: TextStyle(
          color: Palette.textPrimary,
          fontSize: 30,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.8,
          height: 1.1,
        ),
      ),
    );
  }

  Widget _sectionLabel(String text, String eyebrow) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          text,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: Palette.textPrimary,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: Container(height: 0.5, color: Palette.glassLine)),
        const SizedBox(width: 8),
        Text(
          eyebrow,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: Palette.textFaint,
            letterSpacing: 1.1,
          ),
        ),
      ],
    );
  }

  Widget _buildTechnicianTypesSection() {
    if (_isLoadingTypes) {
      return const SizedBox(
        height: 168,
        child: Center(
          child: CircularProgressIndicator(
            color: Palette.signal,
            strokeWidth: 2.4,
          ),
        ),
      );
    }
    if (_typesError != null)
      return _buildInlineError(_typesError!, _loadTechnicianTypes);
    if (_technicianTypes.isEmpty) {
      return const Text(
        'No service types available right now',
        style: TextStyle(color: Palette.textMuted),
      );
    }

    return SizedBox(
      height: 168,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _technicianTypes.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final type = _technicianTypes[index];
          final isSelected =
              _selectedTechnicianType?.id == type.id && !_letProfixChoose;

          return GestureDetector(
            onTap: () => setState(() {
              _selectedTechnicianType = type;
              _letProfixChoose = false;
            }),
            child: AnimatedScale(
              scale: isSelected ? 1.0 : 0.96,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              child: LiquidGlass(
                width: 132,
                borderRadius: 22,
                tinted: isSelected,
                padding: const EdgeInsets.symmetric(
                  vertical: 18,
                  horizontal: 12,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 8),
                    Text(
                      type.name,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: isSelected ? Colors.white : Palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      type.name,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: isSelected
                            ? Colors.white.withOpacity(0.92)
                            : Palette.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildChooseButtons() {
    return Row(
      children: [
        Expanded(
          child: _pillButton(
            icon: Icons.person_outline_rounded,
            label: 'Choose your technical',
            selected: !_letProfixChoose,
            onTap: () => setState(() => _letProfixChoose = false),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _pillButton(
            icon: Icons.auto_awesome_outlined,
            label: 'Let Profix Choose\nyour technical',
            selected: _letProfixChoose,
            onTap: () => setState(() {
              _letProfixChoose = true;
              _selectedTechnicianType = null;
            }),
          ),
        ),
      ],
    );
  }

  Widget _pillButton({
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: LiquidGlass(
        borderRadius: 16,
        tinted: false,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: Palette.signal),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                textAlign: TextAlign.start,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13.5,
                  color: Palette.textPrimary,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleField() {
    return LiquidGlass(
      borderRadius: 18,
      padding: EdgeInsets.zero,
      child: TextField(
        controller: _titleController,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 14.5,
          color: Palette.textPrimary,
        ),
        decoration: const InputDecoration(
          hintText: 'e.g. Leak under the kitchen sink',
          hintStyle: TextStyle(
            color: Palette.textFaint,
            fontWeight: FontWeight.w400,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildDescriptionField() {
    return LiquidGlass(
      borderRadius: 18,
      padding: EdgeInsets.zero,
      child: TextField(
        controller: _descriptionController,
        maxLines: 5,
        style: const TextStyle(
          fontSize: 14,
          height: 1.5,
          color: Palette.textPrimary,
        ),
        decoration: const InputDecoration(
          hintText: 'What need to be fixed ?',
          hintStyle: TextStyle(color: Palette.textFaint),
          border: InputBorder.none,
          contentPadding: EdgeInsets.all(18),
        ),
      ),
    );
  }

  Widget _buildPrioritySelector() {
    final colors = {
      'Low': Palette.success,
      'Normal': Palette.signal,
      'High': Palette.warning,
      'Urgent': Palette.danger,
    };

    return Row(
      children: _priorities.map((p) {
        final selected = _priority == p;
        final dotColor = colors[p] ?? Palette.signal;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => _priority = p),
              child: LiquidGlass(
                borderRadius: 16,
                tinted: selected,
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: selected
                            ? Colors.white
                            : dotColor.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      p,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 11.5,
                        color: selected ? Colors.white : Palette.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildImagePicker() {
    if (_pickedImage != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            Image.file(
              _pickedImage!,
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            Positioned(
              top: 12,
              right: 12,
              child: GestureDetector(
                onTap: _showImageSourceSheet,
                child: LiquidGlass(
                  borderRadius: 100,
                  padding: const EdgeInsets.all(9),
                  child: const Icon(
                    Icons.edit,
                    color: Palette.textPrimary,
                    size: 17,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }
    return GestureDetector(
      onTap: _showImageSourceSheet,
      child: LiquidGlass(
        height: 124,
        borderRadius: 20,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: Palette.signal.withOpacity(0.10),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add_a_photo_outlined,
                color: Palette.signal,
                size: 22,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Add a photo of the issue',
              style: TextStyle(
                color: Palette.textMuted,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapCard() {
    try {
      return _buildMapContent();
    } catch (e) {
      return _mapErrorBox(
        'Could not load the map. Check your internet connection.',
      );
    }
  }

  Widget _buildMapContent() {
    if (_isLoadingLocation) {
      return LiquidGlass(
        height: 220,
        borderRadius: 24,
        child: const Center(
          child: CircularProgressIndicator(
            color: Palette.signal,
            strokeWidth: 2.4,
          ),
        ),
      );
    }
    if (_locationError != null) return _mapErrorBox(_locationError!);

    final position = _currentPosition!;
    final userLatLng = latlng.LatLng(position.latitude, position.longitude);

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        children: [
          SizedBox(
            height: 240,
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: userLatLng,
                initialZoom: 16,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.profix_my_version',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: userLatLng,
                      width: 90,
                      height: 110,
                      child: PulsingLocationDot(controller: _pulseController),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 14,
            right: 14,
            child: GestureDetector(
              onTap: _determineCurrentLocation,
              child: LiquidGlass(
                borderRadius: 100,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(
                      Icons.my_location_rounded,
                      color: Palette.signal,
                      size: 16,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'My location',
                      style: TextStyle(
                        color: Palette.signal,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _mapErrorBox(String message) {
    return LiquidGlass(
      height: 220,
      borderRadius: 24,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.location_off_outlined,
              color: Palette.textMuted,
              size: 28,
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Palette.textMuted),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: _determineCurrentLocation,
              child: const Text(
                'Try Again',
                style: TextStyle(
                  color: Palette.signal,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInlineError(String message, VoidCallback onRetry) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(message, style: const TextStyle(color: Palette.danger)),
        TextButton(
          onPressed: onRetry,
          child: const Text(
            'Try Again',
            style: TextStyle(
              color: Palette.signal,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton(
        style:
            ElevatedButton.styleFrom(
              backgroundColor: Palette.signal,
              elevation: 0,
              shadowColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ).copyWith(
              backgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.disabled))
                  return Palette.signal.withOpacity(0.4);
                return Palette.signal;
              }),
            ),
        onPressed: _isSubmitting ? null : _submitRequest,
        child: _isSubmitting
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.2,
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Submit Request',
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.2,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 19,
                  ),
                ],
              ),
      ),
    );
  }
}
