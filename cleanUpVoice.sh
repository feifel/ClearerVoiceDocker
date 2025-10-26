#!/bin/bash

# Function to display usage information
usage() {
    echo "Usage: $0 -in INPUT_FILE -out OUTPUT_FILE"
    echo ""
    echo "This script runs the clearvoice-denoise Docker container with the specified input and output files."
    echo ""
    echo "Arguments:"
    echo "  -in    Path to the input audio file"
    echo "  -out   Path for the output audio file"
    echo ""
    echo "Example:"
    echo "  $0 -in /path/to/input.wav -out /path/to/output.wav"
    exit 1
}

# Check if no arguments were provided
if [ $# -eq 0 ]; then
    usage
fi

# Initialize variables
INPUT_FILE=""
OUTPUT_FILE=""

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case "$1" in
        -in)
            INPUT_FILE="$2"
            shift 2
            ;;
        -out)
            OUTPUT_FILE="$2"
            shift 2
            ;;
        *)
            echo "Unknown option: $1"
            usage
            ;;
    esac
done

# Check if required arguments are provided
if [ -z "$INPUT_FILE" ] || [ -z "$OUTPUT_FILE" ]; then
    echo "Error: Both -in and -out arguments are required."
    usage
fi

# Check if input file exists
if [ ! -f "$INPUT_FILE" ]; then
    echo "Error: Input file '$INPUT_FILE' does not exist."
    exit 1
fi

# Create a temporary directory
TEMP_DIR=$(mktemp -d)
echo "Created temporary directory: $TEMP_DIR"

# Get the filename without path for the input file
INPUT_FILENAME=$(basename "$INPUT_FILE")

# Copy input file to temporary directory
cp "$INPUT_FILE" "$TEMP_DIR/in.wav"
echo "Copied input file to temporary directory"

# Create output directory if it doesn't exist
OUTPUT_DIR=$(dirname "$OUTPUT_FILE")
mkdir -p "$OUTPUT_DIR"

# Run the Docker command
echo "Running Docker command..."
docker run --rm --gpus all \
    -v "$TEMP_DIR":/data \
    -v "$PWD/hf_cache":/app/cache \
    -u $(id -u):$(id -g) \
    clearvoice-denoise-cu129 \
    /data/in.wav /data/out.wav

# Check if Docker command was successful
if [ $? -ne 0 ]; then
    echo "Error: Docker command failed."
    rm -rf "$TEMP_DIR"
    exit 1
fi

# Copy output file to desired location
cp "$TEMP_DIR/out.wav" "$OUTPUT_FILE"
echo "Output file copied to: $OUTPUT_FILE"

# Clean up temporary directory
rm -rf "$TEMP_DIR"
echo "Temporary directory removed"

echo "Process completed successfully!"
