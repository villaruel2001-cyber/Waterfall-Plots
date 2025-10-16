master_coeffs = [0.319594714883633,-0.132771327451971,0.460139905642997,-0.00259986684284070];

%[calib_file,folder_path] = uigetfile('C:\Users\wilsonxie\Desktop\Gemini\Calibration\*.txt');
[calib_file,folder_path] = uigetfile('Z:\Shared\SYSTEMS\Manufacturing\03-DATA\03-Traveller Information\V5\06-Calibration_FinalInspection\P00042_RCNTX078223_LCNTX078198_T207_D00138_C00115_20250429\00-Calibration\*.txt');


fid = fopen([folder_path calib_file],'r');
clearance_vals = [600, 600, 600];
clearance_vals = clearance_vals/1e3;
vals = [];
while length(vals)<15
    line = fgetl(fid);
    if isempty(line)
        continue
    end
    if ~contains(line,'=')
        continue

    else
        data = str2num(line(strfind(line,'=')+1:end));
        vals = [vals; data];
    end
end

coeffs = vals(7:10);
centering = vals(1:3);
scaling = vals(4:6);
%%


%addpath('Z:\Private\wilson.xie\Files\6-23\p42\')
addpath('C:\Users\DanielleVillaruel\OneDrive - BiVACOR Inc\Desktop\salea_data\20250723_0p0\')
addpath('Z:\Shared\SYSTEMS\Manufacturing\03-DATA\03-Traveller Information\V5\Database Scripts\Vibration_investigation\scripts')
transformation_V4C
axial = [0 0 1];

all_folders = dir('C:\Users\DanielleVillaruel\OneDrive - BiVACOR Inc\Desktop\salea_data\hf\20250723_0p0\');
results = cell(1,1);
for folder_idx = 1:length(all_folders)
    files = dir([all_folders(folder_idx).folder '\' all_folders(folder_idx).name '\*.csv']);
    
    if isempty(results{1,1})
        file_idx_offset = 0;
    else
        file_idx_offset = length(results);
    end
    for file_idx = 1:length(files)
        results_idx = file_idx+file_idx_offset;
    % for file_idx = 5
        disp([num2str(file_idx) ' of ' num2str(length(files))])
        data = readtable([files(file_idx).folder '\' files(file_idx).name]);
        fn = strrep(files(file_idx).name,'.csv','');
        fn = split(fn,'_');
        if ~iscell(fn)
            fn = {fn};
        end
        if isempty(str2num(fn{1}))
            results{results_idx,1} = fn{1};
        else
            results{results_idx,1} = str2num(fn{1});
        end
        % if length(fn)>1
        %     results{file_idx,2} = fn{2};
        % end
        results{results_idx,2} = all_folders(folder_idx).name;
        data_cut = data(1:4*floor(height(data)/4),[1,4]);
        raw = [data_cut.MISO(1:4:end), ...
               data_cut.MISO(2:4:end), ...
               data_cut.MISO(3:4:end)];
        pos_mm = [];
        for ch = 1:3
            pos_mm = [pos_mm, polyval(coeffs,raw(:,ch),[],[centering(ch), scaling(ch)])];
        end
        % precession calculation
        mb1 = [ones(length(pos_mm),1).*r_stator*cos(theta_u), ones(length(pos_mm),1).*r_stator*sin(theta_u), pos_mm(:,1)];
        mb2 = [ones(length(pos_mm),1).*r_stator*cos(theta_v), ones(length(pos_mm),1).*r_stator*sin(theta_v), pos_mm(:,2)];
        mb3 = [ones(length(pos_mm),1).*r_stator*cos(theta_w), ones(length(pos_mm),1).*r_stator*sin(theta_w), pos_mm(:,3)];
        plane_norm = cross(mb2-mb1,mb3-mb1,2);
        angle_fun = @(x) acos(dot(axial,x)/(norm(axial).*norm(x)))./(pi/180);
        precession_angle = cellfun(angle_fun,num2cell(plane_norm,2));
        
        
        data_organized = [data_cut.Time_s_(1:4:end), ...
                          raw, ...
                          pos_mm.*1e3, ...
                          precession_angle];
        data_organized = array2table(data_organized);
        data_organized.Properties.VariableNames = {'time','raw1','raw2','raw3','pos1','pos2','pos3','angle'};
        results{results_idx,3} = data_organized;
    end
end
    
results_original = results;
%%

results = results_original([1:63],:);
plot_idxs = [1:63];
plot_colors = [linspace(0,1,length(plot_idxs))',linspace(1,0,length(plot_idxs))',zeros(length(plot_idxs),1)];
figure_settings(11,[0 0 1 1],1,30);
for plot_idx = 1:length(plot_idxs)
    spd_idx = plot_idxs(plot_idx);
    y = results{spd_idx,3}.angle;
    spacing = 1/((results{spd_idx,1})/60);
    one_rev = 0:spacing:1-spacing;
    np = length(one_rev);
    x = 0:spacing:(length(y)-1)*spacing;
    z = ones(length(y),1)*results{spd_idx,1};
    z_one_rev = ones(np,1)*results{spd_idx,1};
    % for rev_n = 1:floor(length(y)/np)
    %     y_idx = (rev_n*np-(np-1):rev_n*np);
    %     plot3(z_one_rev,one_rev,y(y_idx),'Color',plot_colors(plot_idx,:))
    %     hold on
    % end
    plot3(z,x,y,'color',plot_colors(plot_idx,:))
    hold on
end
box on
grid on
xlabel('Speed [RPM]')
ylabel('Revolution')
zlabel('Angle to Axial Norm')

%%
%{
results = results(1:63,:);
plot_idxs = [1:63];
plot_colors = [linspace(0,1,length(plot_idxs))',linspace(1,0,length(plot_idxs))',zeros(length(plot_idxs),1)];
figure_settings(22,[0 0 1 1],1,30);
for plot_idx = 1:length(plot_idxs)
    spd_idx = plot_idxs(plot_idx);
    temp = results{spd_idx,3};
    
    [f,Y_FFT_Mag,Y_FFT_Com] = FFT_analysis_V02R01(temp.time,temp.pos1,1);
    z = ones(length(f),1)*results{spd_idx,1};
    %plot3(z,f,Y_FFT_Mag,'Color',plot_colors(plot_idx,:))
    plot3(z, f./(results{spd_idx,1}/60, Y_FFT_Mag, 'Color', plot_colors(plot_idx,:))
    hold on
    % plot(x,y)
% can you also change it so the range for the freq is only 0 to 200 in figure 22
end
box on
grid on
zlim([0 0.02])
ylim([0 500])

xlabel('Speed [RPM]')
ylabel('Freq [Hz]')
zlabel('FFT Mag')
%}
results = results(1:63,:);
plot_idxs = [1:63];
plot_colors = [linspace(0,1,length(plot_idxs))', linspace(1,0,length(plot_idxs))', zeros(length(plot_idxs),1)];
figure_settings(22,[0 0 1 1],1,30);

for plot_idx = 1:length(plot_idxs)
    spd_idx = plot_idxs(plot_idx);
    temp = results{spd_idx,3};
    
    [f, Y_FFT_Mag, Y_FFT_Com] = FFT_analysis_V02R01(temp.time, temp.pos3, 1); % change for pos1, pos2, pos3
    
    % calculate harmonic frequency
    rpm = results{spd_idx,1};
    fundamental_freq = rpm / 60;
    harmonic = f ./ fundamental_freq;

    % exclude 0 Hz - detrend wasn't working after I adjusted code to plot harmonic
    valid_idx = (f>0) & (harmonic<=10);
    
    harmonic = harmonic(valid_idx);
    Y_FFT_Mag = Y_FFT_Mag(valid_idx);
    z = ones(length(harmonic),1) * rpm;

    plot3(harmonic, z, Y_FFT_Mag, 'Color', plot_colors(plot_idx,:));
    hold on
end

box on
grid on
zlim([0 0.02])
xlim([0 10])
ylim([min(cell2mat(results(plot_idxs,1))) max(cell2mat(results(plot_idxs,1)))])

xlabel('Harmonic Freq [Hz]')
ylabel('Speed [RPM]')
zlabel('FFT Mag')

set(gca, 'ZDir', 'reverse')
view([45 30])

%%

results = results(1:63,:);
plot_idxs = [1:63];
plot_colors = [linspace(0,1,length(plot_idxs))',linspace(1,0,length(plot_idxs))',zeros(length(plot_idxs),1)];
figure_settings(33,[0 0 1 1],1,30);
for plot_idx = 1:length(plot_idxs)
    spd_idx = plot_idxs(plot_idx);
    temp = results{spd_idx,3};
    
    [f,Y_FFT_Mag,Y_FFT_Com] = FFT_analysis_V02R01(temp.time,temp.pos1,1);
    z = ones(length(f),1)*results{spd_idx,1};
    plot3(z,f./(results{spd_idx,1}/60),Y_FFT_Mag,'Color',plot_colors(plot_idx,:))
    hold on
    % plot(x,y)

end
box on
grid on
zlim([0 0.02])
ylim([0 10])

xlabel('Speed [RPM]')
ylabel('Harmonic')
zlabel('FFT Mag')


%%

results = results(1:63,:);
plot_idxs = [9:12];
plot_colors = [linspace(0,1,length(plot_idxs))',linspace(1,0,length(plot_idxs))',zeros(length(plot_idxs),1)];
figure_settings(33,[0 0 1 1],1,30);
for plot_idx = 1:length(plot_idxs)
    spd_idx = plot_idxs(plot_idx);
    temp = results{spd_idx,3};
    
    [f,Y_FFT_Mag,Y_FFT_Com] = FFT_analysis_V02R01(temp.time,temp.pos1,1);
    z = ones(length(f),1)*plot_idx/10;
    plot3(z,f./(results{spd_idx,1}/60),Y_FFT_Mag,'Color',plot_colors(plot_idx,:))
    hold on
    % plot(x,y)

end
box on
grid on
zlim([0 0.02])
ylim([0 10])

legend(strrep(results(plot_idxs,2),'p','.'))
xlabel('VZP Bias [A]')
xticks([0.1:0.1:0.4])

ylabel('Harmonic')
zlabel('FFT Mag')

%%

results = results(1:63,:);
plot_idxs = [9:12];
plot_colors = [linspace(0,1,length(plot_idxs))',linspace(1,0,length(plot_idxs))',zeros(length(plot_idxs),1)];
figure_settings(33,[0 0 1 1],1,30);
for plot_idx = 1:length(plot_idxs)
    spd_idx = plot_idxs(plot_idx);
    temp = results{spd_idx,3};
    
    [f,Y_FFT_Mag,Y_FFT_Com] = FFT_analysis_V02R01(temp.time,temp.pos1,1);
    z = ones(length(f),1)*plot_idx/10;
    % plot3(z,f./(results{spd_idx,1}/60),Y_FFT_Mag,'Color',plot_colors(plot_idx,:))
    x = f./(results{spd_idx,1}/60) + plot_idx*0.02;
    plot(x,Y_FFT_Mag,'Color',plot_colors(plot_idx,:))
    hold on
    % plot(x,y)

end
box on
grid on
% ylim([0 10])
% 
legend(strrep(results(plot_idxs,2),'p','.'))

xlim([0 10])
title('2550 RPM')


% fix vzp on results table
results{41,2} = '0.1';
results{42,2} = '0.2';
results{43,2} = '0.3';
results{44,2} = '0.4';
results{45,2} = '0.1';
results{46,2} = '0.2';
results{47,2} = '0.3';
results{48,2} = '0.4';