[readings, readingtimes] = extracteit("Data/FoldingProcessFilmed/FilmFoldedWAMS.log");

% Extract data from EIT board
function [readings, readingtimes] = extracteit(filename)
    lines = readlines(filename);
    lines = lines(3:end-1);
    
    readings = zeros([length(lines), 360]);
    readingtimes(length(lines)) = datetime();

    for i = 1:length(lines)
        if mod(i, 100) == 0
            i
        end
        line = char(lines(i));
        readingtimes(i) = datetime(line(2:24));
        response = str2double(split(line(27:end), ","));
        if length(response) >= 360
            readings(i, :) = response(1:360);
        end
    end
end
