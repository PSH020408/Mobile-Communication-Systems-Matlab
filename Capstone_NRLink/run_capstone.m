function run_capstone(which)
%RUN_CAPSTONE  Run the capstone scripts with a log file.
%
%   run_capstone            runs everything
%   run_capstone({'S3'})   runs only the scripts whose name starts with S3
%
%   Command-window output is saved to run_capstone_log.txt in this folder.
%
%   Author : PARK, SEHO

    scripts = {'S1_grid_and_sync', 'S2_channel_estimation', 'S3_bler_modes', 'S4_link_adaptation'};
    if nargin >= 1
        keep = false(size(scripts));
        for i = 1:numel(which), keep = keep | startsWith(scripts, which{i}); end
        scripts = scripts(keep);
    end
    here = fileparts(mfilename('fullpath'));
    logFile = fullfile(here, 'run_capstone_log.txt');
    if exist(logFile, 'file'), delete(logFile); end
    diary(logFile);
    for i = 1:numel(scripts)
        fprintf('\n==================== %s ====================\n', scripts{i});
        t0 = tic;
        try
            run_one(fullfile(here, [scripts{i} '.m']));
            fprintf('---- %s OK (%.1f s)\n', scripts{i}, toc(t0));
        catch err
            fprintf(2, '---- %s FAILED: %s\n', scripts{i}, err.message);
            fprintf('---- %s FAILED: %s (line %d)\n', scripts{i}, err.message, err.stack(1).line);
        end
        close all;
    end
    diary off;
    fprintf('\nLog saved to %s\n', logFile);
end

function run_one(file)
% Separate workspace so that "clear" inside a script does not affect the loop.
    run(file);
end
