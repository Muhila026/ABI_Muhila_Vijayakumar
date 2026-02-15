import pandas as pd
from pathlib import Path

folder = Path(r"d:\ICBT\ABI\Ass\ABI-Answers\Question-(b)")
input_file = folder / "All_Countries_Jan_August_2025.xlsx"
output_file = folder / "SL_Tourists_2025_Simple.csv"

def convert_excel():
    print(f"Processing: {input_file}")
    df = pd.read_excel(input_file, header=2)
    if "Country" in df.columns and "Total" in df.columns:
        df = df[["Country", "Total"]]
    else:
        df = df[[df.columns[2], df.columns[11]]]
        df.columns = ["Country", "Total"]
    df = df.dropna(subset=["Country"])
    df["Total"] = pd.to_numeric(df["Total"], errors="coerce")
    df = df.dropna(subset=["Total"])
    fixes = {
        'Russian Federation': 'Russia',
        'United States': 'United States of America',
        'Czech Republic': 'Czechia'
    }
    df['Country'] = df['Country'].replace(fixes)
    df.to_csv(output_file, index=False)
    print(f"Success! Saved {len(df)} countries to {output_file.name}")
    print(df.head())

if __name__ == "__main__":
    try:
        convert_excel()
    except Exception as e:
        print(f"Error: {e}")
