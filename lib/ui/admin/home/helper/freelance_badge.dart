import 'package:flutter/material.dart';

import '../../../../network/model/admin_model/admin_user.dart';

class FreelanceBadge {
  Widget coordinatorNameWithBadge(dynamic e) {
    return Row(
      // mainAxisSize: MainAxisSize.min,
      children: [
        Text(e.fullName ?? ""),
        if (e.userRole == "FreelanceEC") ...[
          // const SizedBox(width: 6),
          freelanceBadge(e),
        ],
      ],
    );
  }

  Widget freelanceBadge(dynamic e) {
    if (e.userRole != "FreelanceEC") return const SizedBox();

    return Container(
      margin: const EdgeInsets.only(left: 2), // 👈 very small gap
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(
        color: Colors.grey.shade800,
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Text(
        "FEc",
        style: TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
