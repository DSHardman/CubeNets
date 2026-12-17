load("Data/RepeatsExtracted.mat");
close all

load("Data/RepeatsMagnitudes.mat");
% magsa = zeros(360, 3);
% magsb = zeros(360, 3);
% magsc = zeros(360, 3);
% 
% for channel = 1:360
%     clf
%     magsa(channel, :) = plotdepths(readings, channel, [28 61; 80 113; 131 164]);
%     magsb(channel, :) = plotdepths(readings, channel, [183 216; 234 267; 285 318]);
%     magsc(channel, :) = plotdepths(readings, channel, [337 370; 388 421; 439 472]);
% end

depths = ["2" "3" "5"];
for i = 1:3
    subplot(3,3,(i-1)*3+1);
    bar(magsa(:, i)); box off
    xlim([100.5 114.5]);
    ylim([-1 1]);
    % ylim([-2 1.5]);
    title("A, " + depths(i) + "mm");

    subplot(3,3,(i-1)*3+2);
    bar(magsb(:, i)); ylim([-2 1.5]); box off
    xlim([100.5 114.5]);
    ylim([-1 1]);
    % ylim([-2 1.5]);
    title("B, " + depths(i) + "mm");

    subplot(3,3,(i-1)*3+3);
    bar(magsc(:, i)); box off
    xlim([100.5 114.5]);
    ylim([-1 1]);
    % ylim([-2 1.5]);
    title("C, " + depths(i) + "mm");
end
set(gcf, 'color', 'w');


figure;
channel = 79;
subplot(3,1,1); plotdepths(readings, channel, [28 61; 80 113; 131 164]);
subplot(3,1,2); plotdepths(readings, channel, [183 216; 234 267; 285 318]);
subplot(3,1,3); plotdepths(readings, channel, [337 370; 388 421; 439 472]);
set(gcf, 'color', 'w', 'position', [644 165 310 631]);


figure;
channel = 290;
subplot(3,1,1); plotdepths(readings, channel, [28 61; 80 113; 131 164]);
subplot(3,1,2); plotdepths(readings, channel, [183 216; 234 267; 285 318]);
subplot(3,1,3); plotdepths(readings, channel, [337 370; 388 421; 439 472]);
set(gcf, 'color', 'w', 'position', [994 155 310 631]);
return

%% Data stream
figure();
heatmap(normalize(readings, "range", [0 1]).', "colormap", gray); grid off
colorbar off
Ax = gca;
Ax.XDisplayLabels = nan(size(Ax.XDisplayData));
Ax.YDisplayLabels = nan(size(Ax.YDisplayData));
set(gcf, 'color', 'w', 'position', [139 250 1274 527]);

function magnitudes = plotdepths(readings, channel, locs)
    readings = 1000.*readings;
    for i = 1:size(locs, 1)
        plot(0:1.08:1.08*(locs(i,2)-locs(i,1)),  readings(locs(i, 1):locs(i, 2), channel)-readings(locs(i, 1), channel), 'linewidth', 2);
        hold on
    end
    box off
    xlim([0 46]);
    ylim([-1.5 1.5]);
    set(gca, 'linewidth', 2, 'fontsize', 15);

    sum = [0 0 0];
    for i = 1:3
        sum(1) = sum(1) + readings(locs(1, 1)+5+(i-1)*10, channel) - readings(locs(1, 1)+(i-1)*10, channel);
        sum(2) = sum(2) + readings(locs(2, 1)+5+(i-1)*10, channel) - readings(locs(2, 1)+(i-1)*10, channel);
        sum(3) = sum(3) + readings(locs(3, 1)+5+(i-1)*10, channel) - readings(locs(3, 1)+(i-1)*10, channel);
    end

    magnitudes = sum ./ 3;
    hold off
end