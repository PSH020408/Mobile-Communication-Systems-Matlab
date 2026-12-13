function run_part2(steps)
%RUN_PART2  Run the Part 2 practice scripts and log everything to a text file.
%
%   run_part2           runs Steps 1-7
%   run_part2(3)        runs Step 3 only
%   run_part2([4 5])    runs Steps 4 and 5
%
%   Command-window output of every step is saved to run_part2_log.txt
%   in this folder (MATLAB diary). If a step fails, the error is logged
%   and the next step still runs.
%
%   Author : PARK, SEHO

    if nargin < 1, steps = 1:7; end

    scripts = { ...
        'Step01_PathLoss/P01_path_loss.m'
        'Step02_Shadowing/P02_shadowing.m'
        'Step03_LinkBudget/P03_link_budget.m'
        'Step04_Multipath/P04_multipath.m'
        'Step05_CoherenceBandwidth/P05_coherence_bandwidth.m'
        'Step06_Doppler/P06_doppler.m'
        'Step07_StatisticalModel/P07_statistical_model.m'};

    here    = fileparts(mfilename('fullpath'));
    logFile = fullfile(here, 'run_part2_log.txt');
    if exist(logFile, 'file'), delete(logFile); end
    diary(logFile);
    cleanup = onCleanup(@() diary('off'));       % stop logging even on Ctrl+C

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
% Each script starts with "clear"; running it inside this helper keeps
% that clear from wiping the loop variables of run_part2.
    run(scriptPath);
end
