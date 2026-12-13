function run_hw2(which)
%RUN_HW2  Run the Homework 2 scripts (problems and extensions) with a log file.
%
%   run_hw2            runs everything
%   run_hw2({'P2'})    runs only the scripts whose name starts with P2
%
%   Command-window output is saved to run_hw2_log.txt in this folder.
%
%   Author : PARK, SEHO

    scripts = {'P1_1_block_diagram', 'P1_2_no_cp', 'P1_3_with_cp', 'P1_4_compensation', ...
               'P2_1_isi_no_cp', 'P2_2_isi_with_cp', 'P2_3_isi_compensation', ...
               'E1_timing_tolerance', 'E2_numerology_tradeoff'};
    if nargin >= 1
        keep = false(size(scripts));
        for i = 1:numel(which), keep = keep | startsWith(scripts, which{i}); end
        scripts = scripts(keep);
    end
    here = fileparts(mfilename('fullpath'));
    logFile = fullfile(here, 'run_hw2_log.txt');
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
