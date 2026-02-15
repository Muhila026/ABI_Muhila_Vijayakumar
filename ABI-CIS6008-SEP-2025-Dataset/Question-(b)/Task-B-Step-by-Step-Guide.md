# Task B – Global Tourist Arrival Mapping  
## Step-by-Step Guide (Report + Notes)

**Module:** CIS6008 Analytics and Business Intelligence  
**Brief:** World map showing tourist arrivals to Sri Lanka by country (2025).  
**Data:** `All_Countries_Jan_August_2025.xlsx` → create `SL_Tourists-2025.csv`  
**Tools:** QGIS (vector + base map), CRS: **EPSG:4326**

---

## PART 1 – DATA (Steps 1–4)

### Step 1: Open the Excel file
- Open **All_Countries_Jan_August_2025.xlsx** (from Sri Lanka Tourism Development Board).
- Check which columns have **country name** and **monthly/period-wise tourist numbers**.

### Step 2: Create total arrivals per country
- For each country, **sum** all monthly/period values to get **Total tourist arrivals**.
- Example: if columns are Jan, Feb, … Aug, then  
  **Total = Jan + Feb + … + Aug** for each country.

### Step 3: Build the new CSV (only 2 columns)
- Create a new file **SL_Tourists-2025.csv** with **exactly** two columns:
  - **Country** (or `Country name`)
  - **Total_arrivals** (or `Total tourist arrivals`)
- No extra columns (e.g. no monthly columns in this file).

### Step 4: Clean and prepare
- **Spelling:** Use standard country names (e.g. "United Kingdom" not "UK" if your map uses full names).
- **Match names:** Country names in CSV should match the **name** field in the world boundaries shapefile (e.g. `world-administrative-boundaries.shp`). If the shapefile uses "United Kingdom" and your CSV has "UK", change CSV to "United Kingdom".
- Remove **empty rows** or rows with missing totals.
- Save as **CSV (Comma delimited)** with **UTF-8** encoding so special characters (if any) display correctly in QGIS.

**Checklist:**  
✓ Only 2 columns: Country, Total_arrivals  
✓ One row per country  
✓ No blanks in key columns  
✓ Country names match shapefile

---

## PART 2 – MAP IN QGIS (Steps 5–12)

### Step 5: Open QGIS and set CRS
- Open **QGIS**.
- **Project → Properties → CRS:** set to **EPSG:4326** (WGS 84).  
  (Assignment requirement.)

### Step 6: Add the world boundaries (vector)
- **Layer → Add Layer → Add Vector Layer** (or drag the shapefile).
- Browse to **Question-(b)** folder and add **world-administrative-boundaries.shp** (and its .shp/.dbf/.shx if needed).
- The layer should show world countries.

### Step 7: Add base map (optional but good for clarity)
- **Plugins → Manage and Install Plugins** → search **QuickMapServices** or **OpenStreetMap** → Install.
- **Web → QuickMapServices → OSM → OpenStreetMap** (or similar) to add a basemap.
- Drag the basemap **below** the world boundaries layer so boundaries are on top.

### Step 8: Join CSV to the map
- Right‑click **world-administrative-boundaries** → **Properties → Joins**.
- Click **+**.
  - **Join layer:** (your CSV – add it first via **Layer → Add Layer → Add Delimited Text Layer** if needed).
  - **Join field:** column in CSV that has country name (e.g. `Country`).
  - **Target field:** attribute in shapefile that has country name (e.g. `name` or `country`).
- Click **OK**.  
- Now the map layer has an extra field with **Total_arrivals** (or whatever you named it).

### Step 9: Classify by total tourist arrivals (colour gradient)
- Right‑click **world-administrative-boundaries** → **Properties → Symbology**.
- Change from "Single symbol" to **"Graduated"**.
- **Value:** choose the joined field (e.g. `Total_arrivals`).
- **Color ramp:** choose a clear gradient (e.g. light yellow → dark green or white → blue).  
  **Tip:** Clear contrast = better marks (avoid very similar shades).
- **Mode:** e.g. **Natural Breaks (Jenks)** or **Equal Interval** – try both and pick the clearer one.
- **Classes:** 5–7 classes usually work well (High / Medium-high / Medium / Low / Very low).
- Click **Classify**, then **OK**.

### Step 10: Labels (optional)
- **Layer → Labels → Single labels**.
- **Value:** country name or total arrivals (or both).  
- Use small font so the map stays readable.

### Step 11: Export the map
- **Project → New Print Layout** (or **Layout → Add Map**).
- Add map, legend, title, scale bar, north arrow.
- **Layout → Export as Image/PDF** and save for your report.

### Step 12: Double-check
- CRS = **EPSG:4326**  
- Map is **classified by total tourists arrivals** with a **clear colour gradient**  
- Legend explains what each colour range means

---

## PART 3 – REPORT & ANALYSIS (What to write)

### 3.1 Top contributing countries
- List **top 5–10 countries** by total arrivals (from your CSV or map).
- Include a **small table**: Country | Total arrivals.
- Short sentence for each (e.g. “India contributed the highest number of arrivals, followed by …”).

### 3.2 High, medium, and low tourist-generating regions
- **High:** e.g. South Asia (India), parts of Europe, Russia, China if in data.
- **Medium:** e.g. Middle East, Southeast Asia, some European countries.
- **Low:** e.g. Africa, South America, small island nations – mention specific regions from your map.
- Use the **same class breaks** as in your map (e.g. “High = above X arrivals”).

### 3.3 Spatial patterns (brief discussion)
- **Proximity:** Nearby countries (India, Maldives, etc.) often show higher arrivals (cost, travel time).
- **Connectivity:** Countries with more flights to Sri Lanka may show higher numbers.
- **Markets:** Traditional markets (UK, Germany, China) vs emerging (e.g. Eastern Europe, Middle East).
- **Geography:** Continental pattern – which continents dominate; any clusters.
- Keep it **brief but specific** to what your map shows (refer to your figure: “As shown in Figure X…”).

### 3.4 Critical description (assignment requirement)
- **Critically describe** = not only “what” but “why it might be so” and “what it means.”
- Examples:
  - “The concentration of arrivals from South Asia reflects …”
  - “Limited arrivals from Africa may be due to …”
  - “The map suggests that marketing and air connectivity could be focused on …”

---

## CORRECT HEADINGS AND REPORT FORMAT (from ABI WRIT1 brief)

Use the following format as required by the assessment brief (**ABI writ1.pdf**):

| Element | Requirement |
|--------|-------------|
| **Headings** | **14pt, Bold**, Times New Roman |
| **Body text** | 12pt, Times New Roman |
| **Paper** | A4 |
| **Margins** | 1.5" left, 1" right, top and bottom |
| **Line spacing** | 1.5 |
| **Page numbers** | Bottom, right |
| **Referencing** | Harvard Referencing System (strict) |

Apply the **14pt Bold** heading style to all main report headings (e.g. Introduction, Data and method, Map, Analysis, Conclusion) and to subheadings (e.g. Top contributing countries, Spatial patterns).

---

## REPORT STRUCTURE (Suggested)

1. **Title:** e.g. *Global Tourist Arrival Mapping – Sri Lanka 2025 (Jan–Aug)*  
2. **Introduction:** One short paragraph – aim of the map and data source.  
3. **Data and method:**  
   - Source: All_Countries_Jan_August_2025.xlsx, SL_Tourists-2025.csv.  
   - Cleaning: summed by country, matched country names to world boundaries.  
   - Software: QGIS, CRS EPSG:4326, graduated symbology by total arrivals.  
4. **Map:** Insert your exported map + legend.  
5. **Analysis:**  
   - Top contributing countries (table + text).  
   - High / medium / low regions.  
   - Spatial patterns and critical discussion.  
6. **Conclusion:** 2–3 sentences – main finding and one implication for tourism policy/marketing.

---

## QUICK CHECKLIST

| Item | Done |
|------|------|
| CSV has only Country + Total_arrivals | ☐ |
| Country names match shapefile | ☐ |
| Map uses world vector + base map | ☐ |
| CRS = EPSG:4326 | ☐ |
| Classified by total arrivals (colour gradient) | ☐ |
| Map clear and readable (good contrast) | ☐ |
| Report: top countries, regions, spatial discussion | ☐ |
| Critical description included | ☐ |

---

## FILES YOU SHOULD HAVE

- **All_Countries_Jan_August_2025.xlsx** – original data (from assignment/dataset).
- **SL_Tourists-2025.csv** – your created file (Country, Total_arrivals).
- **world-administrative-boundaries** (.shp and related files) – in Question-(b) folder.
- **Exported map** (PNG/PDF) for the report.

If **All_Countries_Jan_August_2025.xlsx** is not in your dataset folder, get it from your course materials or Moodle. The same steps apply once you have the Excel file.

---

*This guide aligns with the ABI WRIT1 brief (Task B, 20 marks) and the requirement to critically describe the scenario with support of available resources.*
