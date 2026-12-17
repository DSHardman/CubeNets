function [sum, targetpositions, prediction] = plotWAMScube(datab, filename)

    if nargin == 1
        load("Data/FoldedSides/AllFoldedSides.mat");
    else
        load(filename);
    end
    responses = responseobject.responses;
    targetpositions = responseobject.positions;

    % Normally:
    % responses = normalize(tanh(responses).').';
    % datab = normalize(tanh(datab).').';

    % With combined 3D datasets
    responses = filloutliers(responses, "clip");
    responses = (responses.'./vecnorm(responses.')).';
    datab = filloutliers(datab, "clip");
    datab = (datab.'./vecnorm(datab.')).';

    % Generate test & train sets
    traininds = randperm(length(targetpositions));
    responses = responses(traininds, :);
    targetpositions = targetpositions(traininds, :);
    
    combinations = 1:360;
    
    sum = zeros([size(responses, 1), 1]);
    for j = 1:length(combinations)
        newsum = datab(combinations(j))*responses(:, combinations(j));
        if isempty(find(isnan(newsum), 1))
            sum = sum + newsum;
        end
    end
    
    % Prediction is brightest pixel
    [~, ind] = sort(sum, 'descend');
    prediction = targetpositions(ind(1), :);
    
    % % Plot prediction
    scatter(targetpositions(:,1), targetpositions(:,2), 50, sum, 'filled');
    sum = max(sum, 0);
    % clim([0 max(0.03, max(sum))]);
    % colorbar
    % 
    hold on
    scatter(prediction(1), prediction(2), 200, 'm', 'filled');
    % axis off
    % set(gca, 'XDir', 'reverse', 'YDir', 'reverse');
    % set(gcf, 'color', 'w');
    % hold off
    % drawnow();

    % interpolatedcube(targetpositions(:,1), targetpositions(:,2), sum);
    colorbar off

    hold on
    % Add ground truth and predicted touch locations
    % scatter(testpositions(i, 1), testpositions(i, 2), 50, 'r', 'filled');
    % scatter(prediction(1), prediction(2), 50, 'm', 'filled');
    axis off
    set(gcf, 'color', 'w');

end
