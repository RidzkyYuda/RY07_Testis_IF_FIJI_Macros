# ZEN CZI → PPT-ready images (DAPI / GFP / DDX4) — Fiji macro

A Fiji/ImageJ macro that takes a ZEN `.czi` image (an Orthogonal Projection exported from ZEN, or a raw Z-stack) and exports presentation-ready overlays and single-channel images. It is built for showing colocalization between **GFP (Alexa 488)** and **DDX4 (Alexa 647)** with **DAPI** as the nuclear counterstain.

The macro is `macro_processing_DAPI_GFP_DDX4.ijm`.

## Features

- Opens a `.czi` with Bio-Formats. If the file still has Z slices, it max-projects them. ZEN Orthogonal Projection files are already 2D and skip this step.
- Uses fixed, user-defined display ranges, so every sample (including the no-primary control) is shown at identical settings.
- Colors: DAPI blue, GFP green, DDX4 magenta. Green + magenta overlap appears white, which is colorblind-friendly.
- Optional scale bar, burned into the PNGs from the file's pixel calibration.
- Writes a processing log (user, computer, timestamp, pixel size, display ranges) next to the outputs.

## Requirements

- [Fiji](https://fiji.sc/) (ImageJ 1.53 or later). Bio-Formats is included in Fiji.
- Enough memory for the file. Set it under `Edit > Options > Memory & Threads` to at least 3x the file size. Stitched images can be several GB.

## Usage

1. Open `macro_processing_DAPI_GFP_DDX4.ijm` in Fiji (`Plugins > Macros > Edit...`) or drag it onto Fiji.
2. Edit the **User settings** block at the top:

   | Variable | Meaning | Default |
   |---|---|---|
   | `chDAPI`, `chGFP`, `chDDX4` | Channel order in the CZI | 1, 2, 3 |
   | `dapiMin/Max` | DAPI display range | 0–12391 |
   | `gfpMin/Max` | GFP display range | 2000–14000 |
   | `ddx4Min/Max` | DDX4 display range | 0–12000 (set from your data) |
   | `addScaleBar` | Burn a scale bar into the PNGs | `true` |
   | `scaleBarUm` | Scale bar length (µm) | 100 |

3. Run the macro, select the `.czi`, then choose a base output folder.

**Tip:** to choose the display ranges, set them on the no-primary control so background stays dark. Then use the same values for all samples.

## Outputs

A sub-folder named after the input file is created in the chosen output folder:

| File | Description |
|---|---|
| `*_Composite.tif` / `*_Composite_for_presentation.png` | DAPI + GFP + DDX4 |
| `*_Ch1_DAPI.tif` / `*_presentation.png` | DAPI (blue) |
| `*_Ch2_GFP.tif` / `*_presentation.png` | GFP (green) |
| `*_Ch3_DDX4.tif` / `*_presentation.png` | DDX4 (magenta) |
| `*_Merge_GFP_DDX4.tif` / `*_presentation.png` | GFP + DDX4 colocalization overlay |
| `*_Ch2_GFP_gray.tif`, `*_Ch3_DDX4_gray.tif` | Grayscale single channels (TIFF only) |
| `*_processing_log.txt` | Run log |

TIFFs keep the original bit depth and display settings for archiving. The PNGs are flattened RGB images for PowerPoint.

## Notes and limitations

- Max projection can produce apparent overlap from signal at different depths. Do not use a max-projection overlay alone as evidence of true colocalization. Consider also showing a single optical slice.
- Display ranges change only how images look. Pixel data in the saved TIFFs is not altered.
- The macro processes one file per run.
- Channel order depends on how the CZI was acquired. Check that `chDAPI`, `chGFP` and `chDDX4` match your file.

## License

Add a license of your choice (for example MIT).

