import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class GoongMapScreen extends StatefulWidget {
  const GoongMapScreen({Key? key}) : super(key: key);

  @override
  _GoongMapScreenState createState() => _GoongMapScreenState();
}

class _GoongMapScreenState extends State<GoongMapScreen> {
  MapLibreMapController? mapController;
  
  Symbol? _currentLocationMarker;
  Circle? _currentLocationCircle;

  Circle? _startCircle;
  Symbol? _startSymbol;
  Circle? _destCircle;
  Symbol? _destSymbol;
  Line? _routeLine;

  final String mapTilesKey = "zkapWy2Oq5ZO9lutEt0GTTwA4DZAC2pMB4eyys8n";
  // For REST APIs. Using the same key might work or user needs to replace it.
  final String apiKey = "VSKJ58vQTZLz7gBwKSxGsqKrEO8vElEkHXwZ5yyc";

  final TextEditingController _startController = TextEditingController();
  final TextEditingController _destController = TextEditingController();

  List<dynamic> _startSuggestions = [];
  List<dynamic> _destSuggestions = [];

  LatLng? _startLocation;
  LatLng? _destLocation;

  String _distance = "";
  String _duration = "";

  void _onMapCreated(MapLibreMapController mapController) {
    setState(() {
      this.mapController = mapController;
    });
  }

  void _zoomIn() {
    mapController?.animateCamera(CameraUpdate.zoomIn());
  }

  void _zoomOut() {
    mapController?.animateCamera(CameraUpdate.zoomOut());
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Vui lòng bật GPS:")),
        );
      }
      return;
    }
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Từ chối cấp quyền")),
          );
        }
        return;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Từ chối cấp quyền vĩnh viễn")),
        );
      }
      return;
    }
    Position position = await Geolocator.getCurrentPosition();
    LatLng currentLatLng = LatLng(position.latitude, position.longitude);
    mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(currentLatLng, 16.0),
    );
    
    if (_currentLocationCircle != null) {
      mapController?.removeCircle(_currentLocationCircle!);
    }
    if (_currentLocationMarker != null) {
      mapController?.removeSymbol(_currentLocationMarker!);
    }

    _currentLocationCircle = await mapController?.addCircle(
      CircleOptions(
        geometry: currentLatLng,
        circleColor: "#0000FF", // Màu xanh dương cho vị trí hiện tại
        circleRadius: 10.0,
        circleStrokeWidth: 2.0,
        circleStrokeColor: "#FFFFFF",
      ),
    );

    _currentLocationMarker = await mapController?.addSymbol(
      SymbolOptions(
        geometry: currentLatLng,
        textField: "You are here",
        textColor: "#000000",
        textHaloColor: "#FFFFFF",
        textHaloWidth: 2.0,
        textOffset: const Offset(0, 1.5),
      ),
    );
  }

  Future<void> _searchAddress(String query, bool isStart) async {
    if (query.isEmpty) {
      setState(() {
        if (isStart) {
          _startSuggestions = [];
        } else {
          _destSuggestions = [];
        }
      });
      return;
    }

    final url = Uri.parse("https://rsapi.goong.io/Place/AutoComplete?api_key=$apiKey&input=$query");
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          if (isStart) {
            _startSuggestions = data['predictions'] ?? [];
          } else {
            _destSuggestions = data['predictions'] ?? [];
          }
        });
      }
    } catch (e) {
      debugPrint("Search Error: $e");
    }
  }

  Future<void> _selectAddress(String placeId, String description, bool isStart) async {
    setState(() {
      if (isStart) {
        _startController.text = description;
        _startSuggestions = [];
      } else {
        _destController.text = description;
        _destSuggestions = [];
      }
    });

    final url = Uri.parse("https://rsapi.goong.io/Place/Detail?api_key=$apiKey&place_id=$placeId");
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final location = data['result']['geometry']['location'];
        final latLng = LatLng(location['lat'], location['lng']);

        setState(() {
          if (isStart) {
            _startLocation = latLng;
          } else {
            _destLocation = latLng;
          }
        });

        // Add marker
        if (isStart) {
          if (_startCircle != null) mapController?.removeCircle(_startCircle!);
          if (_startSymbol != null) mapController?.removeSymbol(_startSymbol!);
          
          _startCircle = await mapController?.addCircle(
            CircleOptions(
              geometry: latLng,
              circleColor: "#00FF00", // Green for Start
              circleRadius: 8.0,
              circleStrokeWidth: 2.0,
              circleStrokeColor: "#FFFFFF",
            ),
          );
          _startSymbol = await mapController?.addSymbol(
            SymbolOptions(
              geometry: latLng,
              textField: "Start",
              textColor: "#000000",
              textHaloColor: "#FFFFFF",
              textHaloWidth: 2.0,
              textOffset: const Offset(0, 1.5),
            ),
          );
        } else {
          if (_destCircle != null) mapController?.removeCircle(_destCircle!);
          if (_destSymbol != null) mapController?.removeSymbol(_destSymbol!);
          
          _destCircle = await mapController?.addCircle(
            CircleOptions(
              geometry: latLng,
              circleColor: "#FF0000", // Red for Dest
              circleRadius: 8.0,
              circleStrokeWidth: 2.0,
              circleStrokeColor: "#FFFFFF",
            ),
          );
          _destSymbol = await mapController?.addSymbol(
            SymbolOptions(
              geometry: latLng,
              textField: "Destination",
              textColor: "#000000",
              textHaloColor: "#FFFFFF",
              textHaloWidth: 2.0,
              textOffset: const Offset(0, 1.5),
            ),
          );
        }

        mapController?.animateCamera(CameraUpdate.newLatLngZoom(latLng, 14.0));

        if (_startLocation != null && _destLocation != null) {
          _drawRoute();
        }
      }
    } catch (e) {
      debugPrint("Detail Error: $e");
    }
  }

  Future<void> _drawRoute() async {
    if (_startLocation == null || _destLocation == null) return;

    final url = Uri.parse(
        "https://rsapi.goong.io/Direction?origin=${_startLocation!.latitude},${_startLocation!.longitude}&destination=${_destLocation!.latitude},${_destLocation!.longitude}&vehicle=car&api_key=$apiKey");
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['routes'] != null && data['routes'].isNotEmpty) {
          final route = data['routes'][0];
          final leg = route['legs'][0];
          setState(() {
            _distance = leg['distance']['text'];
            _duration = leg['duration']['text'];
          });

          final geometry = route['overview_polyline']['points'];
          List<LatLng> points = _decodePolyline(geometry);

          if (_routeLine != null) {
            mapController?.removeLine(_routeLine!);
          }
          _routeLine = await mapController?.addLine(
            LineOptions(
              geometry: points,
              lineColor: "#0000FF",
              lineWidth: 5.0,
              lineOpacity: 0.8,
            ),
          );

          // Fit bounds
          double minLat = points.map((p) => p.latitude).reduce((a, b) => a < b ? a : b);
          double maxLat = points.map((p) => p.latitude).reduce((a, b) => a > b ? a : b);
          double minLng = points.map((p) => p.longitude).reduce((a, b) => a < b ? a : b);
          double maxLng = points.map((p) => p.longitude).reduce((a, b) => a > b ? a : b);

          mapController?.animateCamera(
            CameraUpdate.newLatLngBounds(
              LatLngBounds(
                southwest: LatLng(minLat, minLng),
                northeast: LatLng(maxLat, maxLng),
              ),
              top: 150, bottom: 50, left: 50, right: 50,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint("Route Error: $e");
    }
  }

  List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> poly = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      poly.add(LatLng((lat / 1E5).toDouble(), (lng / 1E5).toDouble()));
    }
    return poly;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Exercise 4 & 5: Goong Map Integration')),
      body: Stack(
        children: [
          MapLibreMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: const CameraPosition(
              target: LatLng(10.8751312, 106.8007233), // Tọa độ ví dụ (NVH sinh viên)
              zoom: 14.0,
            ),
            styleString: "https://tiles.goong.io/assets/goong_map_web.json?api_key=$mapTilesKey",
            myLocationEnabled: true,
          ),
          
          // UI Tìm kiếm
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Column(
              children: [
                // Tìm kiếm điểm bắt đầu
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: TextField(
                      controller: _startController,
                      decoration: InputDecoration(
                        hintText: 'Search start location',
                        border: InputBorder.none,
                        icon: const Icon(Icons.my_location, color: Colors.green),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _startController.clear();
                            setState(() {
                              _startSuggestions = [];
                              _startLocation = null;
                              if (_startCircle != null) {
                                mapController?.removeCircle(_startCircle!);
                                _startCircle = null;
                              }
                              if (_startSymbol != null) {
                                mapController?.removeSymbol(_startSymbol!);
                                _startSymbol = null;
                              }
                              if (_routeLine != null) {
                                mapController?.removeLine(_routeLine!);
                                _routeLine = null;
                              }
                              _distance = "";
                              _duration = "";
                            });
                          },
                        ),
                      ),
                      onChanged: (val) => _searchAddress(val, true),
                    ),
                  ),
                ),
                if (_startSuggestions.isNotEmpty)
                  Card(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 150),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: _startSuggestions.length,
                        itemBuilder: (context, index) {
                          final suggestion = _startSuggestions[index];
                          return ListTile(
                            title: Text(suggestion['description'] ?? ''),
                            onTap: () => _selectAddress(
                              suggestion['place_id'],
                              suggestion['description'],
                              true,
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                const SizedBox(height: 8),

                // Tìm kiếm điểm đến
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: TextField(
                      controller: _destController,
                      decoration: InputDecoration(
                        hintText: 'Search destination location',
                        border: InputBorder.none,
                        icon: const Icon(Icons.location_on, color: Colors.red),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _destController.clear();
                            setState(() {
                              _destSuggestions = [];
                              _destLocation = null;
                              if (_destCircle != null) {
                                mapController?.removeCircle(_destCircle!);
                                _destCircle = null;
                              }
                              if (_destSymbol != null) {
                                mapController?.removeSymbol(_destSymbol!);
                                _destSymbol = null;
                              }
                              if (_routeLine != null) {
                                mapController?.removeLine(_routeLine!);
                                _routeLine = null;
                              }
                              _distance = "";
                              _duration = "";
                            });
                          },
                        ),
                      ),
                      onChanged: (val) => _searchAddress(val, false),
                    ),
                  ),
                ),
                if (_destSuggestions.isNotEmpty)
                  Card(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 150),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: _destSuggestions.length,
                        itemBuilder: (context, index) {
                          final suggestion = _destSuggestions[index];
                          return ListTile(
                            title: Text(suggestion['description'] ?? ''),
                            onTap: () => _selectAddress(
                              suggestion['place_id'],
                              suggestion['description'],
                              false,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Thông tin khoảng cách / thời gian
          if (_distance.isNotEmpty && _duration.isNotEmpty)
            Positioned(
              bottom: 30,
              left: 16,
              child: Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Distance: $_distance', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text('Duration: $_duration', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: "btn1",
            onPressed: _zoomIn,
            child: const Icon(Icons.zoom_in),
          ),
          const SizedBox(height: 8),
          FloatingActionButton(
            heroTag: "btn2",
            onPressed: _zoomOut,
            child: const Icon(Icons.zoom_out),
          ),
          const SizedBox(height: 8),
          FloatingActionButton(
            heroTag: "btn3",
            onPressed: _getCurrentLocation,
            backgroundColor: Colors.redAccent,
            child: const Icon(Icons.my_location),
          ),
        ],
      ),
    );
  }
}