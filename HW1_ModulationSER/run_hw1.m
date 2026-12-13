function run_hw1(which)
%RUN_HW1  Run the Homework 1 scripts (problems and extensions) with a log file.
%
%   run_hw1            runs everything
%   run_hw1({'P4'})    runs only the scripts whose name starts with P4
%
%   Command-window output is saved to run_hw1_log.txt in this folder.
%
%   Author : PARK, SEHO

    scripts = {'P1_ser_awgn_ebn0', 'P2_ser_awgn_esn0', 'P3_ser_rayleigh_raw', ...
               'P4_ser_rayleigh_eq', 'E1_efficiency_plane', 'E2_imperfect_csi'};
    if nargin >= 1
        keep = false(size(scripts));
        for i = 1:numel(which), keep = keep | startsWith(scripts, which{i}); end
        scripts = scripts(keep);
    end
    here = fileparts(mfilename('fullpath'));
    logFile = fullfile(here, 'run_hw1_log.txt');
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
