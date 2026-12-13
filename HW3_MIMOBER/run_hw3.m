function run_hw3(which)
%RUN_HW3  Run the Homework 3 scripts (problems and extensions) with a log file.
%
%   run_hw3            runs everything
%   run_hw3({'P4'})    runs only the scripts whose name starts with P4
%
%   Command-window output is saved to run_hw3_log.txt in this folder.
%
%   Author : PARK, SEHO

    scripts = {'P1_1_mrc', 'P1_2_mrt_vs_mrc', 'P1_3_stbc', 'P2_zf_precoder_vs_receiver', ...
               'E1_linear_receivers', 'E2_realistic_csi'};
    if nargin >= 1
        keep = false(size(scripts));
        for i = 1:numel(which), keep = keep | startsWith(scripts, which{i}); end
        scripts = scripts(keep);
    end
    here = fileparts(mfilename('fullpath'));
    logFile = fullfile(here, 'run_hw3_log.txt');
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
