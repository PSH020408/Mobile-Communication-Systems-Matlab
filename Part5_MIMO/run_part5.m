function run_part5(steps)
%RUN_PART5  Run the Part 5 practice scripts and log everything to a text file.
%
%   run_part5           runs Steps 1-6
%   run_part5(4)        runs Step 4 only
%
%   Command-window output is saved to run_part5_log.txt in this folder.
%   If a step fails, the error is logged and the next step still runs.
%
%   Author : PARK, SEHO

    if nargin < 1, steps = 1:6; end
    scripts = { ...
        'Step01_ArrayGain/P01_array_gain.m'
        'Step02_DiversityConcept/P02_diversity_concept.m'
        'Step03_TxDiversity/P03_tx_diversity.m'
        'Step04_RxDiversityMRC/P04_rx_diversity_mrc.m'
        'Step05_ZFReceiver/P05_zf_receiver.m'
        'Step06_DiversityVsMultiplexing/P06_diversity_vs_multiplexing.m'};

    here    = fileparts(mfilename('fullpath'));
    logFile = fullfile(here, 'run_part5_log.txt');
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
% Keeps the "clear" inside each script from wiping run_part5's variables.
    run(scriptPath);
end
