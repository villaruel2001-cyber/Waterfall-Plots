% format 'p42_results' so it may be used on 'Waterfall_plot_New_file_type.m'


addpath('Z:\Shared\SYSTEMS\R&D\01 - SYSTEM\02 - MAGNETICS\02-MB\04-Reporting\2025\precession_investigation\waterfall\');
load('p42_results.mat');

X_data = [];       % time
speed_data = [];   % speeds
pos1 = [];         % MB count 1
pos2 = [];         % MB count 2
pos3 = [];         % MB count 3

% First loop through each row/speed
for i = 1:length(results)
    vzp_bias = num2str(cell2mat(results(i,2)));

    if isequal(vzp_bias,'0p1') || isequal(vzp_bias,'normal') || isempty(vzp_bias)
        data = results{i,3};

        if isempty(data)
            continue;
        end

        num_points = size(data,1);

        % Use curly braces to extract data, not the table
        X_data = [X_data, data{:,1}.'];                        % Time
        speed_data = [speed_data, repmat(results{i,1}, 1, num_points)];
        pos1 = [pos1, data{:,5}.'];                            % MB count 1
        pos2 = [pos2, data{:,6}.'];                            % MB count 2
        pos3 = [pos3, data{:,7}.'];                            % MB count 3
    end
end

% Assemble the final struct
p42_results_formatted = struct();
p42_results_formatted.X.Data = X_data;

p42_results_formatted.Y = struct();
p42_results_formatted.Y.speed = speed_data;
p42_results_formatted.Y.pos1 = pos1;
p42_results_formatted.Y.pos2 = pos2;
p42_results_formatted.Y.pos3 = pos3;

% Save to file
save('p42_results_formatted.mat', 'p42_results_formatted');

