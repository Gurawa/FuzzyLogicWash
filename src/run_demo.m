clear;
clc;
close all;

isOctave = (exist('OCTAVE_VERSION', 'builtin') ~= 0);
if isOctave
    pkg load fuzzy-logic-toolkit;
    set(0, 'defaultfigurevisible', 'off');
end

scriptDir = fileparts(mfilename('fullpath'));
projectRoot = fullfile(scriptDir, '..');
outputDir = fullfile(projectRoot, 'outputs');
addpath(scriptDir);

if ~exist(outputDir, 'dir')
    mkdir(outputDir);
end

fis = build_washing_fis(outputDir);

% Plot and export membership functions
if isOctave
    plotmf(fis, 'input', 1);
    fig1 = gcf;
    title('Input Membership Functions: Dirt Level');
    xlabel('Dirt Level');
    ylabel('Membership Degree');
    grid on;
    save_figure(fig1, fullfile(outputDir, 'membership_dirt_level.png'));

    plotmf(fis, 'input', 2);
    fig2 = gcf;
    title('Input Membership Functions: Load Size');
    xlabel('Load Size');
    ylabel('Membership Degree');
    grid on;
    save_figure(fig2, fullfile(outputDir, 'membership_load_size.png'));

    plotmf(fis, 'output', 1);
    fig3 = gcf;
    title('Output Membership Functions: Cycle Time');
    xlabel('Cycle Time (minutes)');
    ylabel('Membership Degree');
    grid on;
    save_figure(fig3, fullfile(outputDir, 'membership_cycle_time.png'));
else
    fig1 = figure('Color', 'w', 'Name', 'Dirt Level Membership Functions');
    plotmf(fis, 'input', 1);
    title('Input Membership Functions: Dirt Level');
    xlabel('Dirt Level');
    ylabel('Membership Degree');
    grid on;
    save_figure(fig1, fullfile(outputDir, 'membership_dirt_level.png'));

    fig2 = figure('Color', 'w', 'Name', 'Load Size Membership Functions');
    plotmf(fis, 'input', 2);
    title('Input Membership Functions: Load Size');
    xlabel('Load Size');
    ylabel('Membership Degree');
    grid on;
    save_figure(fig2, fullfile(outputDir, 'membership_load_size.png'));

    fig3 = figure('Color', 'w', 'Name', 'Cycle Time Membership Functions');
    plotmf(fis, 'output', 1);
    title('Output Membership Functions: Cycle Time');
    xlabel('Cycle Time (minutes)');
    ylabel('Membership Degree');
    grid on;
    save_figure(fig3, fullfile(outputDir, 'membership_cycle_time.png'));
end

% Show and attempt to export rule viewer output
ruleViewerSaved = false;
try
    rvFig = ruleview(fis);
    drawnow;
    if isempty(rvFig)
        rvFig = gcf;
    end
    save_figure(rvFig, fullfile(outputDir, 'rule_viewer.png'));
    ruleViewerSaved = true;
catch
    warning('Could not render rule viewer directly. Writing rules table image fallback.');
end

if ~ruleViewerSaved
    if exist('showrule', 'file') == 2
        showrule(fis);
    end
    figRvFallback = figure('Color', 'w', 'Name', 'Rule Viewer Fallback');
    axis off;
    text(0.01, 0.98, 'Rule Viewer fallback (rule list):', 'FontWeight', 'bold', ...
        'VerticalAlignment', 'top');
    text(0.01, 0.92, sprintf(['1) Low & Small -> Short\n' ...
        '2) Low & Medium -> Short\n' ...
        '3) Low & Large -> Medium\n' ...
        '4) Medium & Small -> Medium\n' ...
        '5) Medium & Medium -> Medium\n' ...
        '6) Medium & Large -> Long\n' ...
        '7) High & Small -> Long\n' ...
        '8) High & Medium -> Long\n' ...
        '9) High & Large -> Long']), 'VerticalAlignment', 'top');
    save_figure(figRvFallback, fullfile(outputDir, 'rule_viewer.png'));
end

% Optional: control surface for additional visualization
if isOctave
    gensurf(fis);
    fig4 = gcf;
else
    fig4 = figure('Color', 'w', 'Name', 'Control Surface');
    gensurf(fis);
end
title('Fuzzy Control Surface: Cycle Time vs Dirt Level and Load Size');
save_figure(fig4, fullfile(outputDir, 'control_surface.png'));

% Evaluate sample scenarios
testCases = [
    2 2
    2 8
    5 5
    8 3
    9 9
];

if isOctave
    cycleTimes = evalfis(testCases, fis);
else
    cycleTimes = evalfis(fis, testCases);
end

disp('Sample inference results:');
if isOctave
    resultsMatrix = [testCases, cycleTimes(:)];
    disp('DirtLevel, LoadSize, PredictedCycleTimeMinutes');
    disp(resultsMatrix);

    csvPath = fullfile(outputDir, 'sample_results.csv');
    fid = fopen(csvPath, 'w');
    fprintf(fid, 'DirtLevel,LoadSize,PredictedCycleTimeMinutes\n');
    fclose(fid);
    dlmwrite(csvPath, resultsMatrix, '-append', 'delimiter', ',', 'precision', 8);
else
    results = table(testCases(:, 1), testCases(:, 2), cycleTimes, ...
        'VariableNames', {'DirtLevel', 'LoadSize', 'PredictedCycleTimeMinutes'});
    disp(results);
    writetable(results, fullfile(outputDir, 'sample_results.csv'));
end

fprintf('\nArtifacts written to: %s\n', outputDir);
fprintf('Generated files include membership plots, rule viewer capture, control surface, and .fis file.\n');

if isOctave
    close all;
end
