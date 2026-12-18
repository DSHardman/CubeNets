touchtype = {"Conductive"; "Press"};
backgroundcolors = ['r'; 'g'];
n = 200;

clear device
device = serialport("COM20",9600);
device.Timeout = 25;

clf
types = zeros([n, 1]);
datas = zeros([n, 360]);
baselines = zeros([n, 360]);
locations = zeros([n, 2]);

for i = 1:n
    types(i) = randi(2);
    sgtitle(string(i) + ", " + touchtype{types(i)});
    set(gcf, 'color', backgroundcolors(types(i)));

    while 1
        location = [120*rand(), 90*rand()-30];
        if location(2) <= 30 && location(2) >= 0
            break
        else
            if location(1) >= 30 && location(1) <= 60
                break
            end
        end
    end
    locations(i, :) = location;
    pause();

    baselines(i, :) = readamodo(device, 1);
    subplot(1,2,1);
    foldexplodecube(SkinResponse(rand([6001,1]), nan, [targetpositions; location]), 1, 0, 1);
    clim([0 30]);
    set(gcf, 'color', backgroundcolors(types(i)));

    pause();
    clf
    datas(i, :) = readamodo(device, 1);
    subplot(1,2,2);
    plot(datas(i, :) - baselines(i, :));

end

function data = readamodo(device, n)
    if nargin == 1
        n = 1;
    end
    flush(device); readline(device);
    data = zeros([1 360]);
    for i = 1:n
        temp = split(readline(device), ",");
        for j = 1:360
            if contains(char(temp(j)), 'C')
                fprintf("Clipped\n");
                unclipped = char(temp(j));
                unclipped = unclipped(1:end-1);
                data(j) = data(j) + str2num(unclipped);
            else
                data(j) = data(j) + str2num(temp(j));
            end
        end
    end
    data = data./n;
end