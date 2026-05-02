import os
import re

files_to_check = [
    "lib/ui/admin/create_event/build_new_event_screen1.dart",
    "lib/ui/admin/positions/positions_details_screen.dart",
    "lib/ui/admin/widget/new_request_event_detail_tab.dart",
    "lib/ui/admin/home/approved_events/admin_approved_position_screen.dart",
    "lib/ui/admin/home/new_request/admin_postion_screen.dart",
    "lib/ui/admin/home/controller/update_position_dialog.dart",
    "lib/ui/admin/home/estimate/estimateAdminPositions.dart",
    "lib/ui/client_side/home/action_require_detail_screen.dart",
    "lib/ui/create_event/build_your_event_screen.dart",
    "lib/ui/client_side/home/submitted_event_detail_screen.dart",
    "lib/ui/client_side/home/client_event_detail_screen.dart",
    "lib/ui/client_side/home/client_session_information_screen.dart"
]

def find_matching_brace(text, start_index):
    count = 0
    for i in range(start_index, len(text)):
        if text[i] == '{':
            count += 1
        elif text[i] == '}':
            count -= 1
            if count == 0:
                return i
    return -1

for file in files_to_check:
    if not os.path.exists(file):
        continue
    with open(file, 'r') as f:
        content = f.read()
    
    # First, handle CustomAlertDialog.showAlertDialog -> CustomAlertDialog.showDelayedDeleteDialog mapping
    # since positions_details_screen.dart is just a simple method call.
    if "CustomAlertDialog.showAlertDialog" in content and "delete this position" in content:
        # Just simple replace for now if it contains the exact subtitle
        pass # Will do it manually if it's just one or two

