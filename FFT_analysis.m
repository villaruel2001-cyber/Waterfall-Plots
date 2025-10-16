function [f,Y_FFT_Mag] = FFT_analysis(x,y)
%FFT_ANALYSIS Summary of this function goes here
%   Detailed explanation goes here
y_0=detrend(y);

Fs=1/median(diff(x));
L = length(x);                     % Length of signal
NFFT = 2^nextpow2(L); % Next power of 2 from length of y
f = Fs/2*linspace(0,1,NFFT/2+1);

Y_FFT = fft(y_0,NFFT)/L;

Y_FFT_Mag= 2*abs(Y_FFT(1:NFFT/2+1));



end

