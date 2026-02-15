# Task C – Georeferencing & Digitizing (STDA Area Map)

## Step-by-Step Technical Workflow

**Module:** CIS6008 Analytics and Business Intelligence (ABI WRIT1)
**Brief:** Georeference the provided aerial/areal image, digitize the **STDA** (Sri Lanka Tourism Development Authority) area and suburbs, and produce an **informative area map** with critical discussion.
**Data:** `SL_Areal_Image_2025.jpg` (Question-(c) folder)
**Tools:** QGIS, Georeferencer GDAL, QuickMapServices (Google Satellite), CRS: **EPSG:5234** (Kandawala / Sri Lanka Grid)

---

## Google Maps / Spatial Visualization Requirements

This task requires map-based visualization, not just images.

### Key Requirements
- Use Google Maps or similar mapping tools.
- Plot locations based on tourism-related data.
- Visualize spatial differences such as:
  - Tourist density
  - Regional variation
  - Infrastructure distribution

### Important Notes
- Images alone are not sufficient.
- You must show proper map layers, labels, and markers.
- Data must be cleaned and accurately positioned.

### Discussion
- Explain spatial patterns.
- Highlight regional tourism strengths and weaknesses.
- Support your analysis with visual evidence.

---

## Critical Pre-Step: Understanding Your CRS

Your brief mandates **CRS: EPSG:5234 (Kandawala / Sri Lanka Grid)**. This is an older, local projection for Sri Lanka.

| Code                | Use                                                                                                 |
| ------------------- | --------------------------------------------------------------------------------------------------- |
| **EPSG:5234** | **Kandawala / Sri Lanka Grid** – **Required by the brief.** Set this before you start. |
| EPSG:5233           | SLD99 – do not use for this task.                                                                  |
| EPSG:4326           | WGS 84 (GPS) – do not use for Task C.                                                              |

**You must set EPSG:5234 before you start working.**

---

## Phase 1: Project Setup and Base Imagery Acquisition


### Step 2: Install / activate required plugins

- Open **QGIS**.
- Go to **Plugins → Manage and Install Plugins**.
- Search and install / enable:
  1. **QuickMapServices** (recommended by the brief for basemaps / Google imagery).
  2. **Georeferencer GDAL** (usually built-in; ensure it is **enabled**/checked).

### Step 3: Set the project CRS (crucial)

- Go to **Project → Properties → CRS**.
- Enable **“On the fly” CRS transformation**.
- Search for **EPSG:5234** – **Kandawala / Sri Lanka Grid**.
- Select it and click **Apply**.
  All future layers will conform to the Sri Lankan grid required by the brief.

### Step 4: Load a basemap for reference

- Go to **Web → QuickMapServices → Settings**.
- Open the **“More services”** tab and click **“Get contributed pack”** (if you have not already).
- Then: **Web → QuickMapServices → Google → Google Satellite**.
- **Note:** This is your reference for picking GCPs. The basemap may display in EPSG:3857; your **project** remains **EPSG:5234**.

---

## Phase 2: Georeferencing the STDA Area Image

**You cannot digitize without doing this first.** This is the highest weighted technical step in the marking criteria for Task C.

### Step 5: Open the Georeferencer

- **Raster → Georeferencer** (or **Raster → Georeferencer → Georeferencer**).
- A new window opens.

### Step 6: Open the target raster image

- In the Georeferencer window, click the **Open Raster** button (leftmost icon).
- Navigate to the image in your dataset: **SL_Areal_Image_2025.jpg** (Question-(c) folder).
- If QGIS asks for a CRS for the image, click **Cancel** – the image has no CRS yet.

### Step 7: Configure transformation settings (before adding points)

- In the Georeferencer window: **Settings → Transformation settings**.
- Set:
  - **Transformation type:** **Polynomial 1** (or **Linear** if the image is not severely distorted).
  - **Resampling method:** **Cubic** (better visual result for background maps).
  - **Target SRS:** Click the CRS button and select **EPSG:5234 (Kandawala / Sri Lanka Grid)**. **Must match the brief.**
  - **Output raster:** Click **…** and save to your **Georeferencing** folder (e.g. `STDA_Base_Georef.tif`).
  - Tick **“Load in QGIS when done”**.
- Click **OK**.

### Step 8: Add Ground Control Points (GCPs)

- **Zoom in** in the Georeferencer window to the STDA area in the image.
- Choose a **distinct, sharp location** (e.g. corner of a large building, road intersection).
- Click the **Add Point** tool.
- Click the **exact spot** on your raster image.
- In the **“Enter Map Coordinates”** dialog: **do not type coordinates manually** unless you have exact survey data.
- Click **“From Map Canvas”**.
- The Georeferencer window minimizes. In the **main QGIS window**, zoom into the **Google Satellite** basemap and find the **same** intersection or building corner.
- Click on it. The coordinates (**EPSG:5234**) are filled in automatically.
- Click **OK**.
- **Repeat for at least 4 points.** Place points at **corners and centre** of the image. **Spread them out evenly** – do not cluster in one corner.

### Step 9: Execute georeferencing

- Check the **Residual (pixel error)** in the GCP table at the bottom. If any point has a very high error (e.g. >10–15 pixels), review or correct that point.
- When satisfied, click the **green Play** button (**Start Georeferencing**).
- The georeferenced image will load into the main QGIS map and overlay correctly on the Sri Lanka basemap.

---

## Phase 3: Digitizing and Creating the Informative Map

### Step 10: Create the vector layer for digitizing

- **Layer → Create Layer → New Shapefile Layer**.
- **File name:** Save as **STDA_Digitized_Area.shp** in your **Digitized_Layers** folder.
- **Geometry type:** **Polygon** (you are mapping areas/suburbs).
- **CRS:** **EPSG:5234** (verify it is selected).
- **Attributes:** Add the columns **required by the brief**:

| Name           | Type         | Purpose                                         |
| -------------- | ------------ | ----------------------------------------------- |
| **id**   | Integer      | Auto-increment or fill during/after digitizing. |
| **name** | String/Text  | Name of the suburb/location.                    |
| **type** | String/Text  | e.g. Commercial, Administrative, Suburb.        |
| **size** | Real/Decimal | Area in m² or hectares.                        |

- Click **OK**.

### Step 11: Enable advanced digitizing and snapping

- Ensure the **Digitizing** toolbar is visible: **View → Toolbars → Digitizing**.
- **Project → Snapping Options** (or **Settings → Snapping Options**).
- Enable snapping for **STDA_Digitized_Area**:
  - **Mode:** To vertex and segment.
  - **Tolerance:** e.g. **5.00000** map units.
  - **Avoid overlap:** Check this (keeps polygons clean).

### Step 12: Digitize the features

- Select the **STDA_Digitized_Area** layer.
- Click **Toggle Editing** (yellow pencil).
- Click **Add Polygon Feature**.
- **Trace** the boundaries of the STDA area or suburbs on the georeferenced image.
- When you close the polygon (right-click to finish), the attribute dialog appears.
- Enter **id**, **name**, **type**, and **size**.**Tip:** You can set **size** to 0 and calculate later with the **$area** function in the attribute table.
- Repeat until the area of interest is fully mapped.

#### How to Calculate Area Automatically (using $area):
1.  Right-click **STDA_Digitized_Area** and select **Open Attribute Table**.
2.  Click the **Toggle Editing** mode (pencil icon) if it's not already active.
3.  Click the **Open Field Calculator** icon (looks like an abacus).
4.  Check the box **"Update existing field"**.
5.  Select **"size"** from the dropdown list.
6.  In the large expression box on the left, type: `$area`
    *(This calculates the area in square meters because your CRS is EPSG:5234)*.
7.  Click **OK**. The column will fill with numbers.
8.  Click the **Save Edits** icon (floppy disk) to save your work.

### Step 13: Style the map (the “informative” element)

- Right-click **STDA_Digitized_Area → Properties → Symbology**.
- Use a **semi-transparent fill** (e.g. light blue at 50%) so the satellite image shows through.
- Set **outline** (e.g. red or black) so boundaries are clear.
- **Labels:** **Layer → Labels → Single labels**. Set the value to **name** (or **type**). This makes the map informative without overloading the legend.

---

## Phase 4: Layout and Submission (The “Area Map”)

### Step 14: Create the final map layout

- **Project → New Print Layout**. Name it e.g. **STDA_Informative_Map**.
- **Add Map:** Click **Add Map** and draw a rectangle for the map extent.
- **Mandatory elements** (check marking criteria):
  1. **North arrow:** Add Item → Add North Arrow.
  2. **Scale bar:** Add Item → Add Scale Bar. Use units appropriate for EPSG:5234 (e.g. metres).
  3. **Legend:** Add Item → Add Legend. Include only relevant layers (digitized layer, basemap if required).
  4. **Title:** e.g. **“Informative Area Map – STDA and Suburbs”**.

### Step 15: Export and name the PDF

- **Layout → Export as PDF**.
- **Naming (as per brief):** **[StudentID] [ModuleCode] [AssessmentID].pdf**
  Example: `st12345678 CIS6008 WRIT1.pdf`
  (Use your actual student ID and the codes given in your brief.)

---

## Summary Checklist for Task C (To secure marks)

| Technical requirement         | How to achieve it (step)                                                                               | Status |
| ----------------------------- | ------------------------------------------------------------------------------------------------------ | ------ |
| **CRS: EPSG:5234**      | Set in Project Properties and in Georeferencer output (Steps 3, 7).                                    | ☐     |
| **Georeferencing**      | Done before digitizing; GCPs from map canvas (Steps 5–9).                                             | ☐     |
| **Basemap / Google**    | QuickMapServices → Google Satellite (Step 4).                                                         | ☐     |
| **Digitizing**          | New Shapefile → Polygon, EPSG:5234 (Step 10).                                                         | ☐     |
| **Attribute columns**   | **id**, **name**, **type**, **size** – all present and filled (Steps 10, 12). | ☐     |
| **Plugins**             | QuickMapServices (and Georeferencer GDAL) installed/used.                                              | ☐     |
| **Layout**              | North arrow, scale bar, legend, title (Step 14).                                                       | ☐     |
| **PDF name**            | [StudentID] [ModuleCode] [AssessmentID].pdf (Step 15).                                                 | ☐     |
| **Critical discussion** | Written analysis: “How does STDA geo-location contribute to operations?”                             | ☐     |

---

## Critical Discussion (Report – significant marks)

The **critical discussion** is worth a large share of the marks. Use the map you created as **evidence**.

- **Do not** only describe the map (“there is a building here”).
- **Do** analyse the **strategic advantage** of the location using your map and data, for example:
  - *“As shown in Figure 1, the STDA is located within X kilometres of the airport/hub, facilitating …”*
  - Link **proximity**, **access**, **visibility**, and **connectivity** to tourism operations and planning.

---

## Files you should have (Question-(c))

- **SL_Areal_Image_2025.jpg** – original image (dataset).
- **STDA_Base_Georef.tif** (or similar) – georeferenced raster (in Georeferencing folder).
- **STDA_Digitized_Area.shp** (+ .shx, .dbf, .prj, etc.) – in Digitized_Layers folder.
- **Exported PDF** – named **[StudentID] [ModuleCode] [AssessmentID].pdf** for submission.

---

*This guide follows the assessment brief and mandated tools (QGIS, Google Earth/QuickMapServices, CRS EPSG:5234) for Task C. Use it together with the ABI WRIT1 report formatting (14pt bold headings, 12pt body, Harvard referencing) for the written part.*
