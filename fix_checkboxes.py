import re

with open("lib/ui/admin/contractors/contractors_screen.dart", "r") as f:
    text = f.read()

count = text.count("Checkbox(")
print("Total checkboxes:", count)

# We want to replace Checkbox( with Checkbox( visualDensity: const VisualDensity(horizontal: -4, vertical: -4), materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
# but ONLY if it doesn't already have visualDensity
new_text = text.replace("Checkbox(", "Checkbox(\nvisualDensity: const VisualDensity(horizontal: -4, vertical: -4),\nmaterialTapTargetSize: MaterialTapTargetSize.shrinkWrap,")
# Then we will fix the ones that got it twice implicitly (Select All Loaded)
# Select All Loaded originally had "visualDensity: VisualDensity.compact,". We will replace the duplicated visualDensity.

with open("lib/ui/admin/contractors/contractors_screen.dart", "w") as f:
    f.write(new_text)

print("Checkboxes fixed blindly")
