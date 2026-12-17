figure();
load("Data/AmodoRandomsBins/AmodoBinsExtracted.mat");
faces = returnfaces(responseobject.positions);

% for i = 1:3000
%     subplot(3,2,faces(i));
%     plot(abs(responseobject.responses(i, :)), 'color', 'k');
%     hold on
% end
for i = 1:6
    subplot(3,2,i);
    plot(mean(abs(responseobject.responses(find(faces==i), :))./max(mean(abs(responseobject.responses(find(faces==i), :))))), 'color', 'b', 'linewidth', 2);
end

% figure();
for i = 1:6
    subplot(3,2,i); load("Data/FoldedSides/FoldedSides"+string(i)+".mat");
    % plot(abs(responseobject.responses.'), 'color', 'k');
    hold on
    plot(mean(abs(responseobject.responses))./max(mean(abs(responseobject.responses))), 'color', 'r', 'linewidth', 2);
    xlim([1 360]);
    % ylim([-0.02 0.02]);
end


% function amended from WAMS script to match individual folded face labels
% function faces = returnfaces(positions)
%     faces = zeros([size(positions, 1), 1]);
%     for i = 1:size(positions, 1)
%         if positions(i, 1) < 30
%             faces(i) = 2;
%         elseif positions(i, 1) > 90
%             faces(i) = 5;
%         elseif positions(i, 1) >= 60
%             faces(i) = 3;
%         elseif positions(i, 2) > 30
%             faces(i) = 6; %check
%         elseif positions(i, 2) < 0
%             faces(i) = 1; %check
%         else
%             faces(i) = 4;
%         end
%     end
% end

% Matching shapes: indicates error in labelling?
function faces = returnfaces(positions)
    faces = zeros([size(positions, 1), 1]);
    for i = 1:size(positions, 1)
        if positions(i, 1) < 30
            faces(i) = 4;
        elseif positions(i, 1) > 90
            faces(i) = 5;
        elseif positions(i, 1) >= 60
            faces(i) = 3;
        elseif positions(i, 2) > 30
            faces(i) = 2;
        elseif positions(i, 2) < 0
            faces(i) = 6;
        else
            faces(i) = 1;
        end
    end
end