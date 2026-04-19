# Project Documentation

## Objective

Design a fuzzy logic system to estimate washing machine cycle time from:

- Dirt level
- Load size

## Design Choice

A Mamdani FIS is used because it is interpretable and easy to map with linguistic rules (Low/Medium/High, Small/Medium/Large).

## Variable Ranges

- DirtLevel: [0, 10]
- LoadSize: [0, 10]
- CycleTime: [0, 120] minutes

## Membership Functions

### Dirt Level

- Low: trapezoidal [0 0 2 4]
- Medium: triangular [3 5 7]
- High: trapezoidal [6 8 10 10]

### Load Size

- Small: trapezoidal [0 0 2 4]
- Medium: triangular [3 5 7]
- Large: trapezoidal [6 8 10 10]

### Cycle Time

- Short: trapezoidal [0 0 20 45]
- Medium: triangular [35 60 85]
- Long: trapezoidal [75 95 120 120]

## Rule Base

1. Low dirt + Small load -> Short cycle
2. Low dirt + Medium load -> Short cycle
3. Low dirt + Large load -> Medium cycle
4. Medium dirt + Small load -> Medium cycle
5. Medium dirt + Medium load -> Medium cycle
6. Medium dirt + Large load -> Long cycle
7. High dirt + Small load -> Long cycle
8. High dirt + Medium load -> Long cycle
9. High dirt + Large load -> Long cycle

## Outputs and Evidence

Running `src/run_demo.m` provides:

- Membership function plots (all inputs and output)
- Rule viewer window and image capture attempt
- Control surface plot
- Sample inference result table
- Exported FIS file (`washing_cycle_time.fis`)

## Notes

If automatic rule viewer image export fails in your MATLAB version, take a manual screenshot of the Rule Viewer window and save it as `outputs/rule_viewer.png`.
