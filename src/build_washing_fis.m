function fis = build_washing_fis(outputDir)
%BUILD_WASHING_FIS Create a Mamdani FIS for washing cycle time prediction.
%
% Inputs:
%   DirtLevel  -> [0..10], Low/Medium/High
%   LoadSize   -> [0..10], Small/Medium/Large
% Output:
%   CycleTime  -> [0..120] minutes, Short/Medium/Long
%
% The function also writes the FIS to outputs/washing_cycle_time.fis.

if nargin < 1
    scriptDir = fileparts(mfilename('fullpath'));
    outputDir = fullfile(scriptDir, '..', 'outputs');
end

if ~exist(outputDir, 'dir')
    mkdir(outputDir);
end

fis = mamfis('Name', 'WashingCycleTime');

% Input 1: Dirt Level
fis = addInput(fis, [0 10], 'Name', 'DirtLevel');
fis = addMF(fis, 'DirtLevel', 'trapmf', [0 0 2 4], 'Name', 'Low');
fis = addMF(fis, 'DirtLevel', 'trimf',  [3 5 7],   'Name', 'Medium');
fis = addMF(fis, 'DirtLevel', 'trapmf', [6 8 10 10], 'Name', 'High');

% Input 2: Load Size
fis = addInput(fis, [0 10], 'Name', 'LoadSize');
fis = addMF(fis, 'LoadSize', 'trapmf', [0 0 2 4], 'Name', 'Small');
fis = addMF(fis, 'LoadSize', 'trimf',  [3 5 7],   'Name', 'Medium');
fis = addMF(fis, 'LoadSize', 'trapmf', [6 8 10 10], 'Name', 'Large');

% Output: Cycle Time (minutes)
fis = addOutput(fis, [0 120], 'Name', 'CycleTime');
fis = addMF(fis, 'CycleTime', 'trapmf', [0 0 20 45],   'Name', 'Short');
fis = addMF(fis, 'CycleTime', 'trimf',  [35 60 85],    'Name', 'Medium');
fis = addMF(fis, 'CycleTime', 'trapmf', [75 95 120 120], 'Name', 'Long');

% Rule base (9 rules, satisfies the 6+ requirement)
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

% Export FIS file
writeFIS(fis, fullfile(outputDir, 'washing_cycle_time'));

end
