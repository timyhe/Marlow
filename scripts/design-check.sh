#!/bin/bash
# Flags DESIGN.md violations that can be found in code. Prints Xcode-style warnings.
# Usage: scripts/design-check.sh   (exit 1 if anything is flagged)
# A deliberate exception carries "design-check: allow (<reason>)" on the flagged line.
cd "$(dirname "$0")/.." || exit 1
count=0
check() { # message, pattern, files to skip...
  local msg=$1 pat=$2; shift 2
  local ex=(); for f in "$@"; do ex+=(--exclude="$f"); done
  while IFS= read -r line; do
    [ -z "$line" ] && continue
    [[ $line == *"design-check: allow"* ]] && continue
    file=${line%%:*}; rest=${line#*:}; ln=${rest%%:*}
    echo "$PWD/$file:$ln: warning: $msg"
    count=$((count + 1))
  done < <(grep -rnE "$pat" Marlow MarlowWidget --include='*.swift' "${ex[@]}")
}
# Haptics only through Haptics / MarlowHaptic (DESIGN.md › Interaction)
check "play haptics with Haptics.play / .marlowFeedback (DESIGN.md › Interaction)" \
  'UIImpactFeedbackGenerator|UISelectionFeedbackGenerator|UINotificationFeedbackGenerator|\.sensoryFeedback\(' Components.swift
# Flat fills; gradients only for glow/fade effects (DESIGN.md › Surfaces)
check "fills are flat; gradients only for glow/fade effects (DESIGN.md › Surfaces)" \
  'LinearGradient|RadialGradient|AngularGradient' NoteScan.swift WelcomeView.swift
# Colors come from Theme.swift tokens (DESIGN.md › Color)
check "use an adaptive token from Theme.swift (DESIGN.md › Color)" \
  'Color\(red:|UIColor\(red:' Theme.swift SittingDog.swift NoteScan.swift ColorIcons.swift  # illustrations keep fixed art colors
# State changes snap or use Animation.marlow* springs (DESIGN.md › Motion)
check "no fade-ins or non-spring curves for state changes; use Animation.marlow* (DESIGN.md › Motion)" \
  '\.transition\(\.opacity\)|\.easeInOut|\.linear\b'
echo "design-check: $count warning(s)"
[ "$count" -eq 0 ]
