# Halftone Image Converter Using Error Diffusion

<img width="1360" height="801" alt="image" src="https://github.com/user-attachments/assets/0f0ab968-9402-43c0-a74c-697a29c6a2ec" />

A MATLAB-based graphical application that converts grayscale and RGB images into black-and-white halftone images using the **Floyd–Steinberg error diffusion algorithm**. The project was developed for the EE409 Digital Image Processing course at Ankara Yıldırım Beyazıt University.

## Overview

Halftoning represents intermediate grayscale tones using only two pixel levels: black (`0`) and white (`255`). Unlike simple thresholding, error diffusion distributes the quantization error to unprocessed neighboring pixels. This produces spatial dot patterns that help preserve the perceived tonal information of the original image without changing its spatial resolution.

## Features

- Interactive MATLAB graphical user interface (GUI)
- RGB-to-grayscale conversion with weighted color channels
- Floyd–Steinberg error diffusion with an adjustable threshold (0–255)
- Optional serpentine scanning to reduce directional artifacts
- Side-by-side comparison of grayscale input and halftone output
- Mean gray level, MSE, PSNR, and execution-time measurements
- PNG and JPEG output export

## Algorithm

### 1. Grayscale conversion

RGB images are converted into grayscale using:

$$Y = 0.299R + 0.587G + 0.114B$$

Grayscale inputs are used directly. A double-precision working matrix preserves fractional error values during processing.

### 2. Quantization

For each pixel, its current working intensity is compared with the selected threshold `T` (default: `128`):

```matlab
newV = 255 * (oldV >= T);
err = oldV - newV;
```

The binary output is stored as a `uint8` matrix containing only `0` and `255`.

### 3. Error diffusion

The quantization error is distributed to unprocessed neighbors using the Floyd–Steinberg kernel. For left-to-right scanning:

```text
         X       7/16
  3/16   5/16    1/16
```

`X` marks the current pixel. The four weights sum to 1. Each valid neighbor is updated according to:

```matlab
w(ny, nx) = w(ny, nx) + err * weight;
```

Neighbors outside the image are skipped. A pixel is processed using its updated intensity, including errors received from previously processed neighbors.

### 4. Serpentine scanning

When enabled, odd rows are scanned from left to right and even rows from right to left. The horizontal kernel offsets are mirrored along with the scanning direction.

```text
Normal scanning        Serpentine scanning
→ → → → →              → → → → →
→ → → → →              ← ← ← ← ←
→ → → → →              → → → → →
```

## Getting Started

### Requirements

- MATLAB desktop environment with support for `uifigure`, `uiaxes`, and `imshow`.
- The `halftone_gui.m` source file.

### Run the Application

1. Download or clone this repository.
2. Open MATLAB and navigate to the folder containing `halftone_gui.m`.
3. Run the following command in the Command Window:

   ```matlab
   halftone_gui
   ```

4. Click **Load Image** and select a supported 8-bit image (`.png`, `.jpg`, `.jpeg`, `.bmp`, `.tif`, or `.tiff`).
5. Adjust the **Threshold** slider and optionally enable or disable **Serpentine Scan**.
6. Click **Run Error Diffusion** to process the image and view the metrics.
7. Click **Save Output** to export the result. PNG is recommended to preserve the exact black-and-white pixel values.

## Performance Evaluation

The application reports the following metrics after each conversion:

| Metric | Purpose |
| --- | --- |
| Mean Gray (Input / Output) | Compares the average intensity before and after halftoning. |
| MSE | Measures the mean squared pixel difference between the input and output. |
| PSNR (dB) | Expresses pixel-level reconstruction error relative to the maximum pixel intensity. |
| Execution Time (s) | Measures the runtime of the error diffusion algorithm using `tic` and `toc`. |

### Example Result

The course project report includes the following result for `test.jpg`, using a threshold of 128 with serpentine scanning enabled:

| Metric | Reported result |
| --- | ---: |
| Mean Gray – Input | 159.71 |
| Mean Gray – Output | 159.71 |
| MSE | 12,226.0 |
| PSNR | 7.26 dB |
| Execution Time | 0.2234 s |

The matching displayed mean values illustrate close global brightness preservation in this example. The relatively low PSNR is expected because halftoning intentionally replaces grayscale intensities with binary values. These pixel-level metrics do not fully capture perceived halftone quality. Execution time depends on the image size and hardware.

## Code Structure

All GUI components and algorithm logic are implemented in a single MATLAB file, `halftone_gui.m`.

| Function | Responsibility |
| --- | --- |
| `halftone_gui()` | Initializes the interface and application state. |
| `onLoad()` | Loads the image and performs grayscale conversion. |
| `onRun()` | Reads the settings, runs the algorithm, and displays the results and metrics. |
| `runErrorDiffusion(gray, T, serp)` | Implements Floyd–Steinberg error diffusion. |
| `onSave()` | Saves the processed output image. |

The algorithm has **O(H × W)** time complexity, where `H` and `W` are the height and width of the image.

## Limitations and Future Work

- The current implementation assumes standard 8-bit grayscale or RGB input. Higher bit depths and indexed-color images require additional preprocessing.
- The error share assigned to an out-of-bounds neighbor is discarded rather than redistributed.
- Output contains two intensity levels but is stored in an 8-bit matrix; packed 1-bit export could reduce storage requirements.
- Future extensions could include additional error diffusion kernels and perceptual quality metrics.

## Project Information

- **Course:** EE409 – Digital Image Processing
- **University:** Ankara Yıldırım Beyazıt University
- **Project date:** December 2026
- **Team:** Hatice Nur Olgun, Yiğitalp Yılmaz, Yusuf Çelik
