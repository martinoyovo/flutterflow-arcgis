// Automatic FlutterFlow imports
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'index.dart'; // Imports other custom widgets
import 'package:flutter/material.dart';
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'package:arcgis_maps/arcgis_maps.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class ArcGISViewWidget extends StatefulWidget {
  const ArcGISViewWidget({
    Key? key,
    this.width,
    this.height,
    this.viewpointType = 'Geometry',
  }) : super(key: key);

  final double? width;
  final double? height;
  final String viewpointType;

  @override
  _ArcGISViewWidgetState createState() => _ArcGISViewWidgetState();
}

class _ArcGISViewWidgetState extends State<ArcGISViewWidget> {
  // Create a controller for the map view.
  late ArcGISMapViewController _mapViewController;

  // Define the Redlands polygon.
  late PolygonBuilder _redlandsEnvelope;

  // Define the Edinburgh polygon.
  late PolygonBuilder _edinburghEnvelope;

  // Define an envelope that can navigate to the full extent.
  Envelope? _fullExtent;

  // A flag for when the map view is ready and controls can be used.
  bool _ready = false;

  // Track the current viewpoint type
  String _currentViewpointType = '';

  Future<void> _onMapViewReady() async {
    // Create new Map with basemap and initial location.
    final map = ArcGISMap.withBasemapStyle(BasemapStyle.arcGISTopographic);
    // Assign the map to the ArcGISMapView.
    _mapViewController.arcGISMap = map;

    // Load the map so that we get the full extent.
    await map.load();
    _fullExtent = map.basemap!.baseLayers.first.fullExtent;

    // Coordinates for Redlands.
    _redlandsEnvelope = PolygonBuilder(
      spatialReference: SpatialReference.webMercator,
    );
    _redlandsEnvelope.addPointXY(x: -13049785.1566222, y: 4032064.6003424);
    _redlandsEnvelope.addPointXY(x: -13049785.1566222, y: 4040202.42595729);
    _redlandsEnvelope.addPointXY(x: -13037033.5780234, y: 4032064.6003424);
    _redlandsEnvelope.addPointXY(x: -13037033.5780234, y: 4040202.42595729);

    // Coordinates for Edinburgh.
    _edinburghEnvelope = PolygonBuilder(
      spatialReference: SpatialReference.webMercator,
    );
    _edinburghEnvelope.addPointXY(x: -354262.156621384, y: 7548092.94093301);
    _edinburghEnvelope.addPointXY(x: -354262.156621384, y: 7548901.50684376);
    _edinburghEnvelope.addPointXY(x: -353039.164455303, y: 7548092.94093301);
    _edinburghEnvelope.addPointXY(x: -353039.164455303, y: 7548901.50684376);

    // Set the ready state variable to true to enable the sample UI.
    setState(() => _ready = true);

    // Apply initial viewpoint
    if (widget.viewpointType.isNotEmpty) {
      await _changeViewpoint(widget.viewpointType);
    }
  }

  @override
  void didUpdateWidget(ArcGISViewWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Check if viewpointType has changed
    if (widget.viewpointType != oldWidget.viewpointType &&
        widget.viewpointType != _currentViewpointType &&
        _ready) {
      _changeViewpoint(widget.viewpointType);
    }
  }

  Future<void> _changeViewpoint(String viewpointType) async {
    // Update current viewpoint type
    setState(() => _currentViewpointType = viewpointType);

    // Normalize the viewpoint type string
    final normalizedType = viewpointType.toLowerCase();

    try {
      switch (normalizedType) {
        case 'geometry':
          // Set Viewpoint using Redlands envelope defined above and a padding of 20.
          await _mapViewController.setViewpointGeometry(
            _redlandsEnvelope.toGeometry(),
            paddingInDiPs: 20,
          );
        case 'center & scale':
          // Set Viewpoint so that it is centered on the London coordinates.
          await _mapViewController.setViewpointCenter(
            ArcGISPoint(
              x: -13881.7678417696,
              y: 6710726.57374296,
              spatialReference: SpatialReference.webMercator,
            ),
            scale: 8762.7156655228955,
          );
        case 'animate':
          if (_fullExtent != null) {
            // Navigate to full extent of the first baselayer before animating
            _mapViewController.setViewpoint(
              Viewpoint.fromTargetExtent(_fullExtent!.extent),
            );

            // Animate to Edinburgh over 5 seconds
            await _mapViewController.setViewpointAnimated(
              Viewpoint.fromTargetExtent(_edinburghEnvelope.toGeometry()),
              duration: 5,
            );
          }
        default:
          print('Unknown viewpoint type: $viewpointType');
      }
    } catch (e) {
      print('Error changing viewpoint: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Check if running on web
    if (kIsWeb) {
      // Show fallback UI for web platform
      return Container(
        width: widget.width ?? double.infinity,
        height: widget.height ?? MediaQuery.of(context).size.height * 0.75,
        decoration: BoxDecoration(
          color: const Color(0xFF982BB5),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  valueOrDefault<String>(
                    widget.viewpointType,
                    'Geometry',
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.white,
                        size: 32,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'ArcGIS maps are not supported in FlutterFlow Test Mode',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16.0,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Run the project locally on iOS or Android to view the map changes',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14.0,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Show actual ArcGIS map for mobile platforms
    return Container(
      width: widget.width ?? double.infinity,
      height: widget.height ?? MediaQuery.of(context).size.height * 0.75,
      decoration: BoxDecoration(
        color: Colors.grey[200],
      ),
      child: Stack(
        children: [
          ArcGISMapView(
            controllerProvider: () {
              _mapViewController = ArcGISMapView.createController();
              return _mapViewController;
            },
            onMapViewReady: _onMapViewReady,
          ),
          if (!_ready)
            Container(
              color: Colors.white.withOpacity(0.7),
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    // Dispose of the map view controller if needed
    super.dispose();
  }
}

// Usage example in FlutterFlow:
/*
1. In your HomePage, replace the purple Container with this custom widget:

ArcGISViewWidget(
  width: double.infinity,
  height: MediaQuery.sizeOf(context).height * 0.75,
  viewpointType: _model.dropDownValue ?? 'Geometry',
  basemapStyle: 'topographic',
  onMapReady: () {
    // Optional: Add any logic when map is ready
    print('Map is ready!');
  },
  onViewpointChanged: (viewpoint) {
    // Optional: Add any logic when viewpoint changes
    print('Viewpoint changed to: $viewpoint');
  },
)

2. Make sure your dropdown values match exactly:
   - 'Geometry'
   - 'Center and Scale' (or 'Center & Scale')
   - 'Animate'

3. The widget will automatically respond to dropdown changes through the viewpointType parameter.

4. Platform behavior:
   - Web: Shows a fallback UI with the current viewpoint type and a message about ArcGIS not being supported
   - iOS/Android: Shows the actual ArcGIS map with viewpoint changes
*/
