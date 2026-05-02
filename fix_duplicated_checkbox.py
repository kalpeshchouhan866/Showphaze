import re

with open("lib/ui/admin/contractors/contractors_screen.dart", "r") as f:
    text = f.read()

# The incorrect injection was:
# Checkbox(
# visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
# materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,

# We want to replace ANY instance of:
# visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
# materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
# (with varying whitespace) if it's duplicated inside the same Checkbox.

# A simpler way: Find all Checkbox blocks and clean them up
def clean_checkbox(match):
    checkbox_body = match.group(0)
    
    # Check if we have visualDensity: const VisualDensity(horizontal: -4, vertical: -4) multiple times
    parts = re.split(r'visualDensity:\s*const VisualDensity\(horizontal: -4, vertical: -4\),', checkbox_body)
    if len(parts) > 2: # means it appeared more than once!
        # Strip all out and put just one back
        clean_body = re.sub(r'visualDensity:\s*const VisualDensity\(horizontal: -4, vertical: -4\),', '', checkbox_body)
        clean_body = re.sub(r'materialTapTargetSize:\s*MaterialTapTargetSize\.shrinkWrap,', '', clean_body)
        
        # Now add exactly one back
        return clean_body.replace("Checkbox(", "Checkbox(\n                  visualDensity: const VisualDensity(horizontal: -4, vertical: -4),\n                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,")
    
    return checkbox_body

new_text = re.sub(r'Checkbox\([\s\S]*?onChanged:', clean_checkbox, text)

# Also fix the Select All Loaded which uses `visualDensity: VisualDensity.compact`
# Let's clean it up to ensure it only has one visualDensity
def clean_compact_checkbox(match):
    checkbox_body = match.group(0)
    parts1 = re.split(r'visualDensity:\s*const VisualDensity\(horizontal: -4, vertical: -4\),', checkbox_body)
    parts2 = re.split(r'visualDensity:\s*VisualDensity\.compact,', checkbox_body)
    if len(parts1) > 1 and len(parts2) > 1:
        # Both are present! Remove the compact one and duplicate tap targets
        clean_body = re.sub(r'visualDensity:\s*VisualDensity\.compact,', '', checkbox_body)
        # we might have multiple materialTapTargetSize
        clean_body = re.sub(r'materialTapTargetSize:\s*MaterialTapTargetSize\.shrinkWrap,', '', clean_body)
        return clean_body.replace("Checkbox(", "Checkbox(\n                  visualDensity: const VisualDensity(horizontal: -4, vertical: -4),\n                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,")
    return checkbox_body

new_text = re.sub(r'Checkbox\([\s\S]*?onChanged:', clean_compact_checkbox, new_text)


with open("lib/ui/admin/contractors/contractors_screen.dart", "w") as f:
    f.write(new_text)

print("Duplicates fixed")
