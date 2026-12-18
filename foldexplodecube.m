function [targetside, predside] = foldexplodecube(responseobject, response, addtarget, addpred)
    
    if nargin==2
        addtarget = 0;
        addpred = 0;
    end

    clear sides
    for i = 1:6
        sides(i) = SkinResponse([], NaN, []);
    end

    % Sort into cube sides
    targetside = 0; predside = 0;
    for i = 1:length(responseobject.positions(:, 1))
        if responseobject.positions(i, 1) < 30
            % SIDE 1
            sides(1).positions = [sides(1).positions; responseobject.positions(i, :)];
            sides(1).responses = [sides(1).responses; responseobject.responses(i, :)];
            targetside = predside; predside = 1;
        elseif responseobject.positions(i, 1) > 60 && responseobject.positions(i, 1) < 90
            % SIDE 3
            sides(3).positions = [sides(3).positions; responseobject.positions(i, :)];
            sides(3).responses = [sides(3).responses; responseobject.responses(i, :)];
            targetside = predside; predside = 3;
        elseif responseobject.positions(i, 1) > 90
            % SIDE 4
            sides(4).positions = [sides(4).positions; responseobject.positions(i, :)];
            sides(4).responses = [sides(4).responses; responseobject.responses(i, :)];
            targetside = predside; predside = 4;
        elseif responseobject.positions(i, 2) > 30
            % SIDE 5
            sides(5).positions = [sides(5).positions; responseobject.positions(i, :)];
            sides(5).responses = [sides(5).responses; responseobject.responses(i, :)];
            targetside = predside; predside = 5;
        elseif responseobject.positions(i, 2) < 0
            % SIDE 6
            sides(6).positions = [sides(6).positions; responseobject.positions(i, :)];
            sides(6).responses = [sides(6).responses; responseobject.responses(i, :)];
            targetside = predside; predside = 6;
        else
            % SIDE 2
            sides(2).positions = [sides(2).positions; responseobject.positions(i, :)];
            sides(2).responses = [sides(2).responses; responseobject.responses(i, :)];
            targetside = predside; predside = 2;
        end
    end

    plot3(nan, nan, nan);
    hold on
    view([-42 32]);

    scatter3(zeros(size(sides(1).positions(:,1))), sides(1).positions(:,2)./30, sides(1).positions(:,1)./30, 50, sides(1).responses(:, response), 'filled');

    scatter3((sides(2).positions(:,1)-30)./30, sides(2).positions(:,2)./30, ones(size(sides(2).positions(:,1))), 50, sides(2).responses(:, response), 'filled');

    scatter3(2*ones(size(sides(3).positions(:,1))), sides(3).positions(:,2)./30, (90-sides(3).positions(:,1))./30, 50, sides(3).responses(:, response), 'filled');

    scatter3((120-sides(4).positions(:,1))./30, sides(4).positions(:,2)./30, -1*ones(size(sides(4).positions(:,1))), 50, sides(4).responses(:, response), 'filled');

    scatter3((sides(5).positions(:,1)-30)./30, 2*ones(size(sides(5).positions(:,1))), (60-sides(5).positions(:,2))./30, 50, sides(5).responses(:, response), 'filled');

    scatter3((sides(6).positions(:,1)-30)./30, zeros(size(sides(6).positions(:,1))), (sides(6).positions(:,2)+30)./30, 50, sides(6).responses(:, response), 'filled');

    line([0 0], [0 0], [0 1], 'Color', 'k');
    line([0 0], [0 1], [0 0], 'Color', 'k');
    line([0 1], [0 0], [0 0], 'Color', 'k');
    line([0 0], [0 1], [1 1], 'Color', 'k');
    line([0 1], [0 0], [1 1], 'Color', 'k');
    % line([1 1], [1 0], [0 0], 'Color', 'k');
    % line([1 1], [1 1], [0 1], 'Color', 'k');
    % line([1 0], [1 1], [0 0], 'Color', 'k');
    line([1 1], [0 1], [1 1], 'Color', 'k');
    line([1 1], [0 0], [1 0], 'Color', 'k');
    line([0 1], [1 1], [1 1], 'Color', 'k');
    line([0 0], [1 1], [1 0], 'Color', 'k');

    line([0 0], [1 1], [-1 0], 'Color', 'k', 'linestyle', ':');
    line([0 0], [0 0], [-1 0], 'Color', 'k', 'linestyle', ':');
    % line([1 1], [1 1], [-1 0], 'Color', 'k', 'linestyle', ':');
    line([1 1], [0 0], [-1 0], 'Color', 'k', 'linestyle', ':');

    line([1 2], [0 0], [0 0], 'Color', 'k', 'linestyle', ':');
    % line([1 2], [1 1], [0 0], 'Color', 'k', 'linestyle', ':');
    line([1 2], [0 0], [1 1], 'Color', 'k', 'linestyle', ':');
    line([1 2], [1 1], [1 1], 'Color', 'k', 'linestyle', ':');

    line([0 0], [1 2], [0 0], 'Color', 'k', 'linestyle', ':');
    line([0 0], [1 2], [1 1], 'Color', 'k', 'linestyle', ':');
    % line([1 1], [1 2], [0 0], 'Color', 'k', 'linestyle', ':');
    line([1 1], [1 2], [1 1], 'Color', 'k', 'linestyle', ':');

    if addtarget && targetside == 1
        scatter3(0, sides(1).positions(end-1,2)/30, sides(1).positions(end-1,1)/30, 150, 'r', 'filled');
    end
    if addpred && predside == 1
        scatter3(0, sides(1).positions(end,2)/30, sides(1).positions(end,1)/30, 150, 'm', 'filled');
    end

    if addtarget && targetside == 2
        scatter3((sides(2).positions(end-1,1)-30)/30, sides(2).positions(end-1,2)/30, 1, 150, 'r', 'filled');
    end
    if addpred && predside == 2
        scatter3((sides(2).positions(end,1)-30)/30, sides(2).positions(end,2)/30, 1, 150, 'm', 'filled');
    end

    if addtarget && targetside == 3
        scatter3(2, sides(3).positions(end-1,2)/30, (90-sides(3).positions(end-1,1))/30, 150, 'r', 'filled');
    end
    if addpred && predside == 3
        scatter3(2, sides(3).positions(end,2)/30, (90-sides(3).positions(end,1))/30, 150, 'm', 'filled');
    end

    if addtarget && targetside == 4
        scatter3((120-sides(4).positions(end-1,1))/30, sides(4).positions(end-1,2)/30, -1, 150, 'r', 'filled');
    end
    if addpred && predside == 4
        scatter3((120-sides(4).positions(end,1))/30, sides(4).positions(end,2)/30, -1, 150, 'm', 'filled');
    end

    if addtarget && targetside == 5
        scatter3((sides(5).positions(end-1,1)-30)/30, 2, (60-sides(5).positions(end-1,2))/30, 150, 'r', 'filled');
    end
    if addpred && predside == 5
        scatter3((sides(5).positions(end,1)-30)/30, 2, (60-sides(5).positions(end,2))/30, 150, 'm', 'filled');
    end

    if addtarget && targetside == 6
        scatter3((sides(6).positions(end-1,1)-30)/30, 0, (sides(6).positions(end-1,2)+30)/30, 150, 'r', 'filled');
    end
    if addpred && predside == 6
        scatter3((sides(6).positions(end,1)-30)/30, 0, (sides(6).positions(end,2)+30)/30, 150, 'm', 'filled');
    end

    axis equal
    axis off
    set(gcf, 'color', 'w');
    set(gca, 'sortmethod', 'childorder');
    % view([-42 32]);
    clim([min(min(responseobject.responses(:, :))) max(max(responseobject.responses(:, :)))/1.2])
end