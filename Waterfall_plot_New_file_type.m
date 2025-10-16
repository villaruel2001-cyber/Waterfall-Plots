% close all

file_name='p42_results_formatted'; 
% file_name='InVitro_VZPTest_00026';
% file_name='InVitro_VZPTest_00032';
% file_name='InVitro_VZPTest_00029';


load(file_name);

eval(['data_raw=',file_name,';']);

time_raw=data_raw.X.Data;
N_target_raw=data_raw.Y.speed;
%N_target_raw=data_raw.Y(10).Data;

break_points_N=find(diff(N_target_raw)>9);
temp_var=diff(break_points_N);
figure(7)
plot(temp_var);

consec_break_points=find(diff(break_points_N)>1);
break_points_N = break_points_N(:); % convert to row vector
break_points_N = [1; break_points_N; length(N_target_raw)]; % add value to break_points_N so get data from the full range of the dataset
%break_points_N=break_points_N(consec_break_points);

% figure(88)
% subplot(2,1,1)
% plot(diff(N_target_raw),'x');
% subplot(2,1,2)
% plot(N_target_raw,'x');

m=length(break_points_N);

active_zone=0.8;

WF_N=cell(m-1,1);
WF_freq=cell(m-1,1);
WF_pos1=cell(m-1,1);
WF_pos2=cell(m-1,1);
WF_pos3=cell(m-1,1);
%{
WF_Iu=cell(m-1,1);
WF_Iv=cell(m-1,1);
WF_Iw=cell(m-1,1);
%}
WF_MSE_vib_1=zeros(m-1,1);
WF_MSE_vib_2=zeros(m-1,1);
WF_MSE_vib_3=zeros(m-1,1);
WF_PWR_u=zeros(m-1,1);
WF_PWR_v=zeros(m-1,1);
WF_PWR_w=zeros(m-1,1);
WF_N_vect=zeros(m-1,1);

for i=1:m-1
    i_start=break_points_N(i);
    i_end=break_points_N(i+1);
    i_end_AZ=break_points_N(i+1)-floor((break_points_N(i+1)-break_points_N(i))*active_zone);
    
    disp(time_raw(i_start));
    disp(time_raw(i_end_AZ));
    disp(time_raw(i_end));
    disp('=====');
    N_mean=mean(data_raw.Y.speed(i_end_AZ:i_end)); 
    pos1=data_raw.Y.pos1(i_end_AZ:i_end);
    pos2=data_raw.Y.pos2(i_end_AZ:i_end);
    pos3=data_raw.Y.pos3(i_end_AZ:i_end);
    %{
    Iu=data_raw.Y(14).Data(i_end_AZ:i_end);
    Iv=data_raw.Y(15).Data(i_end_AZ:i_end);
    Iw=data_raw.Y(16).Data(i_end_AZ:i_end);
    %}
    t_freq=data_raw.X.Data(i_end_AZ:i_end);
    T=t_freq(end)-t_freq(1);
    i_freq=i_end-i_end_AZ;
    
    WF_MSE_vib_1(i)=sqrt(sum(pos1.^2)/i_freq);
    WF_MSE_vib_2(i)=sqrt(sum(pos2.^2)/i_freq);
    WF_MSE_vib_3(i)=sqrt(sum(pos3.^2)/i_freq);
%     WF_MSE_vib_1(i)=sqrt(sum(S1)/T);
%     WF_MSE_vib_2(i)=sqrt(sum(S2)/T);
%     WF_MSE_vib_3(i)=sqrt(sum(S3)/T);
%    WF_PWR_u(i)=sum(Iu.^2*3)/i_freq;    
%    WF_PWR_v(i)=sum(Iv.^2*3)/i_freq;    
%     WF_PWR_w(i)=sum(Iw.^2*3)/i_freq;    
    WF_N_vect(i)=N_mean;
    
    [f,Y_FFT_pos1] = FFT_analysis(t_freq,pos1);
    [f,Y_FFT_pos2] = FFT_analysis(t_freq,pos2);
    [f,Y_FFT_pos3] = FFT_analysis(t_freq,pos3);
    %{
    [f,Y_FFT_Iu] = FFT_analysis(t_freq,Iu);
    [f,Y_FFT_Iv] = FFT_analysis(t_freq,Iv);
    [f,Y_FFT_Iw] = FFT_analysis(t_freq,Iw);
    %}
    
    WF_N(i)=num2cell(N_mean,[1 2]);

    WF_freq(i)=num2cell(f,[1 2]);
    WF_pos1(i)=num2cell(Y_FFT_pos1,[1 2]);
    WF_pos2(i)=num2cell(Y_FFT_pos2,[1 2]);
    WF_pos3(i)=num2cell(Y_FFT_pos3,[1 2]);
%    WF_Iu(i)=num2cell(Y_FFT_Iu,[1 2]);
 %   WF_Iv(i)=num2cell(Y_FFT_Iv,[1 2]);
  %  WF_Iw(i)=num2cell(Y_FFT_Iw,[1 2]);
   
    speed_vect=N_mean*ones(1,length(f));
    figure(100)
    hold on
    plot3(f,speed_vect,Y_FFT_pos1)
    figure(101)
    hold on
    plot3(f,speed_vect,Y_FFT_pos2)
    figure(102)
    hold on
    plot3(f,speed_vect,Y_FFT_pos3)

    
%    figure(103)
%    hold on
%    plot3(f,speed_vect,Y_FFT_Iu)
%    figure(104)
%    hold on
%    plot3(f,speed_vect,Y_FFT_Iv)
%    figure(105)
%    hold on
%   plot3(f,speed_vect,Y_FFT_Iw)
    
    
end

figure(100)
xlabel('Vibrational Frequency (Hz)');
ylabel('Rotational Speed (RPM)');
zlabel('Position 1 (um)');
%zlabel('Sensor 1 Vibration (mm)');
grid on
box on

figure(101)
xlabel('Vibrational Frequency (Hz)');
ylabel('Rotational Speed (RPM)');
zlabel('Position 2 (um)');
%zlabel('Sensor 2 Vibration (mm)');
grid on
box on

figure(102)
xlabel('Vibrational Frequency (Hz)');
ylabel('Rotational Speed (RPM)');
zlabel('Position 3 (um)')
%zlabel('Sensor 3 Vibration (mm)');
grid on
box on

%{
figure(103)
xlabel('Vibrational Frequency (Hz)');
ylabel('Rotational Speed (RPM)');
zlabel('MB_u Current (A)');
grid on
box on

figure(104)
xlabel('Vibrational Frequency (Hz)');
ylabel('Rotational Speed (RPM)');
zlabel('MB_v Current (A)');
grid on
box on

figure(105)
xlabel('Vibrational Frequency (Hz)');
ylabel('Rotational Speed (RPM)');
zlabel('MB_w Current (A)');
grid on
box on


figure(600)
% hold off
plot(WF_N_vect,WF_MSE_vib_1,'r');
hold on
plot(WF_N_vect,WF_MSE_vib_2,'g');
plot(WF_N_vect,WF_MSE_vib_3,'b');
xlabel('Rotational Speed (RPM)');
ylabel('Sensor MSE');
grid on
box on

figure(601)
hold off
plot(WF_N_vect,WF_PWR_u,'r');
hold on
plot(WF_N_vect,WF_PWR_v,'g');
plot(WF_N_vect,WF_PWR_w,'b');
xlabel('Rotational Speed (RPM)');
ylabel('MB Power');
grid on
box on
%}

savefig(100,"waterfall_pos1");
savefig(101,"waterfall_pos2");
savefig(102,"waterfall_pos3");
