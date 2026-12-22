import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/labour_onboarding/domain/models/labour_onboarding_models.dart';
import 'package:sarjan_construction/features/workforce/domain/models/labour.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_event.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_state.dart';
import 'package:sarjan_construction/features/workforce/presentation/constants/workforce_strings.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/qr_attendance_scanner_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/widgets/labour_photo_widget.dart';

class DigitalLabourCardScreen extends StatefulWidget {
  final Labour labour;

  const DigitalLabourCardScreen({
    super.key,
    required this.labour,
  });

  @override
  State<DigitalLabourCardScreen> createState() =>
      _DigitalLabourCardScreenState();
}

class _DigitalLabourCardScreenState extends State<DigitalLabourCardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _flipController;
  late Animation<double> _flipAnimation;
  bool _isFront = true;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _flipController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  void _flipCard() {
    if (_isFront) {
      _flipController.forward();
    } else {
      _flipController.reverse();
    }
    setState(() {
      _isFront = !_isFront;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final wfBloc = context.watch<WorkforceBloc>();
    final wfState = wfBloc.state;
    final detailRecord = wfState.selectedLabourRecord;
    final activeCard = wfState.activeCard;
    final labour =
        (detailRecord != null && detailRecord.id == widget.labour.id)
            ? wfBloc.mapRecordToLabour(
                detailRecord,
                fallback: widget.labour,
                activeCard: activeCard,
              )
            : widget.labour;

    return BlocListener<WorkforceBloc, WorkforceState>(
      listenWhen: (prev, curr) =>
          (curr.qrVerificationResult != null &&
              curr.qrVerificationResult != prev.qrVerificationResult) ||
          (curr.errorMessage != null && curr.errorMessage != prev.errorMessage),
      listener: (context, state) {
        final err = state.errorMessage;
        if (err != null && err.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(err), backgroundColor: AppPalette.danger),
          );
          context
              .read<WorkforceBloc>()
              .add(const ClearWorkforceMessagesEvent());
          return;
        }
        final res = state.qrVerificationResult;
        if (res != null) {
          final isValid = res['valid'] == true;
          final name = (res['name'] ?? '').toString();
          final msg = (res['message'] ?? '').toString();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(name.isNotEmpty ? '$name · $msg' : msg),
              backgroundColor:
                  isValid ? AppPalette.success : AppPalette.danger,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.digitalLabourCard),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: WorkforceStrings.shareCard,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(WorkforceStrings.labourCardExportedForDigitalVerification),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: context.pSymmetric(h: 5.0, v: 2.5),
          child: Column(
            children: [

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.touch_app_rounded,
                      size: 14,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _isFront
                          ? WorkforceStrings.tapCardToViewEmergencyVerificationDetails
                          : WorkforceStrings.tapCardToViewFrontIdentityDetails,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              GestureDetector(
                onTap: _flipCard,
                child: AnimatedBuilder(
                  animation: _flipAnimation,
                  builder: (context, child) {
                    final angle = _flipAnimation.value * pi;
                    final isUnder = angle > (pi / 2);

                    return Transform(
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001)
                        ..rotateY(angle),
                      alignment: Alignment.center,
                      child: isUnder
                          ? Transform(
                              transform: Matrix4.identity()..rotateY(pi),
                              alignment: Alignment.center,
                              child: _buildCardBack(theme, labour, activeCard),
                            )
                          : _buildCardFront(theme, labour, activeCard),
                    );
                  },
                ),
              ),

              const SizedBox(height: 28),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _flipCard,
                      icon: const Icon(Icons.flip_rounded, size: 16),
                      label: Text(_isFront ? WorkforceStrings.flipToBack : WorkforceStrings.flipToFront),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => const QrAttendanceScannerScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.qr_code_scanner_rounded, size: 16),
                      label: const Text(WorkforceStrings.btnVerifyQr),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: theme.colorScheme.outline.withValues(alpha: 0.15),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        WorkforceStrings.thisDigitalLabourCardIsCryptographically,
                        style: TextStyle(
                          fontSize: 11,
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildCardFront(
      ThemeData theme, Labour labour, LabourCard? activeCard) {
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = theme.colorScheme.onSurface;
    final subTextColor = textColor.withValues(alpha: 0.65);
    final cardSerial = activeCard?.cardNumber ??
        (labour.idDocNumber.isNotEmpty ? labour.idDocNumber : labour.id);
    final skillsLine = [
      if (labour.skillCategory.isNotEmpty) labour.skillCategory,
      if (labour.skillLevel.isNotEmpty) labour.skillLevel,
      if (labour.jobRole.isNotEmpty) labour.jobRole,
    ].join(' · ');
    final altContact = (labour.emergencyContactName.isEmpty &&
            labour.emergencyContactNumber.isEmpty)
        ? '-'
        : '${labour.emergencyContactName} ${labour.emergencyContactNumber.isNotEmpty ? '(${labour.emergencyContactNumber})' : ''}'
            .trim();

    return AspectRatio(
      aspectRatio: 1.586,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: primary.withValues(alpha: 0.3),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: primary.withValues(alpha: 0.12),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Stack(
            children: [
              Positioned(
                right: -18,
                bottom: -18,
                child: Icon(
                  Icons.foundation_rounded,
                  size: 110,
                  color: primary.withValues(alpha: 0.04),
                ),
              ),
              Row(
                children: [
                  Container(width: 6, color: primary),
                  Expanded(
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                          decoration: BoxDecoration(
                            color: primary.withValues(alpha: 0.08),
                            border: Border(
                              bottom: BorderSide(
                                color: primary.withValues(alpha: 0.15),
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.badge_rounded,
                                  color: primary, size: 17),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  WorkforceStrings.sarjanConstruction,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.6,
                                    color: primary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: labour.cardStatus ==
                                          LabourCardStatus.active
                                      ? AppPalette.success
                                      : AppPalette.danger,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  labour.cardStatus.label.toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 8,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    LabourPhotoAvatar(
                                      key: ValueKey(
                                          '${labour.photoDocumentId ?? ''}|${labour.photoUrl ?? ''}'),
                                      name: labour.name,
                                      photoUrl: labour.photoUrl,
                                      width: 78,
                                      height: 96,
                                      isCircular: false,
                                      borderRadius: 10,
                                      backgroundColor:
                                          primary.withValues(alpha: 0.07),
                                      textColor: primary,
                                      fontSize: 32,
                                      border: Border.all(
                                        color: primary.withValues(alpha: 0.35),
                                        width: 1.2,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 7, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppPalette.danger
                                            .withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        'Blood: ${labour.bloodGroup.isNotEmpty ? labour.bloodGroup : '-'}',
                                        style: const TextStyle(
                                          fontSize: 8.5,
                                          fontWeight: FontWeight.w800,
                                          color: AppPalette.danger,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              labour.name,
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w800,
                                                color: textColor,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 5, vertical: 1.5),
                                            decoration: BoxDecoration(
                                              color: primary
                                                  .withValues(alpha: 0.1),
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              cardSerial,
                                              style: TextStyle(
                                                fontSize: 8.5,
                                                fontWeight: FontWeight.w700,
                                                fontFamily: 'monospace',
                                                color: primary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      _soberRow(
                                        'Skills',
                                        skillsLine.isNotEmpty
                                            ? skillsLine
                                            : '-',
                                        subTextColor,
                                        textColor,
                                      ),
                                      _soberRow(
                                        'Mobile',
                                        labour.mobileNumber.isNotEmpty
                                            ? labour.mobileNumber
                                            : '-',
                                        subTextColor,
                                        textColor,
                                      ),
                                      _soberRow(
                                        'Alt Contact',
                                        altContact,
                                        subTextColor,
                                        textColor,
                                      ),
                                      _soberRow(
                                        'Contractor',
                                        labour.contractor.isNotEmpty
                                            ? labour.contractor
                                            : '-',
                                        subTextColor,
                                        textColor,
                                      ),
                                      _soberRow(
                                        'Site',
                                        labour.site.isNotEmpty
                                            ? labour.site
                                            : '-',
                                        subTextColor,
                                        textColor,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCardBack(
      ThemeData theme, Labour labour, LabourCard? activeCard) {
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = theme.colorScheme.onSurface;
    final subTextColor = textColor.withValues(alpha: 0.65);
    final emergencyText = (labour.emergencyContactName.isEmpty &&
            labour.emergencyContactNumber.isEmpty)
        ? '-'
        : '${labour.emergencyContactName} ${labour.emergencyContactNumber.isNotEmpty ? '(${labour.emergencyContactNumber})' : ''}'
            .trim();
    final addressText = labour.currentAddress.isNotEmpty
        ? labour.currentAddress
        : (labour.permanentAddress.isNotEmpty ? labour.permanentAddress : '-');
    final cardSerial = activeCard?.cardNumber ??
        (labour.idDocNumber.isNotEmpty ? labour.idDocNumber : labour.id);

    return AspectRatio(
      aspectRatio: 1.586,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: primary.withValues(alpha: 0.3),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: primary.withValues(alpha: 0.12),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Row(
            children: [
              Container(width: 6, color: primary),
              Expanded(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                      decoration: BoxDecoration(
                        color: primary.withValues(alpha: 0.08),
                        border: Border(
                          bottom: BorderSide(
                            color: primary.withValues(alpha: 0.15),
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.contact_phone_outlined,
                              color: primary, size: 15),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              WorkforceStrings.emergencyCompliance,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.4,
                                color: primary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            'Blood: ${labour.bloodGroup.isNotEmpty ? labour.bloodGroup : '-'}',
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: AppPalette.danger,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _soberRow(
                                    'Mobile',
                                    labour.mobileNumber.isNotEmpty
                                        ? labour.mobileNumber
                                        : '-',
                                    subTextColor,
                                    textColor,
                                  ),
                                  _soberRow(
                                    'Alt Contact',
                                    emergencyText,
                                    subTextColor,
                                    textColor,
                                  ),
                                  _soberRow(
                                    'DOB / Gender',
                                    '${labour.dob.isNotEmpty ? labour.dob : '-'} · ${labour.gender.isNotEmpty ? labour.gender : '-'}',
                                    subTextColor,
                                    textColor,
                                  ),
                                  _soberRow(
                                    'Address',
                                    addressText,
                                    subTextColor,
                                    textColor,
                                  ),
                                  _soberRow(
                                    'Joining',
                                    labour.joiningDate.isNotEmpty
                                        ? labour.joiningDate
                                        : '-',
                                    subTextColor,
                                    textColor,
                                  ),
                                  const Spacer(),
                                  Text(
                                    WorkforceStrings
                                        .propertyOfSarjanConstructionErpReturnIfF,
                                    style: TextStyle(
                                      fontSize: 8,
                                      color: subTextColor,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 88,
                                  height: 88,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: primary.withValues(alpha: 0.35),
                                      width: 1.2,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.qr_code_2_rounded,
                                    color: primary,
                                    size: 76,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  cardSerial,
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    fontFamily: 'monospace',
                                    color: primary,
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
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _soberRow(
      String label, String value, Color labelColor, Color valueColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 1.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 66,
            child: Text(
              label,
              style: TextStyle(fontSize: 9, color: labelColor),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
                color: valueColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
