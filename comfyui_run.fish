#!/usr/bin/fish
## Set Browser app
set -l browser "zen-browser"


# Define project configurations
# Format: "Project Name|Input Path|Output Path"
set -l projects \
    "Reel2025|$reel2025/input|$reel2025/output" \
    "Default|$comfydir/input|$comfydir/output"

# To setup localized workflows to the project use
# For each project, create a symlink
#ln -s $HOME/Projects/PROJECTNAME/projects/comfy $HOME/AI-Models/ComfyUI/user/default/workflows/PROJECTNAME

# Define quality presets
# Format: "Preset Name|Flags|Description"
set -l quality_presets \
    "Qwen|--lowvram|Qwen + Lora" \
    "Asset (Fast)|--highvram|Fast iteration, auto precision" \
    "Qwen (FP32)|--normalvram --force-fp32|Maximum quality for final output" \
    "Quality (FP32)|--highvram --force-fp32|Maximum quality for final output" \
    "Video (WAN)|--highvram --force-fp16 --fp8_e4m3fn-text-enc|Optimized for WAN video generation" \
    "Sage Attention (Experimental)|--highvram --use-sage-attention --disable-xformers|Requires sage-attn package installed" \
    "Custom|ASK|Manually enter flags"

# Display project menu
echo "Select a project:"
echo "================="
for i in (seq (count $projects))
    set -l project_name (string split "|" $projects[$i])[1]
    echo "$i) $project_name"
end
echo ""

# Get project selection
read -P "Enter project number: " project_selection

# Validate project selection
if test -z "$project_selection" -o "$project_selection" -lt 1 -o "$project_selection" -gt (count $projects)
    echo "Invalid selection. Exiting."
    exit 1
end

# Parse selected project
set -l selected_project $projects[$project_selection]
set -l project_info (string split "|" $selected_project)
set -l project_name $project_info[1]
set -l input_dir $project_info[2]
set -l output_dir $project_info[3]

echo ""
echo "Selected Project: $project_name"
echo ""

# Display quality preset menu
echo "Select quality preset:"
echo "======================"
for i in (seq (count $quality_presets))
    set -l preset_info (string split "|" $quality_presets[$i])
    set -l preset_name $preset_info[1]
    set -l preset_desc $preset_info[3]
    echo "$i) $preset_name - $preset_desc"
end
echo ""

# Get quality selection
read -P "Enter quality preset number: " quality_selection

# Validate quality selection
if test -z "$quality_selection" -o "$quality_selection" -lt 1 -o "$quality_selection" -gt (count $quality_presets)
    echo "Invalid selection. Exiting."
    exit 1
end

# Parse selected quality preset
set -l selected_quality $quality_presets[$quality_selection]
set -l quality_info (string split "|" $selected_quality)
set -l quality_name $quality_info[1]
set -l perf_flags $quality_info[2]
set -l quality_desc $quality_info[3]

# Handle custom flags
if test "$perf_flags" = "ASK"
    echo ""
    read -P "Enter custom flags: " perf_flags
    set quality_desc "Custom: $perf_flags"
end

echo ""
echo "================================"
echo "Configuration Summary:"
echo "================================"
echo "Project: $project_name"
echo "Input: $input_dir"
echo "Output: $output_dir"
echo "Quality: $quality_name"
echo "Settings: $quality_desc"
echo "================================"
echo ""

# Create directories if they don't exist
mkdir -p $input_dir
mkdir -p $output_dir

# Move to ComfyUI directory
cd $comfydir

# Enter python venv
source $comfydir/venv/bin/activate.fish

# Launch ComfyUI with custom input/output directories and performance settings
# Split perf_flags into an array for proper argument passing
# Use -- to prevent flags from being interpreted as string split options
set -l flags_array (string split " " -- $perf_flags)

python main.py \
    --input-directory $input_dir \
    --output-directory $output_dir \
    $flags_array \
    &

sleep 10
$browser
