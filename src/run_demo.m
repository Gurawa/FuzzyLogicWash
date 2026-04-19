clear;
clc;
close all;

scriptDir = fileparts(mfilename('fullpath'));
projectRoot = fullfile(scriptDir, '..');
outputDir = fullfile(projectRoot, 'outputs');

if ~exist(outputDir, 'dir')
    mkdir(outputDir);
end

fis = build_washing_fis(outputDir);

% Plot and export membership functions
fig1 = figure('Color', 'w', 'Name', 'Dirt Level Membership Functions');
plotmf(fis, 'input', 1);
title('Input Membership Functions: Dirt Level');
xlabel('Dirt Level');
ylabel('Membership Degree');
grid on;
exportgraphics(fig1, fullfile(outputDir, 'membership_dirt_level.png'), 'Resolution', 200);

fig2 = figure('Color', 'w', 'Name', 'Load Size Membership Functions');
plotmf(fis, 'input', 2);
title('Input Membership Functions: Load Size');
xlabel('Load Size');
ylabel('Membership Degree');
grid on;
exportgraphics(fig2, fullfile(outputDir, 'membership_load_size.png'), 'Resolution', 200);

fig3 = figure('Color', 'w', 'Name', 'Cycle Time Membership Functions');
plotmf(fis, 'output', 1);
title('Output Membership Functions: Cycle Time');
xlabel('Cycle Time (minutes)');
ylabel('Membership Degree');
grid on;
exportgraphics(fig3, fullfile(outputDir, 'membership_cycle_time.png'), 'Resolution', 200);

% Show and attempt to export rule viewer output
ruleview(fis);
drawnow;
try
    exportgraphics(gcf, fullfile(outputDir, 'rule_viewer.png'), 'Resolution', 200);
catch
    warning('Could not automatically export rule viewer. Please capture it manually.');
end

% Optional: control surface for additional visualization
fig4 = figure('Color', 'w', 'Name', 'Control Surface');
gensurf(fis);
title('Fuzzy Control Surface: Cycle Time vs Dirt Level and Load Size');
exportgraphics(fig4, fullfile(outputDir, 'control_surface.png'), 'Resolution', 200);

% Evaluate sample scenarios
testCases = [
    2 2
    2 8
    5 5
    8 3
    9 9
];

cycleTimes = evalfis(fis, testCases);
results = table(testCases(:, 1), testCases(:, 2), cycleTimes, ...
    'VariableNames', {'DirtLevel', 'LoadSize', 'PredictedCycleTimeMinutes'});

disp('Sample inference results:');
disp(results);

writetable(results, fullfile(outputDir, 'sample_results.csv'));

fprintf('\nArtifacts written to: %s\n', outputDir);
fprintf('Generated files include membership plots, rule viewer capture, control surface, and .fis file.\n');
