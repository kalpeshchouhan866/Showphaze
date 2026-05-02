import re

with open("lib/ui/admin/contractors/contractors_screen.dart", "r") as f:
    text = f.read()

# Select All Loaded originally had:
#                                 Checkbox(
#                                   materialTapTargetSize:
#                                       MaterialTapTargetSize.shrinkWrap,
#                                   visualDensity: VisualDensity.compact,

# now it will have:
# Checkbox(
# visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
# materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
#                                   materialTapTargetSize:
#                                       MaterialTapTargetSize.shrinkWrap,
#                                   visualDensity: VisualDensity.compact,

text = text.replace("visualDensity: const VisualDensity(horizontal: -4, vertical: -4),\nmaterialTapTargetSize: MaterialTapTargetSize.shrinkWrap,\n                                  materialTapTargetSize:\n                                      MaterialTapTargetSize.shrinkWrap,\n                                  visualDensity: VisualDensity.compact,", 
                    "visualDensity: const VisualDensity(horizontal: -4, vertical: -4),\nmaterialTapTargetSize: MaterialTapTargetSize.shrinkWrap,")
# Also if whitespace varies we can just use regex

text = re.sub(r'(visualDensity: const VisualDensity\(horizontal: -4, vertical: -4\),\nmaterialTapTargetSize: MaterialTapTargetSize\.shrinkWrap,)([\s\S]{0,100}?)materialTapTargetSize:\s*MaterialTapTargetSize\.shrinkWrap,[\s\S]{0,50}?visualDensity:\s*VisualDensity\.compact,', r'\1', text)

with open("lib/ui/admin/contractors/contractors_screen.dart", "w") as f:
    f.write(text)

print("Checkboxes fixed")
