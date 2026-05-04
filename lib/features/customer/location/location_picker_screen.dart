import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../shared/presentation/providers/location_provider.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_routes.dart';

class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({super.key});
  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();

  void _moveTo(LatLng pos) {
    _mapController.move(pos, 15.0);
  }

  @override
  Widget build(BuildContext context) {
    final locProv = context.watch<LocationProvider>();

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          // ── 1. MAP VIEW ──
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: locProv.currentPosition,
              initialZoom: 14.0,
              onTap: (_, latLng) {
                locProv.setPosition(latLng);
                _moveTo(latLng);
              },
            ),
            children: [
              TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png'),
              MarkerLayer(markers: [
                Marker(
                  point: locProv.currentPosition,
                  width: 50,
                  height: 50,
                  child: const Icon(Icons.location_on,
                      color: AppColors.primary, size: 45),
                ),
              ]),
            ],
          ),

          // ── 2. SEARCH BAR & SUGGESTIONS ──
          Positioned(
            top: 60,
            left: 16,
            right: 16,
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(color: Colors.black26, blurRadius: 10)
                      ]),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (v) => locProv.searchPlaces(v),
                    decoration: InputDecoration(
                      hintText: "Search Location (e.g. Jand, Islamabad)",
                      prefixIcon:
                          const Icon(Icons.search, color: AppColors.primary),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 15),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                locProv.searchPlaces("");
                              })
                          : null,
                    ),
                  ),
                ),

                // Suggestions List UI
                if (locProv.searchResults.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    constraints: const BoxConstraints(maxHeight: 300),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(color: Colors.black26, blurRadius: 12)
                        ]),
                    child: ListView.separated(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      itemCount: locProv.searchResults.length,
                      separatorBuilder: (_, __) =>
                          const Divider(height: 1, indent: 55),
                      itemBuilder: (ctx, i) {
                        final res = locProv.searchResults[i];
                        final String mainT = res['display_name'].split(',')[0];
                        final String subT = res['display_name']
                            .split(',')
                            .skip(1)
                            .take(2)
                            .join(',')
                            .trim();

                        return ListTile(
                          leading: const CircleAvatar(
                              backgroundColor: AppColors.primaryLight,
                              child: Icon(Icons.place,
                                  size: 20, color: AppColors.primary)),
                          title: Text(mainT,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: AppColors.black)),
                          subtitle: Text(subT,
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.grey600),
                              maxLines: 1),
                          onTap: () {
                            locProv.selectSuggestion(res);
                            _searchController.text = mainT;
                            _moveTo(locProv.currentPosition);
                            FocusScope.of(context)
                                .unfocus(); // Keyboard band karein
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),

          // ── 3. BOTTOM PANEL ──
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
              decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black12,
                        blurRadius: 10,
                        offset: Offset(0, -5))
                  ]),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.location_on,
                          color: AppColors.primary, size: 24),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          locProv.currentPlaceName, // Display Place Name
                          style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 20,
                              color: AppColors.black),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    locProv.currentAddress,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.grey600, height: 1.4),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            await locProv.fetchLocation();
                            _moveTo(locProv.currentPosition);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.grey100,
                            elevation: 0,
                            padding: const EdgeInsets.all(15),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: locProv.isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.my_location,
                                  color: Colors.black),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 3,
                        child: ElevatedButton(
                          onPressed: locProv.locationSelected
                              ? () => context.go(AppRoutes.home)
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text("Confirm Location",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
