import 'package:flutter/material.dart';
import 'package:assflutter/translate/app_translate.dart';

class LocationItem {
  final String title;
  final String subtitle;
  final String fullAddress;
  final String shortAddress;
  final Offset mapOffset;

  const LocationItem({
    required this.title,
    required this.subtitle,
    required this.fullAddress,
    required this.shortAddress,
    required this.mapOffset,
  });
}

class SetLocationScreen extends StatefulWidget {
  final String? initialCity;

  const SetLocationScreen({super.key, this.initialCity});

  @override
  State<SetLocationScreen> createState() => _SetLocationScreenState();
}

class _SetLocationScreenState extends State<SetLocationScreen> {
  static const Color headerGreen = Color(0xFF1B6B28);
  static const Color accentGreen = Color(0xFF1B7A2C);

  static const double _minZoom = 0.75;
  static const double _maxZoom = 2.4;

  static const List<LocationItem> _locations = [
    LocationItem(
      title: 'Phnom Penh',
      subtitle: 'Cambodia',
      fullAddress: 'House #3, Monivong Blvd, Phnom Penh, Cambodia',
      shortAddress: 'Phnom Penh, Cambodia',
      mapOffset: Offset.zero,
    ),
    LocationItem(
      title: 'Wat Phnom',
      subtitle: 'Phnom Penh, Cambodia',
      fullAddress: 'Wat Phnom, Daun Penh, Phnom Penh, Cambodia',
      shortAddress: 'Wat Phnom, Phnom Penh',
      mapOffset: Offset(28, 72),
    ),
    LocationItem(
      title: 'Royal Palace',
      subtitle: 'Phnom Penh, Cambodia',
      fullAddress: 'Samdach Sothearos Blvd, Phnom Penh, Cambodia',
      shortAddress: 'Royal Palace, Phnom Penh',
      mapOffset: Offset(-68, -42),
    ),
    LocationItem(
      title: 'Central Market (Psar Thmei)',
      subtitle: 'Phnom Penh, Cambodia',
      fullAddress: 'Calmette St (St. 53), Phnom Penh, Cambodia',
      shortAddress: 'Psar Thmei, Phnom Penh',
      mapOffset: Offset(58, 18),
    ),
    LocationItem(
      title: 'Independence Monument',
      subtitle: 'Phnom Penh, Cambodia',
      fullAddress: 'Norodom Blvd, BKK1, Phnom Penh, Cambodia',
      shortAddress: 'Independence Monument, Phnom Penh',
      mapOffset: Offset(-22, -96),
    ),
    LocationItem(
      title: 'Sisowath Quay (Riverside)',
      subtitle: 'Phnom Penh, Cambodia',
      fullAddress: 'Preah Sisowath Quay, Phnom Penh, Cambodia',
      shortAddress: 'Riverside, Phnom Penh',
      mapOffset: Offset(-92, 34),
    ),
    LocationItem(
      title: 'Battambang',
      subtitle: 'Cambodia',
      fullAddress: 'Battambang, Battambang Province, Cambodia',
      shortAddress: 'Battambang, Cambodia',
      mapOffset: Offset(135, 115),
    ),
    LocationItem(
      title: 'Siem Reap',
      subtitle: 'Cambodia',
      fullAddress: 'Siem Reap City, Siem Reap Province, Cambodia',
      shortAddress: 'Siem Reap, Cambodia',
      mapOffset: Offset(82, 145),
    ),
    LocationItem(
      title: 'Kampot',
      subtitle: 'Cambodia',
      fullAddress: 'Kampot Town, Kampot Province, Cambodia',
      shortAddress: 'Kampot, Cambodia',
      mapOffset: Offset(60, -148),
    ),
  ];

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  late LocationItem _selectedLocation;
  late LocationItem _currentLocation;

  Offset _mapPan = Offset.zero;
  double _zoom = 1.0;
  bool _showSuggestions = false;

  @override
  void initState() {
    super.initState();
    _currentLocation = _locations.first; // Phnom Penh
    _selectedLocation = _locations.first;
    _searchFocusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (mounted) {
      setState(() {
        _showSuggestions = _searchFocusNode.hasFocus;
      });
    }
  }

  @override
  void dispose() {
    _searchFocusNode.removeListener(_onFocusChange);
    _searchFocusNode.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<LocationItem> get _filteredLocations {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _locations;
    return _locations.where((loc) {
      return loc.title.toLowerCase().contains(query) ||
          loc.fullAddress.toLowerCase().contains(query) ||
          loc.subtitle.toLowerCase().contains(query);
    }).toList();
  }

  void _selectLocation(LocationItem item, {bool fillSearch = true}) {
    setState(() {
      _selectedLocation = item;
      _mapPan = item.mapOffset;
      _showSuggestions = false;
      if (fillSearch) {
        _searchController.text = item.title;
      }
    });
    _searchFocusNode.unfocus();
  }

  void _onMapPanUpdate(DragUpdateDetails details) {
    final newPan = Offset(
      (_mapPan.dx + details.delta.dx / _zoom).clamp(-220.0, 220.0),
      (_mapPan.dy + details.delta.dy / _zoom).clamp(-220.0, 220.0),
    );
    LocationItem nearest = _locations.first;
    double bestDist = (newPan - nearest.mapOffset).distance;
    for (final loc in _locations) {
      final d = (newPan - loc.mapOffset).distance;
      if (d < bestDist) {
        bestDist = d;
        nearest = loc;
      }
    }

    setState(() {
      _mapPan = newPan;
      if (bestDist < 55) {
        _selectedLocation = nearest;
      } else {
        _selectedLocation = LocationItem(
          title: nearest.title,
          subtitle: 'Near ${nearest.title}',
          fullAddress: 'Near ${nearest.fullAddress}',
          shortAddress: nearest.shortAddress,
          mapOffset: newPan,
        );
      }
    });
  }

  void _goToCurrentLocation() {
    setState(() {
      _selectedLocation = _currentLocation;
      _mapPan = _currentLocation.mapOffset;
      _zoom = 1.0;
      _searchController.clear();
      _showSuggestions = false;
    });
    _searchFocusNode.unfocus();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${AppTranslate.tr('centered_on')} ${_currentLocation.shortAddress}'),
          duration: const Duration(seconds: 2),
          backgroundColor: headerGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _changeZoom(double delta) {
    setState(() {
      _zoom = (_zoom + delta).clamp(_minZoom, _maxZoom);
    });
  }

  void _confirmLocation() {
    Navigator.pop(context, _selectedLocation);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE7F2E2),
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: Stack(
              children: [
                // Interactive Map Layer
                Positioned.fill(
                  child: GestureDetector(
                    onTap: () {
                      if (_showSuggestions) {
                        setState(() => _showSuggestions = false);
                      }
                      _searchFocusNode.unfocus();
                    },
                    onPanUpdate: _onMapPanUpdate,
                    child: ClipRect(
                      child: Container(
                        color: const Color(0xFFEFF4EA),
                        child: Transform.scale(
                          scale: _zoom,
                          child: Transform.translate(
                            offset: _mapPan,
                            child: const _MockMapCanvas(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Center Location Pin + Callout Bubble
                IgnorePointer(
                  child: Center(
                    child: _buildCenterPin(),
                  ),
                ),

                // Search Bar + Suggestions Dropdown
                Positioned(
                  top: 14,
                  left: 16,
                  right: 16,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildSearchBar(),
                      if (_showSuggestions) _buildSuggestionsList(),
                    ],
                  ),
                ),

                // My Location Button
                Positioned(
                  top: 82,
                  right: 16,
                  child: _buildCircleControl(
                    icon: Icons.my_location,
                    onTap: _goToCurrentLocation,
                  ),
                ),

                // Zoom Controls
                Positioned(
                  right: 16,
                  bottom: 18,
                  child: _buildZoomControls(),
                ),
              ],
            ),
          ),

          // Bottom Sheet Summary & Confirm Button
          _buildBottomCard(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: headerGreen,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
          child: Row(
            children: [
              Material(
                color: Colors.white.withValues(alpha: 0.22),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.pop(context),
                  child: const SizedBox(
                    width: 44,
                    height: 44,
                    child: Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 24),
              const Icon(
                Icons.location_on,
                color: Colors.white,
                size: 38,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppTranslate.of(context, 'set_location'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppTranslate.of(context, 'set_location_subtitle'),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13.5,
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

  Widget _buildSearchBar() {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),
          const Icon(Icons.search, color: Colors.black87, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              onChanged: (_) => setState(() => _showSuggestions = true),
              style: const TextStyle(fontSize: 16, color: Colors.black87),
              decoration: InputDecoration(
                hintText: AppTranslate.of(context, 'search_location'),
                hintStyle: const TextStyle(
                  color: Color(0xFF757575),
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          IconButton(
            onPressed: () {
              setState(() {
                _searchController.clear();
                _showSuggestions = false;
              });
              _searchFocusNode.unfocus();
            },
            icon: const Icon(Icons.close, color: Colors.black87, size: 21),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionsList() {
    final items = _filteredLocations;
    return Container(
      margin: const EdgeInsets.only(top: 8),
      constraints: const BoxConstraints(maxHeight: 220),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: items.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                AppTranslate.of(context, 'no_locations_found'),
                style: const TextStyle(color: Colors.grey),
              ),
            )
          : ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(vertical: 6),
              itemCount: items.length,
              separatorBuilder: (_, _) => Divider(
                height: 1,
                color: Colors.grey.shade200,
                indent: 48,
              ),
              itemBuilder: (context, index) {
                final item = items[index];
                final isSelected = item.title == _selectedLocation.title;
                return ListTile(
                  dense: true,
                  leading: Icon(
                    Icons.location_on,
                    color: isSelected ? accentGreen : Colors.grey.shade600,
                    size: 22,
                  ),
                  title: Text(
                    item.title,
                    style: TextStyle(
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                  subtitle: Text(
                    item.fullAddress,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  onTap: () => _selectLocation(item),
                );
              },
            ),
    );
  }

  Widget _buildCenterPin() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // White Callout Bubble
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.14),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _selectedLocation.title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                _selectedLocation.subtitle,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: Color(0xFF6B7280),
                ),
              ),
            ],
          ),
        ),
        CustomPaint(
          size: const Size(16, 8),
          painter: _BubbleTailPainter(),
        ),
        const SizedBox(height: 2),
        // Halo + Red Pin
        SizedBox(
          width: 104,
          height: 104,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 98,
                height: 98,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF90CAF9).withValues(alpha: 0.34),
                  border: Border.all(
                    color: const Color(0xFF64B5F6).withValues(alpha: 0.45),
                    width: 1.5,
                  ),
                ),
              ),
              Transform.translate(
                offset: const Offset(0, -10),
                child: const _RedMapPin(),
              ),
            ],
          ),
        ),
        // Offset upward slightly so the pin tip aligns visually with map center
        const SizedBox(height: 46),
      ],
    );
  }

  Widget _buildCircleControl({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: 0.25),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(icon, color: const Color(0xFF2B2B2B), size: 24),
        ),
      ),
    );
  }

  Widget _buildZoomControls() {
    return Container(
      width: 46,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            onTap: () => _changeZoom(0.25),
            child: const SizedBox(
              width: 46,
              height: 44,
              child: Icon(Icons.add, color: Colors.black87, size: 24),
            ),
          ),
          Divider(height: 1, thickness: 1, color: Colors.grey.shade200),
          InkWell(
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
            onTap: () => _changeZoom(-0.25),
            child: const SizedBox(
              width: 46,
              height: 44,
              child: Icon(Icons.remove, color: Colors.black87, size: 24),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomCard(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Selected Location row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.location_on,
                      color: accentGreen,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppTranslate.of(context, 'selected_location'),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _selectedLocation.fullAddress,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1F2937),
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Divider(
                  height: 1,
                  thickness: 1,
                  color: Colors.grey.shade200,
                ),
              ),
              // Current Address row
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    Icons.location_city,
                    color: Colors.blueGrey.shade500,
                    size: 28,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppTranslate.of(context, 'current_address'),
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _currentLocation.shortAddress,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              // Confirm Location button
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: headerGreen,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: _confirmLocation,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: SizedBox(
                          width: 26,
                          height: 26,
                          child: Icon(
                            Icons.check,
                            color: headerGreen,
                            size: 18,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        AppTranslate.of(context, 'confirm_location'),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.2,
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
    );
  }
}

class _BubbleTailPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RedMapPin extends StatelessWidget {
  const _RedMapPin();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Icon(
          Icons.location_on,
          size: 54,
          color: const Color(0xFFD93025),
          shadows: [
            Shadow(
              color: Colors.black.withValues(alpha: 0.28),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        Positioned(
          top: 13,
          child: Container(
            width: 15,
            height: 15,
            decoration: const BoxDecoration(
              color: Color(0xFF9E1C15),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }
}

class _MockMapCanvas extends StatelessWidget {
  const _MockMapCanvas();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        final cx = w / 2;
        final cy = h / 2;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            // Vector roads, Tonle Sap / Mekong river, parks & grid
            Positioned(
              left: -180,
              top: -180,
              width: w + 360,
              height: h + 360,
              child: CustomPaint(
                painter: _PhnomPenhMapPainter(),
              ),
            ),

            // National Highway shield 5 (NW)
            Positioned(
              left: cx - 122,
              top: cy - 118,
              child: const _HighwayBadge(number: '5'),
            ),

            // National Highway shield 1 (SE)
            Positioned(
              left: cx + 132,
              top: cy + 56,
              child: const _HighwayBadge(number: '1'),
            ),

            // National Highway shield 4 (W)
            Positioned(
              left: cx - 154,
              top: cy + 4,
              child: const _HighwayBadge(number: '4'),
            ),

            // Central Market / Railway Station POI
            Positioned(
              left: cx - 160,
              top: cy - 42,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1D6FE2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(
                      Icons.storefront,
                      color: Colors.white,
                      size: 15,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'Central Market\n(Psar Thmei)',
                    style: TextStyle(
                      color: Color(0xFF1E56B0),
                      fontSize: 12.0,
                      fontWeight: FontWeight.w600,
                      height: 1.15,
                    ),
                  ),
                ],
              ),
            ),

            // Royal Palace label
            Positioned(
              left: cx + 48,
              top: cy + 16,
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.account_balance,
                    color: Color(0xFF5A6B7C),
                    size: 24,
                  ),
                  SizedBox(width: 5),
                  Text(
                    'Royal\nPalace',
                    style: TextStyle(
                      color: Color(0xFF3E4C59),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ),

            // Wat Phnom label
            Positioned(
              left: cx - 32,
              top: cy - 110,
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.temple_buddhist,
                    color: Color(0xFF5A6B7C),
                    size: 20,
                  ),
                  SizedBox(width: 4),
                  Text(
                    'Wat Phnom',
                    style: TextStyle(
                      color: Color(0xFF3E4C59),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            // Center City label (English + Khmer)
            Positioned(
              left: cx - 100,
              right: cx - 100,
              top: cy + 28,
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Phnom Penh',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF2B2F36),
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      shadows: [
                        Shadow(color: Colors.white, blurRadius: 4),
                      ],
                    ),
                  ),
                  Text(
                    'ភ្នំពេញ',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF374151),
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      shadows: [
                        Shadow(color: Colors.white, blurRadius: 4),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HighwayBadge extends StatelessWidget {
  final String number;
  const _HighwayBadge({required this.number});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF4B5563), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 3,
          ),
        ],
      ),
      child: Text(
        number,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.bold,
          color: Color(0xFF1F2937),
        ),
      ),
    );
  }
}

class _PhnomPenhMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Base land color
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFEDF2EB),
    );

    // Light green parks & outskirts
    final parkPaint = Paint()..color = const Color(0xFFD6F1C9);
    final softGreenPaint = Paint()..color = const Color(0xFFE1F5D7);

    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.04)
        ..lineTo(w * 0.36, h * 0.08)
        ..lineTo(w * 0.32, h * 0.42)
        ..lineTo(0, h * 0.56)
        ..close(),
      parkPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.68, h * 0.0)
        ..lineTo(w, h * 0.02)
        ..lineTo(w, h * 0.50)
        ..lineTo(w * 0.72, h * 0.46)
        ..close(),
      parkPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.04, h * 0.62)
        ..lineTo(w * 0.34, h * 0.66)
        ..lineTo(w * 0.32, h)
        ..lineTo(0, h)
        ..close(),
      softGreenPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.70, h * 0.56)
        ..lineTo(w, h * 0.52)
        ..lineTo(w, h)
        ..lineTo(w * 0.66, h)
        ..close(),
      parkPaint,
    );

    // Subtle urban street grid (Daun Penh / BKK / Toul Kork style)
    final minorRoad = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final gridLeft = w * 0.25;
    final gridRight = w * 0.66;
    final gridTop = h * 0.22;
    final gridBottom = h * 0.78;
    const step = 26.0;

    for (double x = gridLeft; x <= gridRight; x += step) {
      canvas.drawLine(Offset(x, gridTop), Offset(x, gridBottom), minorRoad);
    }
    for (double y = gridTop; y <= gridBottom; y += step) {
      canvas.drawLine(Offset(gridLeft, y), Offset(gridRight, y), minorRoad);
    }

    // Secondary boulevards (Norodom, Russian Blvd, Mao Tse Tung)
    final secondaryRoad = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(w * 0.06, h * 0.46), Offset(w * 0.68, h * 0.49), secondaryRoad);
    canvas.drawLine(Offset(w * 0.16, h * 0.78), Offset(w * 0.68, h * 0.62), secondaryRoad);
    canvas.drawLine(Offset(w * 0.46, h * 0.08), Offset(w * 0.49, h * 0.92), secondaryRoad);
    canvas.drawLine(Offset(w * 0.56, h * 0.12), Offset(w * 0.57, h * 0.88), secondaryRoad);

    // Tonle Sap + Mekong + Bassac Rivers (Chaktomuk confluence on the east)
    final tonleSap = Path()
      ..moveTo(w * 0.58, 0)
      ..cubicTo(w * 0.62, h * 0.22, w * 0.65, h * 0.36, w * 0.68, h * 0.50);

    final mekong = Path()
      ..moveTo(w * 0.82, 0)
      ..cubicTo(w * 0.75, h * 0.20, w * 0.72, h * 0.36, w * 0.68, h * 0.50)
      ..cubicTo(w * 0.72, h * 0.68, w * 0.78, h * 0.82, w * 0.86, h);

    final bassac = Path()
      ..moveTo(w * 0.68, h * 0.50)
      ..cubicTo(w * 0.64, h * 0.68, w * 0.62, h * 0.84, w * 0.58, h);

    final outerWater = Paint()
      ..color = const Color(0xFF91C8F6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final innerWater = Paint()
      ..color = const Color(0xFF7FBDF2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (final path in [tonleSap, mekong, bassac]) {
      canvas.drawPath(path, outerWater);
      canvas.drawPath(path, innerWater);
    }

    // Main National Highways (yellow with soft border)
    final highwayBorder = Paint()
      ..color = const Color(0xFFD9C679)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final highwayFill = Paint()
      ..color = const Color(0xFFFDF0A6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // NH5 (NW) -> Monivong Blvd -> NH1 (SE)
    final hwy5To1 = Path()
      ..moveTo(w * 0.24, 0)
      ..quadraticBezierTo(w * 0.36, h * 0.28, w * 0.49, h * 0.48)
      ..quadraticBezierTo(w * 0.62, h * 0.58, w * 0.94, h * 0.64);

    // NH4 (W) -> City Center
    final hwy4 = Path()
      ..moveTo(0, h * 0.54)
      ..quadraticBezierTo(w * 0.28, h * 0.50, w * 0.49, h * 0.48);

    // NH6 (NE) across bridge
    final hwy6 = Path()
      ..moveTo(w * 0.49, h * 0.48)
      ..quadraticBezierTo(w * 0.60, h * 0.30, w * 0.78, h * 0.14);

    for (final path in [hwy5To1, hwy4, hwy6]) {
      canvas.drawPath(path, highwayBorder);
      canvas.drawPath(path, highwayFill);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
