function fis = build_washing_fis(outputDir)
%BUILD_WASHING_FIS Create a Mamdani FIS for washing cycle time prediction.
%
% Inputs:
%   DirtLevel  -> [0..10], Low/Medium/High
%   LoadSize   -> [0..10], Small/Medium/Large
% Output:
%   CycleTime  -> [0..120] minutes, Short/Medium/Long
%
% The function writes the FIS to outputs/washing_cycle_time.fis.

if nargin < 1
    scriptDir = fileparts(mfilename('fullpath'));
    outputDir = fullfile(scriptDir, '..', 'outputs');
end

if ~exist(outputDir, 'dir')
    mkdir(outputDir);
end

isOctave = (exist('OCTAVE_VERSION', 'builtin') ~= 0);

if isOctave
    % Octave path using fuzzy-logic-toolkit (legacy newfis API).
    pkg load fuzzy-logic-toolkit;

    % Fuzzy-logic-toolkit requires trapmf params with strict a<b and c<d.
    epsLow = 1e-3;
    epsHigh = 1e-3;

    fis = newfis('WashingCycleTime', 'mamdani');

    fis = addvar(fis, 'input', 'DirtLevel', [0 10]);
    fis = addmf(fis, 'input', 1, 'Low', 'trapmf', [0 epsLow 2 4]);
    fis = addmf(fis, 'input', 1, 'Medium', 'trimf', [3 5 7]);
    fis = addmf(fis, 'input', 1, 'High', 'trapmf', [6 8 10 - epsHigh 10]);

    fis = addvar(fis, 'input', 'LoadSize', [0 10]);
    fis = addmf(fis, 'input', 2, 'Small', 'trapmf', [0 epsLow 2 4]);
    fis = addmf(fis, 'input', 2, 'Medium', 'trimf', [3 5 7]);
    fis = addmf(fis, 'input', 2, 'Large', 'trapmf', [6 8 10 - epsHigh 10]);

    fis = addvar(fis, 'output', 'CycleTime', [0 120]);
    fis = addmf(fis, 'output', 1, 'Short', 'trapmf', [0 epsLow 20 45]);
    fis = addmf(fis, 'output', 1, 'Medium', 'trimf', [35 60 85]);
    fis = addmf(fis, 'output', 1, 'Long', 'trapmf', [75 95 120 - epsHigh 120]);

    % Rule matrix columns: [in1 in2 out1 weight and_or]
    % and_or: 1=AND, 2=OR
    ruleMatrix = [
        1 1 1 1 1
        1 2 1 1 1
        1 3 2 1 1
        2 1 2 1 1
        2 2 2 1 1
        2 3 3 1 1
        3 1 3 1 1
        3 2 3 1 1
        3 3 3 1 1
    ];
    fis = addrule(fis, ruleMatrix);

    writefis(fis, fullfile(outputDir, 'washing_cycle_time.fis'));
else
    fis = mamfis('Name', 'WashingCycleTime');

    fis = addInput(fis, [0 10], 'Name', 'DirtLevel');
    fis = addMF(fis, 'DirtLevel', 'trapmf', [0 0 2 4], 'Name', 'Low');
    fis = addMF(fis, 'DirtLevel', 'trimf', [3 5 7], 'Name', 'Medium');
    fis = addMF(fis, 'DirtLevel', 'trapmf', [6 8 10 10], 'Name', 'High');

    fis = addInput(fis, [0 10], 'Name', 'LoadSize');
    fis = addMF(fis, 'LoadSize', 'trapmf', [0 0 2 4], 'Name', 'Small');
    fis = addMF(fis, 'LoadSize', 'trimf', [3 5 7], 'Name', 'Medium');
    fis = addMF(fis, 'LoadSize', 'trapmf', [6 8 10 10], 'Name', 'Large');

    fis = addOutput(fis, [0 120], 'Name', 'CycleTime');
    fis = addMF(fis, 'CycleTime', 'trapmf', [0 0 20 45], 'Name', 'Short');
    fis = addMF(fis, 'CycleTime', 'trimf', [35 60 85], 'Name', 'Medium');
    fis = addMF(fis, 'CycleTime', 'trapmf', [75 95 120 120], 'Name', 'Long');

    rules = [
        "if DirtLevel is Low and LoadSize is Small then CycleTime is Short"
        "if DirtLevel is Low and LoadSize is Medium then CycleTime is Short"
        "if DirtLevel is Low and LoadSize is Large then CycleTime is Medium"
        "if DirtLevel is Medium and LoadSize is Small then CycleTime is Medium"
        "if DirtLevel is Medium and LoadSize is Medium then CycleTime is Medium"
        "if DirtLevel is Medium and LoadSize is Large then CycleTime is Long"
        "if DirtLevel is High and LoadSize is Small then CycleTime is Long"
        "if DirtLevel is High and LoadSize is Medium then CycleTime is Long"
        "if DirtLevel is High and LoadSize is Large then CycleTime is Long"
    ];

    fis = addRule(fis, rules);
    writeFIS(fis, fullfile(outputDir, 'washing_cycle_time'));
end

end
