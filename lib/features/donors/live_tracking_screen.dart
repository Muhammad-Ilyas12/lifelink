import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/them/app_color.dart';
import '../../core/them/app_text_style.dart';
import '../../core/constant/app_constant.dart';
import '../../core/utils/responsive.dart';
import '../../services/location_service.dart';
import '../../services/routing_service.dart';
import 'donor_model.dart';

class LiveTrackingScreen extends StatefulWidget {
  final DonorModel donor;

  const LiveTrackingScreen({super.key, required this.donor});

  @override
  State<LiveTrackingScreen> createState() => _LiveTrackingScreenState();
}

class _LiveTrackingScreenState extends State<LiveTrackingScreen> {
  final _locationService = LocationService();
  final _routingService = RoutingService();
  final _mapController = MapController();
  StreamSubscription<Position>? _positionStream;
  Timer? _routeRefreshTimer;

  LatLng? _myLocation;
  double? _straightLineDistanceKm;
  RouteResult? _route;
  bool _loadingLocation = true;
  bool _loadingRoute = false;
  String? _locationError;

  @override
  void initState() {
    super.initState();
    _startTracking();
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    _routeRefreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _startTracking() async {
    setState(() => _loadingLocation = true);

    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (!mounted) return;
      setState(() {
        _loadingLocation = false;
        _locationError = 'Please turn on GPS / location services';
      });
      return;
    }

    final position = await _locationService.getCurrentLocation();
    if (!mounted) return;

    if (position == null) {
      setState(() {
        _loadingLocation = false;
        _locationError = "Location permission is required";
      });
      return;
    }

    setState(() {
      _loadingLocation = false;
      _locationError = null;
      _myLocation = LatLng(position.latitude, position.longitude);
      _updateStraightLineDistance();
    });

    await _fetchRoadRoute();

    // Har 20 meter move par location refresh
    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 20),
    ).listen((pos) {
      if (!mounted) return;
      setState(() {
        _myLocation = LatLng(pos.latitude, pos.longitude);
        _updateStraightLineDistance();
      });
    });

    // Road-route baar baar fetch karna costly hai (network call), isliye
    // isko har 20 second mein ek dafa hi refresh karte hain, har GPS
    // update par nahi.
    _routeRefreshTimer = Timer.periodic(const Duration(seconds: 20), (_) => _fetchRoadRoute());
  }

  void _updateStraightLineDistance() {
    if (_myLocation == null) return;
    final meters = Geolocator.distanceBetween(
      widget.donor.latitude, widget.donor.longitude,
      _myLocation!.latitude, _myLocation!.longitude,
    );
    _straightLineDistanceKm = meters / 1000;
  }

  Future<void> _fetchRoadRoute() async {
    if (_myLocation == null) return;
    setState(() => _loadingRoute = true);

    final donorLocation = LatLng(widget.donor.latitude, widget.donor.longitude);
    final result = await _routingService.getRoute(_myLocation!, donorLocation);

    if (mounted) {
      setState(() {
        _loadingRoute = false;
        if (result != null) _route = result;
        // Agar OSRM se route na mile (internet issue waghera), purani
        // straight-line hi fallback ke tor par dikhti rahegi.
      });
    }
  }

  Future<void> _goToMyLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      return;
    }
    if (_myLocation != null) _mapController.move(_myLocation!, 15.0);
  }

  int get _currentStep {
    final km = _route?.distanceKm ?? _straightLineDistanceKm;
    if (km == null) return 0;
    if (km <= 0.1) return 2;
    if (km <= 1.0) return 1;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final donorLocation = LatLng(widget.donor.latitude, widget.donor.longitude);

    if (_loadingLocation) {
      return const Scaffold(body: Center(child: CircularProgressIndicator(color: AppColors.primary)));
    }

    final myLocation = _myLocation ?? donorLocation;
    final displayDistanceKm = _route?.distanceKm ?? _straightLineDistanceKm;
    final distanceText = displayDistanceKm != null ? '${displayDistanceKm.toStringAsFixed(1)} km away' : '— km away';
    final etaMinutes = _route?.durationMinutes ??
        (_straightLineDistanceKm != null ? (_straightLineDistanceKm! / 0.5).ceil().clamp(1, 60) : null);

    // Road route mile to wahi use karo (asal roads follow karta hai),
    // warna fallback seedhi line dikhao.
    final polylinePoints = _route?.points ?? [donorLocation, myLocation];

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(initialCenter: donorLocation, initialZoom: 13.5),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.lifelink.app',
              ),
              PolylineLayer(
                polylines: [
                  Polyline(points: polylinePoints, color: AppColors.primary, strokeWidth: 4),
                ],
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: donorLocation,
                    width: 44,
                    height: 44,
                    child: Container(
                      decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                      child: const Icon(Icons.bloodtype, color: Colors.white, size: 22),
                    ),
                  ),
                  if (_myLocation != null)
                    Marker(
                      point: _myLocation!,
                      width: 40,
                      height: 40,
                      child: const Icon(Icons.my_location, color: AppColors.info, size: 32),
                    ),
                ],
              ),
            ],
          ),

          if (_loadingRoute)
            Positioned(
              top: context.h(100),
              left: 0, right: 0,
              child: Center(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: context.w(12), vertical: context.h(6)),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(context.w(20))),
                  child: Text('Loading route...', style: TextStyle(fontSize: context.sp(11))),
                ),
              ),
            ),

          Positioned(
            right: context.w(16),
            bottom: context.h(260),
            child: FloatingActionButton(
              mini: true,
              backgroundColor: Colors.white,
              onPressed: _goToMyLocation,
              child: const Icon(Icons.my_location, color: AppColors.primary),
            ),
          ),

          if (_locationError != null)
            Positioned(
              top: context.h(100), left: context.w(16), right: context.w(16),
              child: GestureDetector(
                onTap: _startTracking,
                child: Container(
                  padding: EdgeInsets.all(context.w(10)),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(context.w(8))),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.warning_amber, color: AppColors.danger, size: context.w(16)),
                      SizedBox(width: context.w(6)),
                      Expanded(
                        child: Text('$_locationError —GPS is turned off - tap to fix',
                            style: TextStyle(fontSize: context.sp(12), color: AppColors.danger)),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(context.w(AppConstants.paddingM)),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: context.w(18),
                    backgroundColor: Colors.white,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: Icon(Icons.arrow_back_ios_new, size: context.w(16)),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  SizedBox(width: context.w(AppConstants.paddingS)),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: context.w(14), vertical: context.h(8)),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(context.w(AppConstants.radiusPill))),
                    child: Text('Live Tracking', style: AppTextStyles.heading3.copyWith(fontSize: context.sp(14))),
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            left: 0, right: 0, bottom: 0,
            child: Container(
              padding: EdgeInsets.all(context.w(AppConstants.paddingL)),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(context.w(AppConstants.radiusLarge)),
                  topRight: Radius.circular(context.w(AppConstants.radiusLarge)),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_currentStep == 2 ? 'Donor has arrived!' : 'Donor is on the way',
                      style: AppTextStyles.heading3.copyWith(fontSize: context.sp(16))),
                  Text(etaMinutes != null ? 'Arriving in about $etaMinutes minutes' : 'Calculating...',
                      style: AppTextStyles.bodyMedium.copyWith(fontSize: context.sp(13))),
                  SizedBox(height: context.h(AppConstants.paddingM)),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: context.w(24),
                        backgroundColor: AppColors.surfaceTint,
                        child: Icon(Icons.person, color: AppColors.primary, size: context.w(24)),
                      ),
                      SizedBox(width: context.w(AppConstants.paddingM)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.donor.name, style: AppTextStyles.heading3.copyWith(fontSize: context.sp(14))),
                            Text('$distanceText (road) • On the way',
                                style: AppTextStyles.bodySmall.copyWith(fontSize: context.sp(11))),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: context.h(AppConstants.paddingM)),
                  _statusStep(context, 'Accepted', _currentStep >= 0),
                  _statusStep(context, 'On the way', _currentStep >= 1),
                  _statusStep(context, 'Arrived', _currentStep >= 2),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusStep(BuildContext context, String label, bool done) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: context.h(3)),
      child: Row(
        children: [
          Icon(done ? Icons.check_circle : Icons.radio_button_unchecked,
              size: context.w(16), color: done ? AppColors.success : AppColors.textHint),
          SizedBox(width: context.w(6)),
          Text(label, style: TextStyle(fontSize: context.sp(12), color: done ? AppColors.textPrimary : AppColors.textHint)),
        ],
      ),
    );
  }
}