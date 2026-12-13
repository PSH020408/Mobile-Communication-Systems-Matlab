function run_part1(steps)
%RUN_PART1  Run the Part 1 practice scripts and log everything to a text file.
%
%   run_part1           runs Steps 1-9
%   run_part1(3)        runs Step 3 only
%   run_part1([4 5])    runs Steps 4 and 5
%
%   Command-window output of every step is saved to run_part1_log.txt
%   in this folder (MATLAB diary). If a step fails, the error is logged
%   and the next step still runs.
%
%   Author : PARK, SEHO

    if nargin < 1, steps = 1:9; end

    scripts = { ...
        'Step01_Source/P01_source.m'
        'Step02_ChannelEncoder/P02_channel_encoder.m'
        'Step03_Modulation/P03_modulation.m'
        'Step04_PulseShaping/P04_pulse_shaping.m'
        'Step05_AWGNChannel/P05_awgn_channel.m'
        'Step06_MatchedFilter/P06_matched_filter.m'
        'Step07_MLDetection/P07_ml_detection.m'
        'Step08_ChannelDecoder/P08_channel_decoder.m'
        'Step09_Performance/P09_performance.m'};

    here    = fileparts(mfilename('fullpath'));
    logFile = fullfile(here, 'run_part1_log.txt');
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
% that clear from wiping the loop variables of run_part1.
    run(scriptPath);
end
