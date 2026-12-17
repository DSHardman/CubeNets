function plotindividualsides(data, baseline)
    plotWAMScube(data-baseline, "Data/FoldedSides/FoldedSides1.mat");
    hold on
    plotWAMScube(data-baseline, "Data/FoldedSides/FoldedSides2.mat");
    plotWAMScube(data-baseline, "Data/FoldedSides/FoldedSides3.mat");
    plotWAMScube(data-baseline, "Data/FoldedSides/FoldedSides4.mat");
    plotWAMScube(data-baseline, "Data/FoldedSides/FoldedSides5.mat");
    plotWAMScube(data-baseline, "Data/FoldedSides/FoldedSides6.mat");
end