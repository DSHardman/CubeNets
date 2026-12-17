load("Data/StaticSweep/StaticSweepPlot.mat");
touches = [-2 -0.5; -2 0; -2 0.5; -1.5 -0.5; -1.5 0; -1.5 0.5;...
    -1 -0.5; -1 0; -1 0.5; -0.5 -0.5; -0.5 0; -0.5 0.5;...
    0 -1.5; 0 -1; 0 -0.5; 0 0; 0 0.5; 0 1; 0 1.5;...
    0.5 -1.5; 0.5 -1; 0.5 -0.5; 0.5 0; 0.5 0.5; 0.5 1; 0.5 1.5;...
    1 -1.5; 1 -1; 1 -0.5; 1 0; 1 0.5; 1 1; 1 1.5;...
    1.5 -0.5; 1.5 0; 1.5 0.5; 2 -0.5; 2 0; 2 0.5];
    
correlations = zeros([39 1]);

clf
for n = 1:39 %[7 17 21 38]
    % Get homogeneous signals
    sim_img= mk_image(fmdl,1);
    homo_c = 1;
    for j = 1:length(sim_img.elem_data)
        sim_img.elem_data(j) = homo_c;
    end
    sim_img.fwd_solve.get_all_meas = 1;
    vh = fwd_solve(sim_img);

    % Get inclusion signals
    inclusion_c = 100;
    radius = 0.3;
    for i = 1:length(fmdl.elems)
        corners = [fmdl.nodes(fmdl.elems(i, 1), :);...
            fmdl.nodes(fmdl.elems(i, 2), :);...
            fmdl.nodes(fmdl.elems(i, 3), :)];
        centroid = mean(corners);
        if rssq(centroid-touches(n, :)) <= radius
            sim_img.elem_data(i) = inclusion_c;
        end
    end
    sim_img.fwd_solve.get_all_meas = 1;
    vc = fwd_solve(sim_img);


    subplot(2,1,1);
    plot(abs(vc.meas)./vecnorm(abs(vc.meas)), 'linewidth', 2, 'color', 'b');
    hold on
    plot(datas(n, :)./vecnorm(datas(n, :)), 'linewidth', 2, 'color', 'r');
    xlim([1 360]); box off;
    set(gca, 'linewidth', 2, 'fontsize', 15);

    subplot(2,1,2);
    simsignal = abs(vc.meas)-abs(vh.meas);
    simsignal = simsignal./vecnorm(simsignal);
    plot(simsignal, 'linewidth', 2, 'color', 'b');
    hold on
    realsignal = datas(n, :)-baselines(n, :);
    realsignal = realsignal./vecnorm(realsignal);
    plot(realsignal, 'linewidth', 2, 'color', 'r');
    xlim([1 360]); box off;
    set(gca, 'linewidth', 2, 'fontsize', 15);

    set(gcf, 'color', 'w', 'position', [818   227   427   530]);

    correlations(n) = dot(abs(realsignal), abs(simsignal));

    % pause();
    % exportgraphics(gcf, "sim2real"+string(n)+".pdf");
    clf
   
end

clf
subplot(2,1,1);
plot(abs(vh.meas)./vecnorm(abs(vh.meas)), 'color', 'b', 'linewidth', 2);
hold on
plot(baselines(n, :)./vecnorm(baselines(n, :)), 'color', 'r', 'linewidth', 2);
xlim([1 360]); box off;
set(gca, 'linewidth', 2, 'fontsize', 15);
set(gcf, 'color', 'w', 'position', [818   227   427   530]);
% exportgraphics(gcf, "sim2realbaseline.pdf");

return

%% Part 2: correlations
scatter(touches(:,1), touches(:,2), 400*correlations, 'k', 'filled');
hold on
for i = 1:39
    text(touches(i, 1), touches(i, 2)+0.15, string(correlations(i)), "FontSize", 13, "HorizontalAlignment", "center");
end
axis equal
axis off
set(gcf, 'color', 'w');