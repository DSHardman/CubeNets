% load("Data/FoldedFilm/FoldedFilm.mat");
load("Data/FoldedSides/WAMSFilm1.mat");
% load("Data/FoldedSides/WAMSFilm2.mat");

for i = 1:7
    % rec_img = inv_solve(inv2d, datas(i, :).', baselines(i, :).');
    % eresponse = eidorsto3d(rec_img, [1 1 1 1 1 1]);
    % foldexplodecube(eresponse, 1);

    plotall4(datas(i, :), baselines(i, :), nan);

    % hold on
    % scatter(touches(i, 1), touches(i, 2), 50, 'm', 'filled');
    % hold off
    % % title(string(i));
    % set(gcf, 'color', 'none');
    % axis off
    % colorbar off
    % exportgraphics(gca, "foldedWAMs"+string(i)+".pdf", "resolution", 100);
    exportgraphics(gca, "foldedWAMs"+string(i)+".png", "resolution", 200);
    % exportgraphics(gca, "foldedtouch"+string(i)+".pdf",...
    %     'BackgroundColor','none', 'ContentType', 'Vector');
    
    pause();
    clf

end
return