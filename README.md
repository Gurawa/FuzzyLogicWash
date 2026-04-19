# Fuzzy Logic Washing Machine Cycle Time (MATLAB)

This project implements a **Mamdani fuzzy logic system** to determine washing cycle time based on:

- Dirt level
- Load size

The implementation uses the **MATLAB Fuzzy Logic Toolbox** and satisfies all assignment requirements.

## 1) Problem Setup

### Inputs

- **Dirt Level** in range [0, 10]
  - Low: `trapmf [0 0 2 4]`
  - Medium: `trimf [3 5 7]`
  - High: `trapmf [6 8 10 10]`

- **Load Size** in range [0, 10]
  - Small: `trapmf [0 0 2 4]`
  - Medium: `trimf [3 5 7]`
  - Large: `trapmf [6 8 10 10]`

### Output

- **Cycle Time** in range [0, 120] minutes
  - Short: `trapmf [0 0 20 45]`
  - Medium: `trimf [35 60 85]`
  - Long: `trapmf [75 95 120 120]`

## 2) Fuzzy Rule Base (9 Rules)

1. If DirtLevel is Low and LoadSize is Small then CycleTime is Short
2. If DirtLevel is Low and LoadSize is Medium then CycleTime is Short
3. If DirtLevel is Low and LoadSize is Large then CycleTime is Medium
4. If DirtLevel is Medium and LoadSize is Small then CycleTime is Medium
5. If DirtLevel is Medium and LoadSize is Medium then CycleTime is Medium
6. If DirtLevel is Medium and LoadSize is Large then CycleTime is Long
7. If DirtLevel is High and LoadSize is Small then CycleTime is Long
8. If DirtLevel is High and LoadSize is Medium then CycleTime is Long
9. If DirtLevel is High and LoadSize is Large then CycleTime is Long

## 3) MATLAB Files

- `src/build_washing_fis.m`
  - Builds the FIS, defines membership functions, and writes `outputs/washing_cycle_time.fis`.

- `src/run_demo.m`
  - Runs the full demo and generates:
    - Membership function plots
    - Rule viewer output (auto-capture attempted)
    - Control surface
    - Sample inference CSV

## 4) How to Run

1. Open MATLAB and set current folder to this project root.
2. Run:

```matlab
run('src/run_demo.m')
```

3. Check generated artifacts in `outputs/`:

- `washing_cycle_time.fis`
- `membership_dirt_level.png`
- `membership_load_size.png`
- `membership_cycle_time.png`
- `rule_viewer.png` (or manually captured image)
- `control_surface.png`
- `sample_results.csv`

## 5) Requirement Coverage

- Define fuzzy sets for Dirt Level (Low, Medium, High): **Done**
- Define fuzzy sets for Load Size (Small, Medium, Large): **Done**
- Create at least 6 fuzzy rules: **Done (9 rules)**
- Implement in MATLAB Fuzzy Logic Toolbox: **Done**
- Show membership functions and rule viewer output: **Done via `run_demo.m` output images**

## 6) GitHub Submission

After running the MATLAB demo (to produce output images), push this project and submit your repository URL.

Example commands:

```bash
git init
git add .
git commit -m "Add fuzzy logic washing cycle time project"
git branch -M main
git remote add origin <your-repo-url>
git push -u origin main
```

Then share the link in this format:

`https://github.com/<username>/<repo-name>`
