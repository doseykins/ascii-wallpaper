#!/bin/bash
#
# ASCII Art Wallpaper Generator
# Reads text from a document and creates an ASCII art wallpaper
#

# Configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INPUT_FILE="${1:-$SCRIPT_DIR/document.txt}"
OUTPUT_FILE="${2:-$SCRIPT_DIR/wallpaper.png}"
FONT="${3:-slant}"

# Screen resolution (auto-detect or override)
RESOLUTION=$(xdpyinfo 2>/dev/null | grep dimensions | awk '{print $2}')
if [ -z "$RESOLUTION" ]; then
    RESOLUTION="3840x2160"
fi
WIDTH=$(echo "$RESOLUTION" | cut -d'x' -f1)
HEIGHT=$(echo "$RESOLUTION" | cut -d'x' -f2)

# Colors
BG_COLOR="#1a1a2e"
FG_COLOR="#00ff88"

# Check input file exists
if [ ! -f "$INPUT_FILE" ]; then
    echo "Error: Input file '$INPUT_FILE' not found"
    echo "Usage: $0 [input_file] [output_file] [font]"
    echo "Available fonts: banner, big, block, bubble, digital, lean, mini, script, shadow, slant, small, standard"
    exit 1
fi

echo "Generating ASCII art wallpaper..."
echo "  Input:      $INPUT_FILE"
echo "  Output:     $OUTPUT_FILE"
echo "  Font:       $FONT"
echo "  Resolution: ${WIDTH}x${HEIGHT}"

# Read document and generate ASCII art
ASCII_ART=$(figlet -f "$FONT" -w "$WIDTH" "$(cat "$INPUT_FILE")")

# Create the wallpaper image
convert -size "${WIDTH}x${HEIGHT}" \
    xc:"$BG_COLOR" \
    -font "DejaVu-Sans-Mono" \
    -pointsize 48 \
    -fill "$FG_COLOR" \
    -gravity Center \
    -annotate +0+0 "$ASCII_ART" \
    "$OUTPUT_FILE"

if [ $? -eq 0 ]; then
    echo "Wallpaper created: $OUTPUT_FILE"

    # Set as wallpaper for COSMIC desktop
    COSMIC_BG_CONFIG="$HOME/.config/cosmic/com.system76.CosmicBackground/v1/all"
    if [ -f "$COSMIC_BG_CONFIG" ]; then
        cat > "$COSMIC_BG_CONFIG" << EOF
(
    output: "all",
    source: Path("$OUTPUT_FILE"),
    filter_by_theme: true,
    rotation_frequency: 300,
    filter_method: Lanczos,
    scaling_mode: Zoom,
    sampling_method: Alphanumeric,
)
EOF
        pkill -HUP cosmic-bg 2>/dev/null
        echo "Wallpaper applied (COSMIC)!"
    elif command -v gsettings &> /dev/null; then
        gsettings set org.gnome.desktop.background picture-uri "file://$OUTPUT_FILE"
        gsettings set org.gnome.desktop.background picture-uri-dark "file://$OUTPUT_FILE"
        echo "Wallpaper applied (GNOME)!"
    else
        echo "Note: Could not auto-set wallpaper. Set manually."
    fi
else
    echo "Error creating wallpaper"
    exit 1
fi
