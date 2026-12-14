// LSM/ZEN Export Macro: DAPI / GFP (Alexa488) / DDX4 (Alexa647) from Orthogonal Projection .czi
// Same style as macro_processing1.ijm: User account, computer name, timestamp, sub-folder, log file.
// Colocalization sets: GFP (green) + DDX4 (magenta) overlap = white; plus grayscale single channels.
//
// >>> EDIT THE DISPLAY RANGES BELOW. Use the SAME values for all samples (incl. no-primary control). <<<

var filePath, scaleBarUm;   // shared with helper functions at the bottom

// ---------- User settings ----------
// Channel order in the CZI
chDAPI = 1; chGFP = 2; chDDX4 = 3;

// Display ranges (raw intensity)
dapiMin = 0;     dapiMax = 12391;
gfpMin  = 2000;  gfpMax  = 14000;
ddx4Min = 0;     ddx4Max = 12000;

addScaleBar  = true;     // burned into the PNG presentation files
scaleBarUm   = 100;      // scale bar length in um (stitched tissue: 100-500 is typical)
// -----------------------------------

filePath = File.openDialog("Select your Orthogonal Projection .czi file");
parentOutputDir = getDirectory("Choose base output directory");
rawFileName = File.getName(filePath);

dotIndex = lastIndexOf(rawFileName, ".");
if (dotIndex != -1) {
    baseName = substring(rawFileName, 0, dotIndex);
} else {
    baseName = rawFileName;
}

// Create an individual sub-folder named after the original image
outputDir = parentOutputDir + baseName + File.separator;
if (!File.exists(outputDir)) {
    File.makeDirectory(outputDir);
}

// Retrieve system environment details using Java System properties
currentUser = call("java.lang.System.getProperty", "user.name");
currentComputer = call("java.lang.System.getProperty", "os.name") + " (" + call("java.lang.System.getProperty", "user.home") + ")";

// Get real date and time components using native ImageJ function
getDateAndTime(year, month, dayOfWeek, day, hour, minute, second, msec);
month = month + 1; // Months are 0-indexed (0 = January)
timestamp = "" + year + "-" + month + "-" + day + " " + hour + ":" + minute + ":" + second;

// Clear any existing log buffer and start recording
print("\\Clear");
print("--- PROCESSING LOG ---");
print("Source File:        " + rawFileName);
print("Input Path:         " + filePath);
print("Output Sub-Folder:  " + outputDir);
print("Processed By (User): " + currentUser);
print("System Environment: " + currentComputer);
print("Timestamp:          " + timestamp);
print("Display ranges:     DAPI " + dapiMin + "-" + dapiMax + " | GFP " + gfpMin + "-" + gfpMax + " | DDX4 " + ddx4Min + "-" + ddx4Max);
print("------------------------");

// ==========================================
// 1. EXPORT 3-CHANNEL COMPOSITE
// ==========================================
run("Bio-Formats Importer", "open=[" + filePath + "] color_mode=Composite open_all_series=false");
id = getImageID();
getDimensions(w, h, nc, nz, nt);
print("Image: " + w + " x " + h + ", channels=" + nc + ", z=" + nz);
if (nc < 3) exit("Expected 3 channels, found " + nc);
if (nz > 1) {
    run("Z Project...", "projection=[Max Intensity]");   // only if ZEN file was not already projected
    idProj = getImageID();
    selectImage(id); close();
    id = idProj;
}
getPixelSize(unit, pw, ph);
print("Pixel size: " + pw + " " + unit);

selectImage(id);
Stack.setChannel(chDAPI); run("Blue");    setMinAndMax(dapiMin, dapiMax);
Stack.setChannel(chGFP);  run("Green");   setMinAndMax(gfpMin, gfpMax);
Stack.setChannel(chDDX4); run("Magenta"); setMinAndMax(ddx4Min, ddx4Max);
run("Make Composite");

saveAs("Tiff", outputDir + baseName + "_Composite.tif");
print("Saved: " + baseName + "_Composite.tif");

if (addScaleBar) addBar();
run("Flatten");
saveAs("PNG", outputDir + baseName + "_Composite_for_presentation.png");
print("Saved: " + baseName + "_Composite_for_presentation.png");

run("Close All");  // closes flattened RGB and master composite


// ==========================================
// 2. EXPORT INDIVIDUAL CHANNELS & MERGES
// ==========================================

// --- DAPI (blue) ---
openProjected();
id_dapi = getImageID();
run("Duplicate...", "title=dapi_w duplicate channels=" + chDAPI);
run("Blue"); setMinAndMax(dapiMin, dapiMax);
saveAs("Tiff", outputDir + baseName + "_Ch1_DAPI.tif");
print("Saved: " + baseName + "_Ch1_DAPI.tif");
if (addScaleBar) addBar();
run("Flatten");
saveAs("PNG", outputDir + baseName + "_Ch1_DAPI_presentation.png");
print("Saved: " + baseName + "_Ch1_DAPI_presentation.png");
close();
run("Close All");  // closes everything still open (robust against stale image IDs)

// --- GFP (green) ---
openProjected();
id_gfp = getImageID();
run("Duplicate...", "title=gfp_w duplicate channels=" + chGFP);
run("Green"); setMinAndMax(gfpMin, gfpMax);
saveAs("Tiff", outputDir + baseName + "_Ch2_GFP.tif");
print("Saved: " + baseName + "_Ch2_GFP.tif");
if (addScaleBar) addBar();
run("Flatten");
saveAs("PNG", outputDir + baseName + "_Ch2_GFP_presentation.png");
print("Saved: " + baseName + "_Ch2_GFP_presentation.png");
close();
run("Close All");  // closes everything still open (robust against stale image IDs)

// --- DDX4 (magenta) ---
openProjected();
id_ddx4 = getImageID();
run("Duplicate...", "title=ddx4_w duplicate channels=" + chDDX4);
run("Magenta"); setMinAndMax(ddx4Min, ddx4Max);
saveAs("Tiff", outputDir + baseName + "_Ch3_DDX4.tif");
print("Saved: " + baseName + "_Ch3_DDX4.tif");
if (addScaleBar) addBar();
run("Flatten");
saveAs("PNG", outputDir + baseName + "_Ch3_DDX4_presentation.png");
print("Saved: " + baseName + "_Ch3_DDX4_presentation.png");
close();
run("Close All");  // closes everything still open (robust against stale image IDs)

// --- GFP (grayscale) ---
openProjected();
id_gfpg = getImageID();
run("Duplicate...", "title=gfpgray_w duplicate channels=" + chGFP);
run("Grays"); setMinAndMax(gfpMin, gfpMax);
saveAs("Tiff", outputDir + baseName + "_Ch2_GFP_gray.tif");
print("Saved: " + baseName + "_Ch2_GFP_gray.tif");
run("Close All");  // closes everything still open (robust against stale image IDs)

// --- DDX4 (grayscale) ---
openProjected();
id_ddx4g = getImageID();
run("Duplicate...", "title=ddx4gray_w duplicate channels=" + chDDX4);
run("Grays"); setMinAndMax(ddx4Min, ddx4Max);
saveAs("Tiff", outputDir + baseName + "_Ch3_DDX4_gray.tif");
print("Saved: " + baseName + "_Ch3_DDX4_gray.tif");
run("Close All");  // closes everything still open (robust against stale image IDs)

// --- GFP + DDX4 COLOCALIZATION MERGE (green + magenta, overlap = white) ---
openProjected();
id_coloc = getImageID();
run("Duplicate...", "title=coloc_w duplicate channels=" + minOf(chGFP, chDDX4) + "-" + maxOf(chGFP, chDDX4));
run("Make Composite");
// After duplicating a 2-channel range, channel 1 = lower-numbered original channel
if (chGFP < chDDX4) { gIdx = 1; dIdx = 2; } else { gIdx = 2; dIdx = 1; }
Stack.setChannel(gIdx); run("Green");   setMinAndMax(gfpMin, gfpMax);
Stack.setChannel(dIdx); run("Magenta"); setMinAndMax(ddx4Min, ddx4Max);
saveAs("Tiff", outputDir + baseName + "_Merge_GFP_DDX4.tif");
print("Saved: " + baseName + "_Merge_GFP_DDX4.tif");
if (addScaleBar) addBar();
run("Flatten");
saveAs("PNG", outputDir + baseName + "_Merge_GFP_DDX4_presentation.png");
print("Saved: " + baseName + "_Merge_GFP_DDX4_presentation.png");
close();
run("Close All");  // closes everything still open (robust against stale image IDs)

print("Status: All exports successfully completed by user [" + currentUser + "] at " + timestamp);

// Save the Log Window contents to a text file inside the individual folder
logText = getInfo("log");
File.saveString(logText, outputDir + baseName + "_processing_log.txt");

print("Log file saved successfully inside: " + outputDir);


// ==========================================
// Helper functions
// ==========================================

// Open the CZI as a composite; max-project if it still has Z slices
function openProjected() {
    run("Bio-Formats Importer", "open=[" + filePath + "] color_mode=Composite open_all_series=false");
    idOpen = getImageID();
    getDimensions(ww, hh, cc, zz, tt);
    if (zz > 1) {
        run("Z Project...", "projection=[Max Intensity]");
        idP = getImageID();
        selectImage(idOpen); close();
        selectImage(idP);
    }
}

// Scale bar as overlay on the active image (picked up by Flatten)
function addBar() {
    getDimensions(bw, bh, bc, bz, bt);
    getPixelSize(bu, bpw, bph);
    if (bu == "pixels" || bu == "pixel" || bu == "") return;
    barH = maxOf(4, round(bh / 150));
    fs = maxOf(12, round(bh / 30));
    run("Scale Bar...", "width=" + scaleBarUm + " height=" + barH + " font=" + fs + " color=White background=None location=[Lower Right] bold overlay");
}
