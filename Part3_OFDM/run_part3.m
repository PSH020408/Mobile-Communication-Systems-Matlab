function run_part3(steps)
%RUN_PART3  Run the Part 3 practice scripts and log everything to a text file.
%
%   run_part3           runs Steps 1-5
%   run_part3(4)        runs Step 4 only
%
%   Command-window output is saved to run_part3_log.txt in this folder.
%   If a step fails, the error is logged and the next step still runs.
%
%   Author : PARK, SEHO

    if nargin < 1, steps = 1:5; end
    scripts = { ...
        'Step01_SingleCarrierLimits/P01_single_carrier_limits.m'
        'Step02_Orthogonality/P02_orthogonality.m'
        'Step03_OFDMTransceiver/P03_ofdm_transceiver.m'
        'Step04_ISIwithoutCP/P04_isi_without_cp.m'
        'Step05_CyclicPrefixFDE/P05_cyclic_prefix_fde.m'};

    here    = fileparts(mfilename('fullpath'));
    logFile = fullfile(here, 'run_part3_log.txt');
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
% Keeps the "clear" inside each script from wiping run_part3's variables.
    run(scriptPath);
end
