import os, re, sys

def to_class_name(name):
    name = name.replace(',', '').strip()
    parts = re.split(r"[\s_]+", name)
    return ''.join(p.capitalize() for p in parts) + 'Screen'

def to_route(name):
    route = re.sub(r"[^a-zA-Z0-9]+", '-', name.strip().lower()).strip('-')
    return '/' + route

# Path to uploaded node list (relative to workspace root)
node_list_path = r'C:\Users\LENOVO\.gemini\antigravity\brain\b58d3d22-b398-488d-b1fb-be47da01eb13\.user_uploaded\node_list.txt'
if not os.path.exists(node_list_path):
    print('Node list not found:', node_list_path)
    sys.exit(1)

screens_dir = os.path.join(os.getcwd(), '..', 'lib', 'screens')
os.makedirs(screens_dir, exist_ok=True)

imports = []
routes = []

with open(node_list_path, encoding='utf-8') as f:
    for line in f:
        line = line.strip()
        if not line:
            continue
        if ',' not in line:
            continue
        name, node_id = line.split(',', 1)
        name = name.strip()
        node_id = node_id.strip()
        class_name = to_class_name(name)
        file_name = f"{class_name.lower()}.dart"
        file_path = os.path.join(screens_dir, file_name)
        with open(file_path, 'w', encoding='utf-8') as dart:
            dart.write(f"/// <code-connect file=\"Figma\" node-id=\"{node_id}\" />\n")
            dart.write("import 'package:flutter/material.dart';\n")
            dart.write("import '../design_tokens.dart';\n\n")
            dart.write(f"class {class_name} extends StatelessWidget {{\n")
            dart.write("  const {class_name}({Key? key}) : super(key: key);\n\n")
            dart.write("  @override\n  Widget build(BuildContext context) {\n")
            dart.write("    return Scaffold(\n")
            dart.write(f"      appBar: AppBar(title: const Text('{name}')),\n")
            dart.write(f"      body: Center(child: const Text('{name}')),\n")
            dart.write("    );\n  }\n}\n")
        imports.append(f"import 'screens/{file_name}';")
        route = to_route(name)
        routes.append(f"    '{route}': (_) => const {class_name}(),")

# Write helper markdown for manual copy‑paste into lib/main.dart
out_path = os.path.join(os.getcwd(), '..', 'generated_routes.md')
with open(out_path, 'w', encoding='utf-8') as out:
    out.write('## Imports to add to lib/main.dart\n')
    out.write('\n'.join(imports))
    out.write('\n\n## Routes map entries to add inside MaterialApp\n')
    out.write('routes: {\n')
    out.write('\n'.join(routes))
    out.write('\n},\n')
print('Generated', len(imports), 'screens and helper file at', out_path)
