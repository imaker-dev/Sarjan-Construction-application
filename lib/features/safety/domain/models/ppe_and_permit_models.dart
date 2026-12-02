import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';

enum PpeCategory {
  headProtection('Head Protection (Helmets)', Icons.engineering_outlined),
  footProtection('Foot Protection (Safety Boots)', Icons.snowshoeing_outlined),
  fallProtection('Fall Protection (Full Body Harness)', Icons.shield_outlined),
  eyeProtection('Eye & Face Protection (Goggles)', Icons.visibility_outlined),
  handProtection('Hand Protection (Gloves)', Icons.front_hand_outlined),
  respiratory('Respiratory Protection (Masks)', Icons.masks_outlined);

  final String label;
  final IconData icon;
  const PpeCategory(this.label, this.icon);
}

enum PpeCondition {
  newlyIssued('New / Good Condition', AppPalette.success),
  acceptable('Acceptable / Usable', Colors.blue),
  wornOut('Worn Out / Needs Attention', Colors.amber),
  defective('Defective / Replace Immediately', AppPalette.danger);

  final String label;
  final Color color;
  const PpeCondition(this.label, this.color);
}

class PpeItem extends Equatable {
  final String id;
  final String itemName;
  final PpeCategory category;
  final String sizeOrSpec;
  final int inStockQuantity;
  final int totalIssued;
  final String standardCode;
  final String? lastInspectedDate;

  const PpeItem({
    required this.id,
    required this.itemName,
    required this.category,
    required this.sizeOrSpec,
    required this.inStockQuantity,
    required this.totalIssued,
    required this.standardCode,
    this.lastInspectedDate,
  });

  @override
  List<Object?> get props => [
        id,
        itemName,
        category,
        sizeOrSpec,
        inStockQuantity,
        totalIssued,
        standardCode,
        lastInspectedDate,
      ];
}

class PpeIssuanceRecord extends Equatable {
  final String id;
  final String labourId;
  final String labourName;
  final String trade;
  final String ppeItemId;
  final String ppeItemName;
  final String size;
  final int quantity;
  final String issuedDate;
  final String expectedReplacementDate;
  final String issuedBy;
  final PpeCondition condition;
  final bool isAcknowledged;

  const PpeIssuanceRecord({
    required this.id,
    required this.labourId,
    required this.labourName,
    required this.trade,
    required this.ppeItemId,
    required this.ppeItemName,
    required this.size,
    required this.quantity,
    required this.issuedDate,
    required this.expectedReplacementDate,
    required this.issuedBy,
    this.condition = PpeCondition.newlyIssued,
    this.isAcknowledged = true,
  });

  @override
  List<Object?> get props => [
        id,
        labourId,
        labourName,
        trade,
        ppeItemId,
        ppeItemName,
        size,
        quantity,
        issuedDate,
        expectedReplacementDate,
        issuedBy,
        condition,
        isAcknowledged,
      ];
}

enum PermitType {
  hotWork('Hot Work (Welding/Cutting)', Icons.local_fire_department_outlined, Colors.deepOrange),
  workAtHeight('Work at Height (> 2m)', Icons.stairs_outlined, Colors.blue),
  confinedSpace('Confined Space Entry', Icons.fence_outlined, Colors.purple),
  electrical('High-Voltage Electrical Work', Icons.electric_bolt_outlined, Colors.amber),
  excavation('Deep Trench & Excavation', Icons.terrain_outlined, Colors.brown);

  final String label;
  final IconData icon;
  final Color color;
  const PermitType(this.label, this.icon, this.color);
}

enum PermitStatus {
  requested('Pending Approval', Colors.amber),
  approved('Approved & Active', AppPalette.success),
  suspended('Suspended', Colors.deepOrange),
  closed('Closed & Restored', Colors.grey);

  final String label;
  final Color color;
  const PermitStatus(this.label, this.color);
}

class PermitToWork extends Equatable {
  final String id;
  final PermitType type;
  final String title;
  final String site;
  final String workArea;
  final String contractor;
  final String responsibleSupervisor;
  final String plannedStart;
  final String plannedEnd;
  final PermitStatus status;
  final List<String> requiredControls;
  final String requestedBy;
  final String? approvedBy;
  final String? approvalTimestamp;

  const PermitToWork({
    required this.id,
    required this.type,
    required this.title,
    required this.site,
    required this.workArea,
    required this.contractor,
    required this.responsibleSupervisor,
    required this.plannedStart,
    required this.plannedEnd,
    required this.status,
    required this.requiredControls,
    required this.requestedBy,
    this.approvedBy,
    this.approvalTimestamp,
  });

  PermitToWork copyWith({
    String? id,
    PermitType? type,
    String? title,
    String? site,
    String? workArea,
    String? contractor,
    String? responsibleSupervisor,
    String? plannedStart,
    String? plannedEnd,
    PermitStatus? status,
    List<String>? requiredControls,
    String? requestedBy,
    String? approvedBy,
    String? approvalTimestamp,
  }) {
    return PermitToWork(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      site: site ?? this.site,
      workArea: workArea ?? this.workArea,
      contractor: contractor ?? this.contractor,
      responsibleSupervisor: responsibleSupervisor ?? this.responsibleSupervisor,
      plannedStart: plannedStart ?? this.plannedStart,
      plannedEnd: plannedEnd ?? this.plannedEnd,
      status: status ?? this.status,
      requiredControls: requiredControls ?? this.requiredControls,
      requestedBy: requestedBy ?? this.requestedBy,
      approvedBy: approvedBy ?? this.approvedBy,
      approvalTimestamp: approvalTimestamp ?? this.approvalTimestamp,
    );
  }

  @override
  List<Object?> get props => [
        id,
        type,
        title,
        site,
        workArea,
        contractor,
        responsibleSupervisor,
        plannedStart,
        plannedEnd,
        status,
        requiredControls,
        requestedBy,
        approvedBy,
        approvalTimestamp,
      ];
}
