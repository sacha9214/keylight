"""Écrit Metadata.appintents, que Xcode génère d'habitude (absent des Command Line Tools).

Usage : metadata.py <exécutable de l'extension> <dossier Metadata.appintents>
"""
import json
import re
import subprocess
import sys
from pathlib import Path

MODULE = "KeyLightControls"
INTENTS = {
    "ToggleLightIntent": ("Keyboard Light", "On"),
}
BOOL = {"primitive": {"wrapper": {"typeIdentifier": 1}}}
SET_VALUE = "com.apple.link.systemProtocol.SetValue"


def text(key):
    return {"key": key, "alternatives": []}


def mangled_names(binary):
    """Nom Swift encodé de chaque intent, lu dans l'exécutable compilé."""
    symbols = subprocess.run(["nm", "-j", binary], capture_output=True, text=True, check=True).stdout
    found = {}
    for encoded in re.findall(r"^_\$s(\S+V)N$", symbols, re.M):
        name = subprocess.run(["xcrun", "swift-demangle", "-compact", f"$s{encoded}N"],
                              capture_output=True, text=True, check=True).stdout.strip()
        found[name.removeprefix("type metadata for ")] = encoded
    return found


def action(name, encoded):
    title, parameter = INTENTS[name]
    protocol = [SET_VALUE, {"empty": {}}]
    return {
        "assistantDefinedSchemas": [], "assistantDefinedSchemaTraits": [],
        "authenticationPolicy": 0,
        "availabilityAnnotations": {"LNPlatformNameWildcard": {"introducedVersion": "*"}},
        "effectiveBundleIdentifiers": [],
        "fullyQualifiedTypeName": f"{MODULE}.{name}",
        "identifier": name,
        "isAuthPolExplicit": False, "isDiscoverable": False,
        "mangledTypeName": encoded, "mangledTypeNameV2": encoded,
        "mangledTypeNameByBundleIdentifier": {}, "mangledTypeNameByBundleIdentifierV2": {},
        "openAppWhenRun": False, "outputFlags": 0,
        "parameters": [{
            "capabilities": 0, "dynamicOptionsSupport": 0, "inputConnectionBehavior": 0,
            "isInput": False, "isOptional": False, "name": "value",
            "resolvableInputTypes": [{"kindValue": 0, "valueType": BOOL}],
            "title": text(parameter), "typeSpecificMetadata": [], "valueType": BOOL,
        }],
        "presentationStyle": 0, "requiredCapabilities": [], "supportedModes": 1,
        "systemProtocolMetadata": protocol, "systemProtocolMetadataV2": protocol,
        "systemProtocols": [SET_VALUE],
        "title": text(title), "typeSpecificMetadata": [],
        "visibilityMetadata": {"assistantOnly": False, "isDiscoverable": False},
    }


def main():
    binary, folder = sys.argv[1], Path(sys.argv[2])
    names = mangled_names(binary)
    data = {
        "actions": {name: action(name, names[f"{MODULE}.{name}"]) for name in INTENTS},
        "assistantEntities": [], "assistantIntentNegativePhrases": [], "assistantIntents": [],
        "autoShortcuts": [], "entities": {}, "enums": [], "negativePhrases": [], "queries": {},
        "generator": {"name": "xcode-tools", "version": "27A200c"},
        "shortcutTileColor": 14, "version": 1,
    }
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "extract.actionsdata").write_text(json.dumps(data, indent=2))
    (folder / "version.json").write_text(json.dumps({"toolsVersion": "27A200c", "version": "3.0"}))


main()
