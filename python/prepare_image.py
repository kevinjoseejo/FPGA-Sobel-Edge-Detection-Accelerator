from PIL import Image
import numpy as np
from pathlib import Path

# Get project directory
PROJECT_DIR = Path(__file__).resolve().parent.parent

# Define input image path
INPUT_IMAGE = PROJECT_DIR / "images" / "input.jpg"

# Load the original image
image = Image.open(INPUT_IMAGE)

# Convert image into grayscale
gray_image = image.convert("L")

# Resize image to 64 x 64
gray_image = gray_image.resize((64, 64))

# Convert image into NumPy array
image_array = np.array(gray_image)

# Display image information
print("Image preprocessing completed!")
print("Image dimensions:", image_array.shape)
print("Total pixels:", image_array.size)
print("Pixel data type:", image_array.dtype)

# Save processed grayscale image
OUTPUT_IMAGE = PROJECT_DIR / "images" / "grayscale_64x64.png"

gray_image.save(OUTPUT_IMAGE)

print("Grayscale image saved successfully!")

# Generate hexadecimal pixel file for SystemVerilog
PIXEL_FILE = PROJECT_DIR / "images" / "input_pixels.mem"

with open(PIXEL_FILE, "w") as file:
    for pixel in image_array.flatten():
        file.write(f"{pixel:02X}\n")

print("Hexadecimal pixel file generated successfully!")
print("Total pixels written:", image_array.size)

# Generate Python Sobel reference output

HEIGHT = 64
WIDTH = 64
THRESHOLD = 100

reference = np.zeros((HEIGHT, WIDTH), dtype=np.uint8)

for row in range(1, HEIGHT - 1):

    for col in range(1, WIDTH - 1):

        # Extract 3x3 pixel window
        p00 = int(image_array[row-1, col-1])
        p01 = int(image_array[row-1, col])
        p02 = int(image_array[row-1, col+1])

        p10 = int(image_array[row, col-1])
        p12 = int(image_array[row, col+1])

        p20 = int(image_array[row+1, col-1])
        p21 = int(image_array[row+1, col])
        p22 = int(image_array[row+1, col+1])

        # Calculate horizontal gradient
        gx = (p02 + 2*p12 + p22) - (p00 + 2*p10 + p20)

        # Calculate vertical gradient
        gy = (p20 + 2*p21 + p22) - (p00 + 2*p01 + p02)

        # Calculate gradient magnitude
        magnitude = abs(gx) + abs(gy)

        # Apply threshold
        if magnitude >= THRESHOLD:
            reference[row, col] = 255
        else:
            reference[row, col] = 0


# Save reference output
REFERENCE_FILE = PROJECT_DIR / "images" / "reference_edges.mem"

with open(REFERENCE_FILE, "w") as file:

    for pixel in reference.flatten():
        file.write(f"{pixel:02X}\n")

print("Python Sobel reference generated successfully!")
print("Reference pixels:", reference.size)

# Compare RTL output with Python reference

RTL_FILE = PROJECT_DIR / "images" / "rtl_output.mem"

# Extract only valid interior pixels from Python reference
valid_reference = reference[1:-1, 1:-1].flatten()

# Read RTL output
rtl_output = np.loadtxt(RTL_FILE, dtype=str)

# Convert hexadecimal values to integers
rtl_output = np.array([int(value, 16) for value in rtl_output])

# Compare outputs
if len(valid_reference) != len(rtl_output):
    print("ERROR: Output count mismatch!")
else:
    mismatches = np.sum(valid_reference != rtl_output)

    print("\nRTL vs Python Comparison")
    print("------------------------")
    print("Python valid outputs:", len(valid_reference))
    print("RTL outputs:", len(rtl_output))
    print("Mismatches:", mismatches)

    if mismatches == 0:
        print("VERIFICATION PASSED: RTL matches Python reference!")
    else:
        print("VERIFICATION FAILED!")

# Step 11: Visualize Sobel results

from PIL import Image, ImageDraw

# Reconstruct RTL output into a 64x64 image
rtl_image = np.zeros((HEIGHT, WIDTH), dtype=np.uint8)

rtl_image[1:-1, 1:-1] = rtl_output.reshape(
    HEIGHT - 2, WIDTH - 2
)

# Save individual images
rtl_output_image = Image.fromarray(rtl_image)
rtl_output_image.save(PROJECT_DIR / "images" / "rtl_edges.png")

reference_image = Image.fromarray(reference)
reference_image.save(PROJECT_DIR / "images" / "python_edges.png")

# Create side-by-side comparison
original = Image.open(
    PROJECT_DIR / "images" / "grayscale_64x64.png"
).convert("RGB")

python_edges = Image.fromarray(reference).convert("RGB")
rtl_edges = Image.fromarray(rtl_image).convert("RGB")

# Enlarge images for easier viewing
scale = 5

original = original.resize((WIDTH * scale, HEIGHT * scale))
python_edges = python_edges.resize((WIDTH * scale, HEIGHT * scale))
rtl_edges = rtl_edges.resize((WIDTH * scale, HEIGHT * scale))

# Create comparison canvas
canvas = Image.new(
    "RGB",
    (WIDTH * scale * 3, HEIGHT * scale + 40),
    "white"
)

draw = ImageDraw.Draw(canvas)

canvas.paste(original, (0, 40))
canvas.paste(python_edges, (WIDTH * scale, 40))
canvas.paste(rtl_edges, (WIDTH * scale * 2, 40))

draw.text((70, 10), "Original Image", fill="black")
draw.text((390, 10), "Python Reference", fill="black")
draw.text((710, 10), "RTL Output", fill="black")

canvas.save(PROJECT_DIR / "images" / "sobel_comparison.png")

print("\nVisualization completed!")
print("Saved: rtl_edges.png")
print("Saved: python_edges.png")
print("Saved: sobel_comparison.png")