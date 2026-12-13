function run_part4(steps)
%RUN_PART4  Run the Part 4 practice scripts and log everything to a text file.
%
%   run_part4           runs Steps 1-6
%   run_part4(4)        runs Step 4 only
%
%   Command-window output is saved to run_part4_log.txt in this folder.
%   If a step fails, the error is logged and the next step still runs.
%
%   Author : PARK, SEHO

    if nargin < 1, steps = 1:6; end
    scripts = { ...
        'Step01_TimingOffset/P01_timing_offset.m'
        'Step02_CFO/P02_cfo.m'
        'Step03_TimingEstimation/P03_timing_estimation.m'
        'Step04_FractionalCFO/P04_fractional_cfo.m'
        'Step05_IntegerCFO/P05_integer_cfo.m'
        'Step06_PSSSync/P06_pss_sync.m'};

    here    = fileparts(mfilename('fullpath'));
    logFile = fullfile(here, 'run_part4_log.txt');
    if exist(logFile, 'file'), delete(logFile); end
    diary(logFile);
    cleanup = onCleanup(@() diary('off'));

    for k = steps
        fprintf('\n==================== STEP %d : %s ====================\n', k, scripts{k});
        t0 = tic;
        try
            run_one(fullfile(here, scripts{k}));
            fprintf('---- STEP %d OK (%.1f s)\n', k, toc(t0));
        catch ME
            fprintf('---- STEP %d FAILED (%.1f s)\n%s\n', k, toc(t0), ME.getReport('extended', 'hyperlinks', 'off'));
        end
        close all;
    end
    fprintf('\nLog saved to %s\n', logFile);
end

function run_one(scriptPath)
% Keeps the "clear" inside each script from wiping run_part4's variables.
    run(scriptPath);
end
