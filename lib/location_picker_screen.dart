
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'app_colors.dart';

class LocationPickerScreen extends StatefulWidget {
  final double? initialLatitude;
  final double? initialLongitude;

  const LocationPickerScreen({
    super.key,
    this.initialLatitude,
    this.initialLongitude
  });
  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  GoogleMapController? _mapController;
  LatLng? _selectedPosition;
  String _address ='Searching ...';
  bool _isLoadingAddress =false;

  @override
  void initState() {
    super.initState();
    if (widget.initialLatitude != null && widget.initialLongitude != null) {
      _selectedPosition =
          LatLng(widget.initialLatitude!, widget.initialLongitude!);
      _getAddressFromLatLng(_selectedPosition!);
    } else {
      _getCurrentLocation();
    }
  }


  Future<void> _getCurrentLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        permission = await Geolocator.requestPermission();
        if (permission != LocationPermission.whileInUse &&
            permission != LocationPermission.always) {
          throw Exception('Location permission not granted');
        }
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final latLng = LatLng(position.latitude, position.longitude);

      setState(() {
        _selectedPosition = latLng;
      });

      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(latLng, 15),
      );

      await _getAddressFromLatLng(latLng);
    } catch (e) {
      debugPrint("Location error: $e");
      setState(() {
        _selectedPosition = const LatLng(31.5204, 74.3587); // Lahore
        _address = 'Location not available';
      });
    }
  }

  Future<void> _getAddressFromLatLng(LatLng position) async{
    setState(() => _isLoadingAddress =true);
    try {
      final placemarks = await placemarkFromCoordinates(
          position.latitude, position.longitude);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        setState(() {
          _address =
          '${place.street ?? ''},${place.locality ?? ''},${place.country ??
              ''}';
          _isLoadingAddress = false;
        });
      }
    } catch(e){
    setState(() {
      _address='Lat: ${position.latitude.toStringAsFixed(6)}, Lng: ${position.longitude.toStringAsFixed(6)}';
      _isLoadingAddress=false;
    });
    }
  }
  void _onMapTap(LatLng position){
    setState(() {
      _selectedPosition =position;

    });
    _getAddressFromLatLng(position);
  }
  void _confirmLocation(){
    if(_selectedPosition != null){
      Navigator.pop(context,{
       'latitude' : _selectedPosition!.latitude,
        'longitude': _selectedPosition!.longitude,
        'address': _address,
      });
    }
  }

  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Location'),
        actions: [
          IconButton(onPressed: _getCurrentLocation, icon: const Icon(Icons.my_location),tooltip: 'Current Location',
          )
        ],
      ),
      body: Stack(
        children: [
          if(_selectedPosition !=null)
            GoogleMap(initialCameraPosition: CameraPosition(target: _selectedPosition!,zoom: 15,),
            onMapCreated: (controller){
              _mapController=controller;
            },
            onTap: _onMapTap,
            markers: {
              Marker(
                markerId: const MarkerId('selected_location'),
                position: _selectedPosition!,
                draggable: true,
                onDragEnd: (newPosition){
                  setState(() {
                    _selectedPosition=newPosition;
                  });
                  _getAddressFromLatLng(newPosition);
                }
              )
            },
                myLocationEnabled: true,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
            )
          else
            const Center(child: CircularProgressIndicator()),
          
          Positioned(
             top: 16, 
              left: 16,
              right: 16,
              child: Card(
                child: Padding(padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.location_on,
                        color: AppColors.primary,),
                        const SizedBox(width: 8),
                        const Text('Selected Location',
                        style: TextStyle(fontWeight: FontWeight.bold,
                        fontSize: 16),)
                      ],
                    ),
                    const SizedBox(height: 8),
                    if(_isLoadingAddress)
                      const LinearProgressIndicator()
                    else
                      Text(
                        _address,
                        style: TextStyle(color: AppColors.textSecondary,),
                      ),
                  ],
                ),),
              ),),
          Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: SizedBox(
                height: 50,
                child: ElevatedButton.icon(onPressed: _selectedPosition != null? _confirmLocation:null, 
                  icon: const Icon(Icons.check),
                label: const Text('Confirm Location'),),
              ))
        ],
      ),
    );
  }
  @override
  void dispose(){
    _mapController?.dispose();
    super.dispose();
  }
}
