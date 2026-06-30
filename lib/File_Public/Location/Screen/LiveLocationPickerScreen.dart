import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart' as latlng;
import 'package:profix/File_Public/Location/Widget/CenterPin.dart';
import 'package:profix/File_Public/Location/Widget/PulsingLocationDot.dart';

import '../Widget/PaletteLocation.dart';

class LiveLocationPickerScreen extends StatefulWidget {
  final void Function(double latitude, double longitude)? onLocationConfirmed;

  const LiveLocationPickerScreen({super.key, this.onLocationConfirmed});

  @override
  State<LiveLocationPickerScreen> createState() =>
      _LiveLocationPickerScreenState();
}

class _LiveLocationPickerScreenState extends State<LiveLocationPickerScreen>
    with TickerProviderStateMixin {
  final MapController _mapController = MapController();

  latlng.LatLng? _pickedLocation;
  latlng.LatLng? _currentGpsLocation;

  bool _isLoadingLocation = true;
  String? _locationError;

  late AnimationController _pulseController;
  late AnimationController _pinDropController;
  late Animation<double> pinDropAnim;

  bool _isDragging = false;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();

    _pinDropController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    pinDropAnim = CurvedAnimation(
      parent: _pinDropController,
      curve: Curves.easeOutBack,
    );

    _determineCurrentLocation();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _pinDropController.dispose();
    super.dispose();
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
              'Location access is permanently denied. Enable it from Settings.';
          _isLoadingLocation = false;
        });
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final loc = latlng.LatLng(position.latitude, position.longitude);

      setState(() {
        _currentGpsLocation = loc;
        _pickedLocation = loc;
        _isLoadingLocation = false;
      });

      try {
        _mapController.move(loc, 16);
      } catch (_) {}

      _pinDropController.forward(from: 0);
    } catch (e) {
      setState(() {
        _locationError = 'Could not determine current location';
        _isLoadingLocation = false;
      });
    }
  }

  void _onMapTap(TapPosition tapPosition, latlng.LatLng point) {
    setState(() => _pickedLocation = point);
    _pinDropController.forward(from: 0);
  }

  void _onMapPointerDown(PointerDownEvent event, latlng.LatLng point) {
    setState(() => _isDragging = true);
  }

  void _onMapPointerUp(PointerUpEvent event, latlng.LatLng point) {
    setState(() => _isDragging = false);
  }

  void _onPositionChanged(MapCamera camera, bool hasGesture) {
    if (hasGesture && _isDragging) {
      setState(() => _pickedLocation = camera.center);
    }
  }

  void _confirmLocation() {
    if (_pickedLocation == null) return;
    widget.onLocationConfirmed?.call(
      _pickedLocation!.latitude,
      _pickedLocation!.longitude,
    );
    Navigator.of(context).pop(_pickedLocation);
  }

  void _goToMyLocation() {
    if (_currentGpsLocation != null) {
      _mapController.move(_currentGpsLocation!, 16);
      setState(() => _pickedLocation = _currentGpsLocation);
      _pinDropController.forward(from: 0);
    } else {
      _determineCurrentLocation();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Palette.bgTop,
      body: Stack(
        children: [
          _buildMap(),

          Positioned(top: 0, left: 0, right: 0, child: _buildGlassAppBar()),

          if (_pickedLocation != null && !_isLoadingLocation)
            const Center(
              child: Padding(
                padding: EdgeInsets.only(bottom: 60),
                child: CenterPin(),
              ),
            ),

          if (_isLoadingLocation)
            Positioned.fill(
              child: Container(
                color: Colors.white.withOpacity(0.6),
                child: const Center(
                  child: CircularProgressIndicator(
                    color: Palette.signal,
                    strokeWidth: 2.4,
                  ),
                ),
              ),
            ),

          if (_locationError != null && !_isLoadingLocation)
            Positioned.fill(
              child: Container(
                color: Colors.white.withOpacity(0.85),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.location_off_outlined,
                          size: 48,
                          color: Palette.textMuted,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _locationError!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Palette.textMuted),
                        ),
                        const SizedBox(height: 16),
                        _glassButton(
                          label: 'Try Again',
                          icon: Icons.refresh_rounded,
                          onTap: _determineCurrentLocation,
                          filled: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          Positioned(
            right: 16,
            bottom: 140,
            child: _glassButton(
              label: 'My Location',
              icon: Icons.my_location_rounded,
              onTap: _goToMyLocation,
            ),
          ),

          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(top: false, child: _buildBottomPanel()),
          ),
        ],
      ),
    );
  }

  Widget _buildMap() {
    final center =
        _pickedLocation ??
        _currentGpsLocation ??
        const latlng.LatLng(30.0444, 31.2357);

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: center,
        initialZoom: 15,
        onTap: _onMapTap,
        onPointerDown: _onMapPointerDown,
        onPointerUp: _onMapPointerUp,
        onPositionChanged: _onPositionChanged,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.profix_my_version',
        ),

        if (_currentGpsLocation != null)
          MarkerLayer(
            markers: [
              Marker(
                point: _currentGpsLocation!,
                width: 90,
                height: 110,
                child: PulsingLocationDot(controller: _pulseController),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildGlassAppBar() {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
        child: Container(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 10,
            bottom: 14,
            left: 12,
            right: 12,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.55),
            border: Border(
              bottom: BorderSide(
                color: Colors.white.withOpacity(0.5),
                width: 0.8,
              ),
            ),
          ),
          child: Row(
            children: [
              _circleButton(
                icon: Icons.arrow_back_ios_new_rounded,
                onTap: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Choose Location',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Palette.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              // Placeholder for symmetry
              const SizedBox(width: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomPanel() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 32, sigmaY: 32),
          child: Container(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withOpacity(0.82),
                  Colors.white.withOpacity(0.70),
                ],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: Colors.white.withOpacity(0.9),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 24,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Instruction ──
                Row(
                  children: const [
                    Icon(
                      Icons.touch_app_outlined,
                      size: 16,
                      color: Palette.textMuted,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Tap on the map or drag to pick a location',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Palette.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (_pickedLocation != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Palette.signal.withOpacity(0.07),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Palette.signal.withOpacity(0.18),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          size: 16,
                          color: Palette.signal,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${_pickedLocation!.latitude.toStringAsFixed(6)},  '
                            '${_pickedLocation!.longitude.toStringAsFixed(6)}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Palette.textPrimary,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 14),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style:
                        ElevatedButton.styleFrom(
                          backgroundColor: Palette.signal,
                          elevation: 0,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ).copyWith(
                          backgroundColor: WidgetStateProperty.resolveWith((
                            states,
                          ) {
                            if (states.contains(WidgetState.disabled))
                              return Palette.signal.withOpacity(0.35);
                            return Palette.signal;
                          }),
                        ),
                    onPressed: _pickedLocation != null
                        ? _confirmLocation
                        : null,
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text(
                          '',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _circleButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.55),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Colors.white.withOpacity(0.7),
                width: 1,
              ),
            ),
            child: Icon(icon, size: 18, color: Palette.textPrimary),
          ),
        ),
      ),
    );
  }

  Widget _glassButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    bool filled = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(100),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            decoration: BoxDecoration(
              color: filled
                  ? Palette.signal.withOpacity(0.88)
                  : Colors.white.withOpacity(0.72),
              borderRadius: BorderRadius.circular(100),
              border: Border.all(
                color: filled
                    ? Colors.white.withOpacity(0.35)
                    : Colors.white.withOpacity(0.85),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: filled ? Colors.white : Palette.signal,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: filled ? Colors.white : Palette.signal,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
