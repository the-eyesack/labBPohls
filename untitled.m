% --- FREE OSCILLATION ---
freeAmplitude = [118,116,114,113,110,108,105,102,101,98,96,94,92,90,89,86,84,83,80,78,77,76,75,74,71,69,66,62,61,60,59,58,55,54,53,52];
% These periods are already in single T (approx 1.56s)
freePeriod = [1562,1562,1563,1563,1563,1564,1564,1564,1565,1565,1565,1565,1566,1566,1566,1566,1567,1567,1567,1568,1568,1568,1568,1568,1568,1569,1569,1569,1569,1570,1569,1570,1570,1570,1570,1570]*0.001;

freeFigure = figure(Name="Free: amplitude vs period", NumberTitle="off");
freeTable= table(freeAmplitude(:), freePeriod(:), 'VariableNames', {'Amplitude_theta_deg', 'Time_s'});
freepolyfit = polyfit(freeAmplitude, freePeriod, 1);
freeplot = plot(freeAmplitude, freePeriod, 'o', freeAmplitude,polyval(freepolyfit,freeAmplitude),'-');
title("Amplitude vs Period")
xlabel('Amplitude \theta (Degree)'); 
ylabel('Period (s)')

% --- DAMPED CALCULATION ---
damp_number = [1:10]';
damp_amplitude= [97;89;81;74;68;62;57;52;47;43];
damp_table = table(damp_number, damp_amplitude);

dampLn = zeros(0,5);
for i=1:5
    dampLn(i) = log(damp_amplitude(i)/(damp_amplitude(i+5)));
end
dampLnAvg = mean(dampLn);

avgT = mean(freePeriod); 
dampingCoefficient = dampLnAvg/(avgT*5)

% --- FORCED OSCILLATION ---
forceperiod = [15565;15632;15662;15731;15776;15827;15963;16061;16651;17356]*0.001 / 10; 

forcephaseshift = [168;164;159;145;136;125;99;86;43;26]; 
forceamplitude = [91;78;71;59;53;42;35;27;16;4];

forcetable = table(forceperiod, forcephaseshift, forceamplitude);

omegar = 2*pi/avgT; 

tzero = zeros(0,10);
omega = zeros(0,10);
wwr = zeros(0,10);
phiprime = zeros(0,10);

for i=1:10
    tzero(i) = polyval(freepolyfit,forcetable.forceamplitude(i));
    
    omega(i) = (2*pi)/forcetable.forceperiod(i);
    wwr(i)=omega(i)/omegar;
    
    numerator = -dampingCoefficient * tzero(i)^2 * forcetable.forceperiod(i);
    denominator = pi * (forcetable.forceperiod(i)^2 - tzero(i)^2);
    phiprime(i) = atand(numerator / denominator);
    
    if phiprime(i) < 0
        phiprime(i) = phiprime(i) + 180;
    end
end

forcetable.tzero = tzero';
forcetable.wwr = wwr';
forcetable.phiprime = phiprime'

% --- PLOTTING ---
force1Amplitude = [116,106,171,168,159,109,98,91,83,68];
force1wwr = [1.004,1.011,1.002,0.996,0.9943,1.013,1.017,1.021,1.031,1.032];
[force1wwrSorted, idx] = sort(force1wwr);
force1AmplitudeSorted = force1Amplitude(idx);

forceomegathetafigure = figure(Name="Force: wwr vs amplitude", NumberTitle="off");
forcethetaomega = plot(force1wwrSorted, force1AmplitudeSorted, '-x', wwr, forceamplitude, '-o'); 
title('$\frac{\omega}{\omega_r}$vs Amplitude,$\theta$','Interpreter','latex');
xlabel('$\frac{\omega}{\omega_r}$','Interpreter','latex');
ylabel('Amplitude, \theta (\circ)')
legend('Damp 1', 'Damp 2')

forcephaseshiftfigure = figure(Name="Force: wwr vs phase", NumberTitle="off");
forcephaseshiftplot = plot(wwr, forcephaseshift, '-o', wwr, phiprime, '-x'); 
legend('\phi (Measured)', '\phi'' (Calculated)')
title('$\frac{\omega}{\omega_r}$vs $\phi$ and $\phi$''','Interpreter','latex');
xlabel('$\frac{\omega}{\omega_r}$','Interpreter','latex');
ylabel('Phase (\circ)')