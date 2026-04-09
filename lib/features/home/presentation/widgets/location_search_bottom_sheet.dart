import 'dart:async';

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../data/nominatim_service.dart';
import 'confirm_location_bottom_sheet.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Which field is currently being edited
// ─────────────────────────────────────────────────────────────────────────────
enum _ActiveField { from, to }

class LocationSearchBottomSheet extends StatefulWidget {
  /// Optionally pass the user's current location so Nominatim can bias results.
  final LatLng? userLocation;

  const LocationSearchBottomSheet({super.key, this.userLocation});

  @override
  State<LocationSearchBottomSheet> createState() =>
      _LocationSearchBottomSheetState();
}

class _LocationSearchBottomSheetState
    extends State<LocationSearchBottomSheet> {
  // ── Controllers & state ────────────────────────────────────────────────────
  final _fromController = TextEditingController(text: 'Current location');
  final _toController   = TextEditingController();

  final _fromFocus = FocusNode();
  final _toFocus   = FocusNode();

  _ActiveField _active = _ActiveField.to; // "To" is active by default

  // ── Nominatim results ──────────────────────────────────────────────────────
  List<PlaceResult> _results = [];
  bool _isSearching = false;
  Timer? _debounce;

  // ── Selected LatLngs ───────────────────────────────────────────────────────
  LatLng? _fromLatLng;
  LatLng? _toLatLng;

  // ── Design tokens ──────────────────────────────────────────────────────────
  static const _blue       = Color(0xFF1976D2);
  static const _textDark   = Color(0xFF212121);
  static const _textGrey   = Color(0xFF757575);
  static const _borderGrey = Color(0xFFE0E0E0);
  static const _bgGrey     = Color(0xFFF5F5F5);

  @override
  void initState() {
    super.initState();
    // Focus the "To" field when sheet opens (like Uber)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _toFocus.requestFocus();
    });

    _fromFocus.addListener(() {
      if (_fromFocus.hasFocus) {
        setState(() => _active = _ActiveField.from);
        _triggerSearch(_fromController.text);
      }
    });
    _toFocus.addListener(() {
      if (_toFocus.hasFocus) {
        setState(() => _active = _ActiveField.to);
        _triggerSearch(_toController.text);
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _fromController.dispose();
    _toController.dispose();
    _fromFocus.dispose();
    _toFocus.dispose();
    super.dispose();
  }

  // ── Search logic ───────────────────────────────────────────────────────────

  void _onTextChanged(String value) {
    _debounce?.cancel();
    if (value.trim().isEmpty) {
      setState(() {
        _results = [];
        _isSearching = false;
      });
      return;
    }
    setState(() => _isSearching = true);
    _debounce = Timer(const Duration(milliseconds: 450), () => _triggerSearch(value));
  }

  Future<void> _triggerSearch(String query) async {
    if (query.trim().isEmpty) {
      setState(() { _results = []; _isSearching = false; });
      return;
    }
    setState(() => _isSearching = true);
    final results = await NominatimService.searchPlaces(
      query,
      userLocation: widget.userLocation,
    );
    if (mounted) setState(() { _results = results; _isSearching = false; });
  }

  void _onResultTapped(PlaceResult place) {
    setState(() {
      if (_active == _ActiveField.from) {
        _fromController.text = place.displayName;
        _fromLatLng = place.latLng;
        // Move focus to "To" if it's empty
        if (_toController.text.isEmpty) {
          _toFocus.requestFocus();
          _active = _ActiveField.to;
        }
      } else {
        _toController.text = place.displayName;
        _toLatLng = place.latLng;
      }
      _results = [];
    });

    // Open confirm sheet if both fields are filled
    if (_fromController.text.isNotEmpty && _toController.text.isNotEmpty) {
      _openConfirmSheet(place);
    }
  }

  void _openConfirmSheet(PlaceResult toPlace) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: ConfirmLocationBottomSheet(
          fromTitle: _fromController.text,
          fromSubtitle: 'Your current location',
          toTitle: toPlace.displayName,
          toSubtitle: toPlace.fullAddress,
          distance: '—',
          fromLatLng: _fromLatLng,
          toLatLng: _toLatLng ?? toPlace.latLng,
        ),
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          // Drag handle
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 8),

          // ── Header ────────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded,
                      size: 18, color: _textDark),
                  onPressed: () => Navigator.pop(context),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Where are you going?',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: _textDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // ── Route input card ──────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _RouteInputCard(
              fromController: _fromController,
              toController: _toController,
              fromFocus: _fromFocus,
              toFocus: _toFocus,
              active: _active,
              onFromChanged: (v) {
                _active = _ActiveField.from;
                _onTextChanged(v);
              },
              onToChanged: (v) {
                _active = _ActiveField.to;
                _onTextChanged(v);
              },
              onFromClear: () {
                _fromController.clear();
                _fromLatLng = null;
                setState(() { _results = []; });
                _fromFocus.requestFocus();
              },
              onToClear: () {
                _toController.clear();
                _toLatLng = null;
                setState(() { _results = []; });
                _toFocus.requestFocus();
              },
            ),
          ),

          const SizedBox(height: 8),
          const Divider(height: 1, color: _borderGrey),

          // ── Results / recent places ───────────────────────────────────────
          Flexible(child: _buildResultsSection()),

          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildResultsSection() {
    // Loading
    if (_isSearching) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: CircularProgressIndicator(
            color: _blue,
            strokeWidth: 2.5,
          ),
        ),
      );
    }

    // Live search results
    if (_results.isNotEmpty) {
      return ListView.separated(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _results.length,
        separatorBuilder: (_, __) =>
            const Divider(height: 1, indent: 56, color: _borderGrey),
        itemBuilder: (_, i) => _SearchResultTile(
          result: _results[i],
          onTap: () => _onResultTapped(_results[i]),
        ),
      );
    }

    // No results (only if user has typed something)
    final query = _active == _ActiveField.from
        ? _fromController.text
        : _toController.text;

    if (query.trim().isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded, size: 48, color: Colors.grey[300]),
            const SizedBox(height: 12),
            Text(
              'No results for "$query"',
              style: TextStyle(color: _textGrey, fontSize: 14),
            ),
            const SizedBox(height: 4),
            const Text(
              'Try a different spelling or nearby landmark',
              style: TextStyle(color: Color(0xFFBDBDBD), fontSize: 12),
            ),
          ],
        ),
      );
    }

    // Default: recent / saved places
    return _RecentPlacesSection(onTap: _onRecentTapped);
  }

  void _onRecentTapped(String name, String address) {
    final fakeResult = PlaceResult(
      displayName: name,
      fullAddress: address,
      lat: 0,
      lng: 0,
    );
    if (_active == _ActiveField.from) {
      _fromController.text = name;
    } else {
      _toController.text = name;
    }
    setState(() => _results = []);

    if (_fromController.text.isNotEmpty && _toController.text.isNotEmpty) {
      _openConfirmSheet(fakeResult);
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Route input card — the From / To fields with the vertical timeline
// ─────────────────────────────────────────────────────────────────────────────
class _RouteInputCard extends StatelessWidget {
  final TextEditingController fromController;
  final TextEditingController toController;
  final FocusNode fromFocus;
  final FocusNode toFocus;
  final _ActiveField active;
  final ValueChanged<String> onFromChanged;
  final ValueChanged<String> onToChanged;
  final VoidCallback onFromClear;
  final VoidCallback onToClear;

  static const _blue     = Color(0xFF1976D2);
  static const _textDark = Color(0xFF212121);

  const _RouteInputCard({
    required this.fromController,
    required this.toController,
    required this.fromFocus,
    required this.toFocus,
    required this.active,
    required this.onFromChanged,
    required this.onToChanged,
    required this.onFromClear,
    required this.onToClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Timeline icons
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: _blue, width: 2.5),
                ),
              ),
              Container(
                width: 2,
                height: 28,
                margin: const EdgeInsets.symmetric(vertical: 4),
                color: const Color(0xFFBDBDBD),
              ),
              Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: _blue,
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          // Input fields
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _InputRow(
                  controller: fromController,
                  focusNode: fromFocus,
                  hintText: 'Pickup point',
                  isActive: active == _ActiveField.from,
                  onChanged: onFromChanged,
                  onClear: onFromClear,
                ),
                const Divider(height: 12, color: Color(0xFFE0E0E0)),
                _InputRow(
                  controller: toController,
                  focusNode: toFocus,
                  hintText: 'Where to?',
                  isActive: active == _ActiveField.to,
                  onChanged: onToChanged,
                  onClear: onToClear,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InputRow extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hintText;
  final bool isActive;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  static const _blue     = Color(0xFF1976D2);
  static const _textDark = Color(0xFF212121);

  const _InputRow({
    required this.controller,
    required this.focusNode,
    required this.hintText,
    required this.isActive,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            onChanged: onChanged,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: _textDark,
            ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: const TextStyle(fontSize: 14, color: Color(0xFFBDBDBD)),
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
        if (controller.text.isNotEmpty)
          GestureDetector(
            onTap: onClear,
            child: const Icon(Icons.close_rounded, size: 16, color: Color(0xFFBDBDBD)),
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Search result tile (shown while user is typing)
// ─────────────────────────────────────────────────────────────────────────────
class _SearchResultTile extends StatelessWidget {
  final PlaceResult result;
  final VoidCallback onTap;

  static const _textDark = Color(0xFF212121);
  static const _textGrey = Color(0xFF757575);

  const _SearchResultTile({required this.result, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.location_on_rounded,
                color: Color(0xFF1976D2),
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    result.displayName,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _textDark,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (result.fullAddress.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      result.fullAddress,
                      style: const TextStyle(fontSize: 12, color: _textGrey),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.north_west_rounded, size: 14, color: Color(0xFFBDBDBD)),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Recent / saved places section (shown when search is empty)
// ─────────────────────────────────────────────────────────────────────────────
class _RecentPlacesSection extends StatelessWidget {
  final void Function(String name, String address) onTap;

  static const _places = [
    ('Office',           '1901 Thornridge Cir. Shiloh, Hawaii 81063', Icons.work_outline_rounded),
    ('Coffee Shop',      '4140 Parker Rd. Allentown, New Mexico 31134', Icons.coffee_rounded),
    ('Shopping Centre',  '4517 Washington Ave. Manchester, Kentucky 39495', Icons.shopping_bag_outlined),
    ('Shopping Mall',    '4140 Parker Rd. Allentown, New Mexico 31134', Icons.storefront_outlined),
  ];

  const _RecentPlacesSection({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.only(top: 16),
      children: [
        // ── Saved places quick chips ──────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              _QuickChip(label: 'Home',    icon: Icons.home_rounded),
              const SizedBox(width: 10),
              _QuickChip(label: 'Work',    icon: Icons.work_rounded),
              const SizedBox(width: 10),
              _QuickChip(label: '+ Add',   icon: Icons.add_rounded),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Padding(
          padding: EdgeInsets.only(left: 16, bottom: 4),
          child: Text(
            'RECENT',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Color(0xFFBDBDBD),
              letterSpacing: 1.2,
            ),
          ),
        ),
        ..._places.map(
          (p) => _RecentTile(
            name: p.$1,
            address: p.$2,
            icon: p.$3,
            onTap: () => onTap(p.$1, p.$2),
          ),
        ),
      ],
    );
  }
}

class _QuickChip extends StatelessWidget {
  final String label;
  final IconData icon;

  const _QuickChip({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF616161)),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF424242),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentTile extends StatelessWidget {
  final String name;
  final String address;
  final IconData icon;
  final VoidCallback onTap;

  const _RecentTile({
    required this.name,
    required this.address,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: const Color(0xFF616161)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF212121),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    address,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF9E9E9E),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(Icons.history_rounded, size: 18, color: Color(0xFFBDBDBD)),
          ],
        ),
      ),
    );
  }
}
