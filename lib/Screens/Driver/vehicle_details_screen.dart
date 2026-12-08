import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:fyp/Screens/Driver/vehicle_documents_screen.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';
import 'package:fyp/widgets/contact_action_tile.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/driver_vehicle_service.dart';

import 'add_edit_vehicle_screen.dart';

class VehicleDetailsScreen extends StatefulWidget {
  // Actual database vehicle ID
  final int vehicleId;

  const VehicleDetailsScreen({super.key, required this.vehicleId});

  @override
  State<VehicleDetailsScreen> createState() => _VehicleDetailsScreenState();
}

class _VehicleDetailsScreenState extends State<VehicleDetailsScreen> {
  // ==========================================
  // BACKEND SERVICES
  // ==========================================

  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final vehicleService = DriverVehicleService(protectedApi: protectedApi);

  // Backend se received actual vehicle
  Map<String, dynamic>? _vehicle;

  bool _isLoading = true;
  bool _isBusy = false;

  String? _errorMessage;

  // ==========================================
  // VEHICLE STATUS GETTERS
  // ==========================================

  bool get _isVerified => _vehicle?['isVerified'] == true;

  bool get _isActive => _vehicle?['isActive'] == true;

  bool get _isRemoved => _vehicle?['deletedAt'] != null;

  bool get _hasVehicleType =>
      _vehicle?['vehicleType'] == 'Car' ||
      _vehicle?['vehicleType'] == 'Motorcycle';

  // Latest valid RowVersion available hai?
  bool get _hasValidRowVersion {
    final version = _vehicle?['rowVersion'];

    if (version is! String || version.isEmpty) {
      return false;
    }

    try {
      return base64Decode(version).length == 8;
    } catch (_) {
      return false;
    }
  }

  // Vehicle management actions ki availability
  bool get _canManage =>
      !_isLoading &&
      !_isBusy &&
      _errorMessage == null &&
      _vehicle != null &&
      _hasValidRowVersion &&
      !_isRemoved;

  @override
  void initState() {
    super.initState();

    // Screen open hone par actual vehicle load karo
    loadVehicle();
  }

  // ==========================================
  // LOAD VEHICLE DETAILS
  // ==========================================

  Future<void> loadVehicle() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final vehicle = await vehicleService.getVehicleById(widget.vehicleId);

      if (!mounted) return;

      setState(() {
        _vehicle = vehicle;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        // Failure par purani vehicle data show na karo
        _vehicle = null;

        _errorMessage = 'Unable to load vehicle details.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ==========================================
  // SHOW MESSAGE
  // ==========================================

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // ==========================================
  // EDIT VEHICLE
  // ==========================================

  Future<void> _editVehicle() async {
    if (!_canManage) return;

    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditVehicleScreen(
          initialVehicle: Map<String, dynamic>.from(_vehicle!),
        ),
      ),
    );

    if (!mounted) return;

    // Edit ke baad actual database values retrieve karo
    // Cancel ya uncertain result par bhi refresh karo
    await loadVehicle();
  }

  // ==========================================
  // CONFIRM VEHICLE ACTION
  // ==========================================

  Future<bool> _confirmAction(
    String title,
    String message,
    String buttonText,
  ) async {
    final result = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),

          content: Text(message),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },

              child: const Text('Cancel'),
            ),

            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },

              child: Text(
                buttonText,

                style: TextStyle(
                  color: buttonText == 'Remove' ? Colors.red : AppColors.orange,
                ),
              ),
            ),
          ],
        );
      },
    );

    return result == true;
  }

  // ==========================================
  // COMMON VEHICLE ACTION METHOD
  // ==========================================

  Future<void> _changeVehicleState({
    required String operation,
    required String title,
    required String message,
    required String buttonText,
    required String successMessage,
  }) async {
    if (!_canManage) return;

    // User se confirmation lo
    final confirmed = await _confirmAction(title, message, buttonText);

    if (!mounted || !confirmed || !_canManage) {
      return;
    }

    // Latest version request mein bhejni hai
    final rowVersion = _vehicle!['rowVersion'] as String;

    setState(() {
      _isBusy = true;
    });

    try {
      // Actual backend state change
      final updated = await vehicleService.changeVehicleState(
        widget.vehicleId,
        operation,
        rowVersion,
      );

      if (!mounted) return;

      // Reverify response mein actual result check karo
      if (operation == 'reverify' && updated['isVerified'] != true) {
        _showMessage('Vehicle verification is still incomplete.');
      } else {
        _showMessage(successMessage);
      }

      // Vehicle successfully remove ho gayi
      if (operation == 'remove' && updated['deletedAt'] != null) {
        // Parent screen vehicles dobara load karegi
        Navigator.pop(context, true);
        return;
      }

      // Latest vehicle aur RowVersion retrieve karo
      await loadVehicle();
    } on StateError catch (e) {
      if (!mounted) return;

      // Backend validation ya conflict message
      _showMessage(e.message);

      // Stale RowVersion ho to latest data retrieve karo
      await loadVehicle();
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        'Unable to confirm vehicle update. '
        'Checking latest vehicle status.',
      );

      // Request automatically repeat nahi karni
      await loadVehicle();
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  // ==========================================
  // DEACTIVATE VEHICLE
  // ==========================================

  Future<void> _deactivateVehicle() async {
    if (!_isActive) return;

    await _changeVehicleState(
      operation: 'deactivate',

      title: 'Deactivate Vehicle?',

      message:
          'This vehicle will no longer be available '
          'for offering rides. You can reactivate it later.',

      buttonText: 'Deactivate',

      successMessage: 'Vehicle deactivated successfully.',
    );
  }

  // ==========================================
  // REACTIVATE VEHICLE
  // ==========================================

  Future<void> _reactivateVehicle() async {
    if (_isActive) return;

    await _changeVehicleState(
      operation: 'reactivate',

      title: 'Reactivate Vehicle?',

      message:
          'This vehicle will become active again. '
          'Ride publishing still requires verification '
          'and other eligibility requirements.',

      buttonText: 'Reactivate',

      successMessage: 'Vehicle reactivated successfully.',
    );
  }

  // ==========================================
  // REMOVE VEHICLE
  // ==========================================

  Future<void> _removeVehicle() async {
    await _changeVehicleState(
      operation: 'remove',

      title: 'Remove Vehicle?',

      message:
          'This vehicle will be removed from My Vehicles. '
          'Your previous ride history will be preserved.',

      buttonText: 'Remove',

      successMessage: 'Vehicle removed successfully.',
    );
  }

  // ==========================================
  // REVERIFY VEHICLE
  // ==========================================

  Future<void> _reverifyVehicle() async {
    if (!_isActive || _isVerified || !_hasVehicleType) {
      return;
    }

    await _changeVehicleState(
      operation: 'reverify',

      title: 'Reverify Vehicle?',

      message:
          'HumRah will check the required approved '
          'vehicle documents using its offline demo policy.',

      buttonText: 'Reverify',

      successMessage: 'Vehicle verified successfully.',
    );
  }

  // ==========================================
  // TEMPORARY DOCUMENT NAVIGATION
  // ==========================================
  Future<void> _openVehiclePhotos() async {
    if (_vehicle == null || _isBusy || _isLoading) {
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VehicleDocumentsScreen(
          vehicleId: widget.vehicleId,

          registrationNumber: _vehicle!['registrationNumber']?.toString() ?? '',

          registrationOnly: false,

          canUpload: _canManage && _hasVehicleType,
        ),
      ),
    );

    if (!mounted) return;

    // Actual vehicle verification status refresh karo
    await loadVehicle();
  }

  Future<void> _openRegistration() async {
    if (_vehicle == null || _isBusy || _isLoading) {
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VehicleDocumentsScreen(
          vehicleId: widget.vehicleId,

          registrationNumber: _vehicle!['registrationNumber']?.toString() ?? '',

          registrationOnly: true,

          canUpload: _canManage && _hasVehicleType,
        ),
      ),
    );

    if (!mounted) return;

    // Latest verification aur RowVersion retrieve karo
    await loadVehicle();
  }

  // ==========================================
  // DISPLAY FIELD VALUE
  // ==========================================

  String _getValue(String key) {
    final value = _vehicle?[key];

    if (value == null || value.toString().trim().isEmpty) {
      return 'Not available';
    }

    return value.toString();
  }

  // ==========================================
  // ACTIVE STATUS
  // ==========================================

  String get _activeStatus {
    if (_isRemoved) {
      return 'Removed vehicle';
    }

    if (!_hasValidRowVersion || _vehicle?['isActive'] is! bool) {
      return 'Active status unavailable';
    }

    return _isActive ? 'Active vehicle' : 'Inactive vehicle';
  }

  // ==========================================
  // COMMON CARD
  // ==========================================

  Widget _buildCard(List<Widget> children) {
    return Material(
      color: const Color(0xFFFFFEFC),

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),

        side: const BorderSide(color: AppColors.border),
      ),

      clipBehavior: Clip.antiAlias,

      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }

  // ==========================================
  // READ-ONLY DETAIL
  // ==========================================

  Widget _detail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            label,

            style: const TextStyle(
              color: AppColors.grey,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            value,

            style: const TextStyle(
              color: AppColors.black,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // VEHICLE DETAILS CARD
  // ==========================================

  Widget _buildVehicleDetails() {
    final statusColor = _isVerified
        ? const Color(0xFF20816B)
        : const Color(0xFFAD531D);

    final statusBackground = _isVerified
        ? const Color(0xFFE5F3ED)
        : const Color(0xFFFFF0E4);

    final String verificationStatus;

    if (_vehicle?['isVerified'] is! bool) {
      verificationStatus = 'Verification status unavailable';
    } else {
      verificationStatus = _isVerified
          ? 'Verified (Offline Demo)'
          : 'Verification Required';
    }

    return _buildCard([
      _detail('MAKE', _getValue('make')),

      _detail('MODEL', _getValue('model')),

      _detail('YEAR', _getValue('modelYear')),

      _detail('VEHICLE TYPE', _getValue('vehicleType')),

      _detail('COLOR', _getValue('color')),

      const Divider(color: AppColors.border),

      _detail('REGISTRATION NUMBER', _getValue('registrationNumber')),

      _detail('REGISTRATION AUTHORITY', _getValue('registrationAuthority')),

      _detail('PASSENGER CAPACITY', _getValue('passengerCapacity')),

      // Actual verification status
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),

        decoration: BoxDecoration(
          color: statusBackground,

          borderRadius: BorderRadius.circular(10),
        ),

        child: Text(
          verificationStatus,

          style: TextStyle(
            color: statusColor,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      const SizedBox(height: 12),

      // Actual active/inactive state
      Text(
        _activeStatus,

        style: TextStyle(
          color: _isActive && _hasValidRowVersion && !_isRemoved
              ? const Color(0xFF20816B)
              : AppColors.grey,

          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    ]);
  }

  // ==========================================
  // VEHICLE MANAGEMENT ACTION TILE
  // ==========================================

  Widget _managementTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
    Color color = AppColors.orange,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,

      leading: Icon(icon, color: color),

      title: Text(
        title,

        style: TextStyle(
          color: color,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),

      subtitle: Text(
        subtitle,

        style: const TextStyle(color: AppColors.grey, fontSize: 12),
      ),

      trailing: const Icon(Icons.chevron_right, color: AppColors.grey),

      onTap: _canManage ? onTap : null,
    );
  }

  // ==========================================
  // VEHICLE MANAGEMENT CARD
  // ==========================================

  Widget _buildManagementCard() {
    return _buildCard([
      const Text(
        'Vehicle Management',

        style: TextStyle(
          color: AppColors.black,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),

      const SizedBox(height: 8),

      if (_isRemoved)
        const Text(
          'This vehicle has been removed.',
          style: TextStyle(color: AppColors.grey),
        )
      else if (!_hasValidRowVersion || _vehicle?['isActive'] is! bool)
        const Text(
          'Vehicle management information is unavailable. '
          'Refresh the vehicle or check backend configuration.',

          style: TextStyle(color: AppColors.grey, fontSize: 12),
        )
      else ...[
        // Active vehicle ko deactivate kar sakte hain
        if (_isActive)
          _managementTile(
            title: 'Deactivate Vehicle',

            subtitle: 'Temporarily stop using this vehicle',

            icon: Icons.power_settings_new,

            onTap: _deactivateVehicle,
          )
        // Inactive vehicle ko reactivate kar sakte hain
        else
          _managementTile(
            title: 'Reactivate Vehicle',

            subtitle: 'Make this vehicle active again',

            icon: Icons.refresh,

            onTap: _reactivateVehicle,
          ),

        // Unverified active vehicle ki reverification
        if (_isActive && !_isVerified && _hasVehicleType) ...[
          const Divider(color: AppColors.border),

          _managementTile(
            title: 'Reverify Vehicle',

            subtitle: 'Check required vehicle documents',

            icon: Icons.verified_user_outlined,

            onTap: _reverifyVehicle,
          ),
        ],

        const Divider(color: AppColors.border),

        _managementTile(
          title: 'Remove Vehicle',

          subtitle: 'Remove from your current vehicles',

          icon: Icons.delete_outline,

          color: Colors.red,

          onTap: _removeVehicle,
        ),
      ],
    ]);
  }

  // ==========================================
  // INFORMATION CARD
  // ==========================================

  Widget _buildInformationCard() {
    return _buildCard([
      const Text(
        'Seats offered per ride',

        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.black,
        ),
      ),

      const SizedBox(height: 8),

      const Text(
        'Passenger capacity is the vehicle limit. '
        'Available seats will be selected separately '
        'when offering a ride.',

        style: TextStyle(fontSize: 12, color: AppColors.grey, height: 1.5),
      ),
    ]);
  }

  // ==========================================
  // DISPOSE
  // ==========================================

  @override
  void dispose() {
    api.close();

    super.dispose();
  }

  // ==========================================
  // MAIN SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isBusy,

      child: Scaffold(
        backgroundColor: AppColors.cream,

        body: SafeArea(
          child: Column(
            children: [
              HumRahTopBar(
                showBackButton: true,
                safetyIconOnly: false,

                onMenuTap: () {
                  if (!_isBusy) {
                    Navigator.pop(context);
                  }
                },

                onSafetyTap: () {
                  if (_isBusy) {
                    return;
                  }
                  HumRahTopBar.openSafetyCentre(context);
                },
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      const Text(
                        'Vehicle Details',

                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: AppColors.black,
                        ),
                      ),

                      const SizedBox(height: 15),

                      // LOADING STATE
                      if (_isLoading || _isBusy)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20),

                            child: CircularProgressIndicator(
                              color: AppColors.orange,
                            ),
                          ),
                        )
                      // ERROR STATE
                      else if (_errorMessage != null) ...[
                        Center(
                          child: Text(
                            _errorMessage!,

                            textAlign: TextAlign.center,
                          ),
                        ),

                        Center(
                          child: TextButton(
                            onPressed: loadVehicle,

                            child: const Text(
                              'Retry',

                              style: TextStyle(color: AppColors.orange),
                            ),
                          ),
                        ),
                      ]
                      // ACTUAL VEHICLE DATA
                      else if (_vehicle != null) ...[
                        Text(
                          '${_getValue('make')} '
                          '${_getValue('model')} '
                          '· Registered vehicle',

                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.grey,
                          ),
                        ),

                        const SizedBox(height: 15),

                        _buildVehicleDetails(),

                        const SizedBox(height: 15),

                        ContactActionTile(
                          title: 'Vehicle Images',

                          subtitle: 'Front, Rear and Side photos',

                          onTap: _openVehiclePhotos,
                        ),

                        const SizedBox(height: 15),

                        ContactActionTile(
                          title: 'Registration Documents',

                          subtitle: 'View registration document',

                          onTap: _openRegistration,
                        ),

                        const SizedBox(height: 15),

                        _buildManagementCard(),

                        const SizedBox(height: 15),

                        _buildInformationCard(),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // STICKY EDIT BUTTON
        bottomNavigationBar: SafeArea(
          top: false,

          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),

            child: SizedBox(
              height: 54,
              width: double.infinity,

              child: ElevatedButton(
                onPressed: _canManage ? _editVehicle : null,

                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.orange,
                  foregroundColor: Colors.white,
                  elevation: 0,

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),

                child: const Text(
                  'Edit Vehicle',

                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
