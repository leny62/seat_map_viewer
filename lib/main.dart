import 'package:flutter/material.dart';

void main() {
  runApp(const SeatMapViewerApp());
}

class SeatMapViewerApp extends StatelessWidget {
  const SeatMapViewerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Seat Map Viewer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      home: const SeatMapHome(),
    );
  }
}

class SeatMapHome extends StatefulWidget {
  const SeatMapHome({super.key});

  @override
  State<SeatMapHome> createState() => _SeatMapHomeState();
}

class _SeatMapHomeState extends State<SeatMapHome>
    with SingleTickerProviderStateMixin {
  // ---- InteractiveViewer property values ----
  double _minScale = 0.7;
  double _maxScale = 3.0;
  double _boundaryMarginValue = 20.0;

  // ---- Transformation controller ----
  // Keeps the current pan/zoom state alive across rebuilds so that
  // adjusting a slider does not reset the view to 1.0x every time.
  late final TransformationController _transformController;

  // ---- Seat selection state ----
  final Set<String> _selectedSeats = {};

  // ---- Venue layout constants ----
  static const int _vipRows = 3;
  static const int _vipCols = 8;
  static const int _regularRows = 6;
  static const int _regularCols = 12;
  static const int _balconyRows = 2;
  static const int _balconyCols = 14;

  @override
  void initState() {
    super.initState();
    _transformController = TransformationController();
  }

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  /// Animates the view to a target scale so the property change is
  /// immediately visible. Without this, changing minScale or maxScale
  /// only adjusts the allowed range -- the current zoom stays the same
  /// and the change is invisible until the user pinches.
  void _animateToScale(double targetScale) {
    // Build a scale matrix manually to avoid deprecated scale() API.
    final matrix = Matrix4.diagonal3Values(targetScale, targetScale, 1.0);
    _transformController.value = matrix;
  }

  /// Pans the view to the left edge so boundaryMargin's effect is visible.
  void _animateToEdge(double margin) {
    // Pan left far enough that the margin creates visible breathing room.
    final matrix = Matrix4.diagonal3Values(1.0, 1.0, 1.0);
    matrix.setTranslationRaw(-100.0, 0.0, 0.0);
    _transformController.value = matrix;
  }

  @override
  Widget build(BuildContext context) {
    final seatMap = _buildSeatMap();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Venue Seat Map'),
        centerTitle: true,
        actions: [
          if (_selectedSeats.isNotEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: Text(
                  '${_selectedSeats.length} seat${_selectedSeats.length == 1 ? '' : 's'} selected',
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // ---- InteractiveViewer demo area ----
          Expanded(
            flex: 3,
            child: Container(
              margin: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade900,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade700),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: InteractiveViewer(
                  // Keep the transform alive across rebuilds.
                  transformationController: _transformController,

                  // Allow the child to exceed the viewer bounds.
                  constrained: false,

                  // ---- Property 1: minScale ----
                  // The smallest zoom level the user is allowed to reach.
                  // Lower values let the user zoom out further to see more
                  // of the seat map at once. Higher values prevent zooming
                  // out, keeping details visible.
                  minScale: _minScale,

                  // ---- Property 2: maxScale ----
                  // The largest zoom level the user is allowed to reach.
                  // Higher values let the user zoom in closer to inspect
                  // individual seats. Lower values cap the zoom to keep
                  // more context visible.
                  maxScale: _maxScale,

                  // ---- Property 3: boundaryMargin ----
                  // Extra space beyond the child's bounds that the user
                  // can still pan into. This keeps content from sticking
                  // right against the edge of the viewer. A larger margin
                  // gives more breathing room when panning to the edges.
                  boundaryMargin: EdgeInsets.all(_boundaryMarginValue),

                  panEnabled: true,
                  scaleEnabled: true,

                  child: seatMap,
                ),
              ),
            ),
          ),

          // ---- Property control panel ----
          Expanded(
            flex: 2,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Section header
                  Row(
                    children: [
                      Icon(Icons.tune, size: 20, color: Colors.indigo.shade300),
                      const SizedBox(width: 8),
                      Text(
                        'Adjust InteractiveViewer Properties',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo.shade200,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Use pinch and drag on the seat map above, then tweak the sliders below.',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                  ),
                  const SizedBox(height: 12),

                  // ---- minScale slider ----
                  _buildPropertySlider(
                    label: 'minScale',
                    value: _minScale,
                    min: 0.3,
                    max: 1.5,
                    defaultValue: 0.8,
                    divisions: 12,
                    icon: Icons.zoom_out,
                    color: Colors.orange,
                    description:
                        'Minimum zoom level. Drag left to let users zoom out '
                        'farther. Drag right to restrict zoom-out, keeping the '
                        'map closer to its original size.',
                    onChanged: (v) {
                      setState(() => _minScale = v);
                      // Immediately zoom to the new minimum so the change
                      // is visible: the seat map shrinks to the new floor.
                      _animateToScale(v);
                    },
                  ),
                  const SizedBox(height: 10),

                  // ---- maxScale slider ----
                  _buildPropertySlider(
                    label: 'maxScale',
                    value: _maxScale,
                    min: 1.5,
                    max: 6.0,
                    defaultValue: 2.5,
                    divisions: 9,
                    icon: Icons.zoom_in,
                    color: Colors.blue,
                    description:
                        'Maximum zoom level. Drag right to let users zoom in '
                        'deeper to inspect individual seats. Drag left to cap '
                        'the zoom for a broader view of the venue.',
                    onChanged: (v) {
                      setState(() => _maxScale = v);
                      // Immediately zoom to the new maximum so the change
                      // is visible: the seat map magnifies to the new ceiling.
                      _animateToScale(v);
                    },
                  ),
                  const SizedBox(height: 10),

                  // ---- boundaryMargin slider ----
                  _buildPropertySlider(
                    label: 'boundaryMargin',
                    value: _boundaryMarginValue,
                    min: 0.0,
                    max: 80.0,
                    defaultValue: 0.0,
                    divisions: 8,
                    icon: Icons.margin,
                    color: Colors.green,
                    description:
                        'Extra space (in pixels) beyond the edges of the seat '
                        'map that the user can still pan into. Prevents content '
                        'from sticking right against the viewer edge.',
                    onChanged: (v) {
                      setState(() => _boundaryMarginValue = v);
                      // Pan to an edge so the margin (or lack thereof) is
                      // immediately apparent.
                      _animateToEdge(v);
                    },
                  ),

                  // Quick reset button
                  const SizedBox(height: 12),
                  Center(
                    child: TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _minScale = 0.7;
                          _maxScale = 3.0;
                          _boundaryMarginValue = 20.0;
                        });
                        _transformController.value = Matrix4.identity();
                      },
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('Reset all properties'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds a single property control row with a labeled slider.
  Widget _buildPropertySlider({
    required String label,
    required double value,
    required double min,
    required double max,
    required double defaultValue,
    required int divisions,
    required IconData icon,
    required Color color,
    required String description,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label row with current value and default marker
        Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: color,
                fontSize: 14,
              ),
            ),
            const Spacer(),
            Text(
              value.toStringAsFixed(1),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
                fontSize: 14,
              ),
            ),
            if (value != defaultValue) ...[
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => onChanged(defaultValue),
                child: Text(
                  '(default: ${defaultValue.toStringAsFixed(1)})',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                    decoration: TextDecoration.underline,
                    decorationColor: Colors.grey.shade500,
                  ),
                ),
              ),
            ],
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          activeColor: color,
          onChanged: onChanged,
        ),
        // Brief explanation
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            description,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
          ),
        ),
      ],
    );
  }

  /// Builds the full seat map: stage + VIP + Regular + Balcony sections.
  Widget _buildSeatMap() {
    const double seatSize = 24;
    const double seatGap = 6;
    const double sectionGap = 28;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ---- Stage ----
        Container(
          width: _regularCols * (seatSize + seatGap) + 60,
          height: 36,
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            color: Colors.amber.shade700,
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Center(
            child: Text(
              'STAGE',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 14,
                letterSpacing: 4,
              ),
            ),
          ),
        ),

        // ---- VIP Section ----
        _buildSectionLabel('VIP Section  -  Rows A-C', Colors.amber),
        const SizedBox(height: 6),
        _buildSeatGrid(
          rows: _vipRows,
          cols: _vipCols,
          seatSize: seatSize,
          seatGap: seatGap,
          section: 'VIP',
          rowLabel: (r) => String.fromCharCode('A'.codeUnitAt(0) + r),
        ),
        const SizedBox(height: sectionGap),

        // ---- Regular Section ----
        _buildSectionLabel('Regular Section  -  Rows D-I', Colors.blue),
        const SizedBox(height: 6),
        _buildSeatGrid(
          rows: _regularRows,
          cols: _regularCols,
          seatSize: seatSize,
          seatGap: seatGap,
          section: 'REG',
          rowLabel: (r) => String.fromCharCode('D'.codeUnitAt(0) + r),
        ),
        const SizedBox(height: sectionGap),

        // ---- Balcony Section ----
        _buildSectionLabel('Balcony Section  -  Rows J-K', Colors.grey),
        const SizedBox(height: 6),
        _buildSeatGrid(
          rows: _balconyRows,
          cols: _balconyCols,
          seatSize: seatSize,
          seatGap: seatGap,
          section: 'BAL',
          rowLabel: (r) => String.fromCharCode('J'.codeUnitAt(0) + r),
        ),
      ],
    );
  }

  /// Section header label.
  Widget _buildSectionLabel(String text, MaterialColor color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color.shade400,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            color: color.shade300,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  /// Builds a grid of tappable seats for a section of the venue.
  Widget _buildSeatGrid({
    required int rows,
    required int cols,
    required double seatSize,
    required double seatGap,
    required String section,
    required String Function(int rowIndex) rowLabel,
  }) {
    const double priceTagWidth = 42;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Row labels (A, B, C ...)
        SizedBox(
          width: priceTagWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(rows, (r) {
              return SizedBox(
                height: seatSize + seatGap,
                child: Center(
                  child: Text(
                    rowLabel(r),
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey.shade400,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(width: 4),
        // Seat grid
        Column(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(rows, (r) {
            return SizedBox(
              height: seatSize + seatGap,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(cols, (c) {
                  final seatId = '$section-${rowLabel(r)}$c';
                  final isSelected = _selectedSeats.contains(seatId);

                  return Padding(
                    padding: EdgeInsets.only(
                      right: c < cols - 1 ? seatGap / 2 : 0,
                      left: c > 0 ? seatGap / 2 : 0,
                    ),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            _selectedSeats.remove(seatId);
                          } else {
                            _selectedSeats.add(seatId);
                          }
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: seatSize,
                        height: seatSize,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.green.shade400
                              : _seatColor(section),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: isSelected
                                ? Colors.green.shade200
                                : Colors.white24,
                            width: isSelected ? 1.5 : 0.5,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            );
          }),
        ),
      ],
    );
  }

  /// Returns a base color for seats in a given section.
  Color _seatColor(String section) {
    switch (section) {
      case 'VIP':
        return Colors.amber.shade700;
      case 'REG':
        return Colors.blue.shade600;
      case 'BAL':
        return Colors.grey.shade600;
      default:
        return Colors.grey;
    }
  }
}
