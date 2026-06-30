import 'package:flutter/material.dart';
import 'package:profix/Techincal/Home/models/ServiceRequestModelTechical.dart'
    show ServiceRequestModel;

class LiveLocationScreen extends StatelessWidget {
  final ServiceRequestModel request;

  const LiveLocationScreen({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Client location')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.location_on, size: 60, color: Color(0xFF0B3D91)),
              const SizedBox(height: 16),
              Text(
                'Request accepted: ${request.title}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Map will render here once the latitude/longitude fields '
                'are added to the request response and you tell me the field names.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
