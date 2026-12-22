clf
close all

%% First mesh attempt: subtractive
% % Start with rectangle, from which elements will be removed
% n_elec = [24, 1];
% xy_size = [64, 48];
% xy_size = xy_size + 1;
% 
% xvec = linspace(-2,2,xy_size(1));
% yvec = linspace(-1.5,1.5,xy_size(2));
% fmdl = mk_grid_model([],xvec,yvec);
% 
% % Position electrodes
% el_nodes = [];
% for i = 1:8
%     el_nodes = [el_nodes 1305+(i-1)*8 1825+(i-1)*8];
% end
% el_nodes = [el_nodes 297 305 817 825];
% el_nodes = [el_nodes 2377 2385 2897 2905];
% 
% for i=1:length(el_nodes)
%     n = el_nodes(i);
%     fmdl.electrode(i).nodes= n;
%     fmdl.electrode(i).z_contact= 0.001; % choose a low value
% end
% 
% % Remove elements not from mesh
% to_remove = [];
% for i = 1:16
%     to_remove = [to_remove 1+(i-1)*128:64+(i-1)*128];
%     to_remove = [to_remove 97+(i-1)*128:128+(i-1)*128];
%     to_remove = [to_remove 6017-(i-1)*128:6080-(i-1)*128];
%     to_remove = [to_remove 6113-(i-1)*128:6144-(i-1)*128];
% end
% 
% fmdl = remove_elems(fmdl, to_remove, {});

%% Additively build mesh and electrodes
clear elec_nodes;

% Mesh 1
elec_nodes{1}= [-1.75 -0.25];
[x,y] = meshgrid(linspace(-2,2,65), linspace(-0.5,0.5,17));
vtx= [x(:),y(:)];
fmdl1 = mk_fmdl_from_nodes(vtx, elec_nodes, 0.01, 'test');

% Mesh 2
elec_nodes{1}= [0 0.5];
[x,y] = meshgrid(linspace(0,1,17), linspace(0.5,1.5,17));
vtx= [x(:),y(:)];
fmdl2 = mk_fmdl_from_nodes(vtx, elec_nodes, 0.01, 'test');

% Mesh 3
elec_nodes{1}= [0 -0.5];
[x,y] = meshgrid(linspace(0,1,17), linspace(-1.5,-0.5,17));
vtx= [x(:),y(:)];
fmdl3 = mk_fmdl_from_nodes(vtx, elec_nodes, 0.01, 'test');

% Combine meshes
fmdl = merge_meshes(fmdl1, fmdl2, fmdl3);

% Add electrodes
el_nodes = [73 81 209 217 345 353 481 489 617 625 753 761,...
    889 897 1025 1033 1446 1574 1454 1582 1173 1301 1181 1309];
for i=1:length(el_nodes)
    n = el_nodes(i);
    fmdl.electrode(i).nodes= n;
    fmdl.electrode(i).z_contact= 0.001; % choose a low value
end

%% Generate stimulation patterns

% Create initial structure for stim pattern: this is overwritten
stim = mk_stim_patterns(24, 1, '{op}', '{ad}', {}, 1);
fmdl.stimulation = stim;

% Flat sets (mapping to breakout connectors)
sets = [2 4 6 8 7 5 3 1;
        6 8 10 12 11 9 7 5;
        10 12 14 16 15 13 11 9;
        24 22 12 11 9 10 21 23;
        12 11 20 18 17 19 9 10];

opadinds = [1 5 2 3 3 4 6 7 7 8;
            2 6 3 4 4 5 7 8 8 1;
            3 7 1 2 4 5 5 6 8 1;
            4 8 1 2 2 3 5 6 6 7;
            5 1 2 3 3 4 6 7 7 8;
            6 2 3 4 4 5 7 8 8 1;
            7 3 1 2 4 5 5 6 8 1;
            8 4 1 2 2 3 5 6 6 7];

adadinds = [1 2 3 4 4 5 5 6 6 7 7 8;
            2 3 4 5 5 6 6 7 7 8 8 1;
            3 4 1 2 5 6 6 7 7 8 8 1;
            4 5 1 2 2 3 6 7 7 8 8 1;
            5 6 1 2 2 3 3 4 7 8 8 1;
            6 7 1 2 2 3 3 4 4 5 8 1;
            7 8 1 2 2 3 3 4 4 5 5 6;
            8 1 2 3 3 4 4 5 5 6 6 7];

% % Add OPAD and ADAD for each of the 5 sets
n_stims = 0;

for i = 1:size(sets, 1)
    for j = 1:size(opadinds, 1)
        % Add OPAD measurements
        measmatrix = zeros([(size(opadinds,2)-2)/2, 24]);
        n_stims = n_stims + 1;
        fmdl.stimulation(n_stims).stim_pattern = sparse([sets(i, opadinds(j, 1)) sets(i, opadinds(j, 2))],1,[1,-1],24,1); 
        for k = 1:((size(opadinds,2)-2)/2)
            measmatrix(k, sets(i, opadinds(j, k*2+1))) = 1;
            measmatrix(k, sets(i, opadinds(j, k*2+2))) = -1;
        end
        fmdl.stimulation(n_stims).meas_pattern = sparse(measmatrix);
        fmdl.stimulation(n_stims).stimulation = 'Amp';
    end

    for j = 1:size(adadinds, 1)
        % Add ADAD measurements
        measmatrix = zeros([(size(adadinds,2)-2)/2, 24]);
        n_stims = n_stims + 1;
        fmdl.stimulation(n_stims).stim_pattern = sparse([sets(i, adadinds(j, 1)) sets(i, adadinds(j, 2))],1,[1,-1],24,1);
        % fmdl.stimulation(n_stims).meas_pattern = sparse(1, [sets(i, adadinds(j, 3)) sets(i, adadinds(j, 4))],[1,-1],1,24);
        for k = 1:((size(adadinds,2)-2)/2)
            measmatrix(k, sets(i, adadinds(j, k*2+1))) = 1;
            measmatrix(k, sets(i, adadinds(j, k*2+2))) = -1;
        end
        fmdl.stimulation(n_stims).meas_pattern = sparse(measmatrix);
        fmdl.stimulation(n_stims).stimulation = 'Amp';
    end

end

%% Solve forward homogeneous model
sim_img= mk_image(fmdl,1);
homo_c = 1; % was 0.7
for j = 1:length(sim_img.elem_data)
    sim_img.elem_data(j) = homo_c;
end

sim_img.fwd_solve.get_all_meas = 1;
vh = fwd_solve(sim_img);

%% Add inclusions, solve forward, and plot
inclusion_c = 1.4; % was 0.3
location1 = [0.6 -0.2]; location2 = [-1.5 0]; radius = 0.15;
for i = 1:length(fmdl.elems)
    corners = [fmdl.nodes(fmdl.elems(i, 1), :);...
        fmdl.nodes(fmdl.elems(i, 2), :);...
        fmdl.nodes(fmdl.elems(i, 3), :)];
    centroid = mean(corners);
    if rssq(centroid-location1) <= radius || rssq(centroid-location2) <= radius
        sim_img.elem_data(i) = inclusion_c;
    end
end

sim_img.fwd_solve.get_all_meas = 1;
vc = fwd_solve(sim_img);

subplot(2,2,1);
show_fem(sim_img); axis off;
% Add electrode numbers
% for i = 1:24
%     elec_pos = mean(fmdl.nodes(fmdl.electrode(i).nodes, :), 1);
%     text(elec_pos(1), elec_pos(2), num2str(i), ...
%          'FontSize', 12, 'FontWeight', 'bold', 'Color', 'k', ...
%          'HorizontalAlignment', 'center');
% end

%% Plot quiver of injection which causes greatest voltage change
maxval = 0; channel = 0;
for i = 1:size(vh.volt, 2)
    if mean(abs(vc.volt(:, i) - vh.volt(:, i))) > maxval
        maxval = mean(abs(vc.volt(:, i) - vh.volt(:, i)));
        channel = i;
    end
end

% channels 49 and 4 used in simulation figure
channel = 4;

sim_img.fwd_model.mdl_slice_mapper.npx = 64;
sim_img.fwd_model.mdl_slice_mapper.npy = 64;
PLANE= [inf,inf,0];
sim_img.fwd_model.mdl_slice_mapper.level = PLANE;

subplot(2,2,2);
plot(polyshape([-2 0 0 1 1 2 2 1 1 0 0 -2 -2],...
    [-0.5 -0.5 -1.5 -1.5 -0.5 -0.5 0.5 0.5 1.5 1.5 0.5 0.5 -0.5]), 'facecolor', 'none');
hold on
scatter([-1.75:0.5:1.75 -1.75:0.5:1.75 0.25 0.75 0.25 0.75 0.25 0.75 0.25 0.75],...
    [-0.25*ones([1, 8]) 0.25*ones([1, 8]) -1.25 -1.25 -0.75 -0.75 0.75 0.75 1.25 1.25],...
    20, 'green', 'filled');
q = show_current(sim_img, vh.volt(:,channel));
quiver(q.xp,q.yp, q.xc,q.yc,5, 'b');
axis equal;
xlim([-2 2]);
ylim([-1.5 1.5]);
box off; axis off;
% title("Channel " + string(channel));

%% Plot measurements
subplot(2,2,3);
% line([channel channel], [0 5], 'color', 'k', 'LineStyle', '--');
hold on;
for i = 1:5
    plot([1+(i-1)*72:32+(i-1)*72], abs(vc.meas(1+(i-1)*72:32+(i-1)*72)), 'color', 'b', 'linewidth', 2);
    plot([33+(i-1)*72:72+(i-1)*72], abs(vc.meas(33+(i-1)*72:72+(i-1)*72)), 'color', 'b', 'linewidth', 2);
end
set(gca, 'linewidth', 2, 'fontsize', 15);
xlim([1 360]);
box off;

set(gcf, 'color', 'w');

%% Set up inverse model
inv2d= eidors_obj('inv_model', 'EIT inverse');
inv2d.reconst_type= 'difference';
inv2d.jacobian_bkgnd.value = 1;
inv2d.fwd_model= fmdl;
% inv2d.hyperparameter.value = 0.05; % In simulation
% inv2d.hyperparameter.value = 0.5; % In reconstructions
inv2d.hyperparameter.value = 0.1; % In reconstructions Dec 26
inv2d.solve=       'inv_solve_diff_GN_one_step';
inv2d.RtR_prior=   'prior_laplace';
inv2d.stimulation = fmdl.stimulation;

rec_img= inv_solve(inv2d, vh.meas, vc.meas);

subplot(2,2,4);
f = show_fem(rec_img, [1 0 0]); axis off;
colorbar off;

%% Plot actual data, if board attached
clear device
device = serialport("" + ...
    "COM20", 9600);
device.Timeout = 25;

flush(device); readline(device);
fprintf("Collecting baseline...\n");
baseline = zeros([1 360]);
for i = 1:1
    temp = split(readline(device), ",");
    for j = 1:360
        if contains(char(temp(j)), 'C')
            fprintf("Baseline Clipped\n");
            unclipped = char(temp(j));
            unclipped = unclipped(1:end-1);
            baseline(j) = baseline(j) + str2num(unclipped);
        else
            baseline(j) = baseline(j) + str2num(temp(j));
        end
    end
end
baseline = baseline./i;
fprintf("Baseline collected.\n");

baselinebuffer = [baseline; baseline; baseline; baseline];

figure();
% set(gcf, 'position', [979   123   391   186], 'color', 'w');


% Continuous mode: initial baseline
% while 1
alldata = zeros([150, 360]);
alldata(1,:) = baseline;
allbaselines = zeros([150, 360]);
allcheckpoints = zeros([150, 4]);
for i = 1:150
        % flush(device);
        % while length(temp) ~= 360
        %     temp = split(readline(device),",");
        % end
        temp = split(readline(device),",");
        for j = 1:360
            if contains(char(temp(j)), 'C')
                fprintf("Clipped\n");
                unclipped = char(temp(j));
                unclipped = unclipped(1:end-1);
                data(j) = str2num(unclipped);
            else
                data(j) = str2num(temp(j));
            end
        end
        
        alldata(i+1, :) = data;
        allbaselines(i+1, :) = baseline;
        baselinebuffer = [baselinebuffer(2:4, :); data];

        % rec_img= inv_solve(inv2d, baselinebuffer(1,:).', data.');
        rec_img= inv_solve(inv2d, baseline.', data.');

        % rec_img.calc_colours.clim = 0.00015;

        % rec_img.elem_data = -rec_img.elem_data;
        % upperlimit = 0.0003; % Cut colorbar at zero
        % rec_img.calc_colours.ref_level = upperlimit/2;
        % rec_img.calc_colours.clim = upperlimit/2;
        % if max(rec_img.elem_data) < upperlimit
        %     rec_img.calc_colours.ref_level = upperlimit/2;
        %     rec_img.calc_colours.clim = upperlimit/2;
        % end

        % rec_img.elem_data = max(rec_img.elem_data, 0);
        % upperlimit = 0.00015; % Cut colorbar at zero
        % if max(rec_img.elem_data) < upperlimit
        %     rec_img.calc_colours.ref_level = 0;
        %     rec_img.calc_colours.clim = upperlimit;
        % end

        % f = show_fem(rec_img, [1 0 0]);
        checkpoints = [rec_img.elem_data(1003) < -1e-4;
            rec_img.elem_data(1973) > 5e-4;
            rec_img.elem_data(2769) > 3e-4;
            rec_img.elem_data(631) < -3e-4];
        rec_img.elem_data(1973)
        allcheckpoints(i, :) = checkpoints.';

        if checkpoints(4)
            WriteToFusion('7');
            pause(2);
            temp = split(readline(device),",");
            % for j = 1:360
            %     if contains(char(temp(j)), 'C')
            %         fprintf("Clipped\n");
            %         unclipped = char(temp(j));
            %         unclipped = unclipped(1:end-1);
            %         baseline(j) = str2num(unclipped);
            %     else
            %         baseline(j) = str2num(temp(j));
            %     end
            % end
        elseif checkpoints(3)
            WriteToFusion('5');
            pause(2);
            % temp = split(readline(device),",");
            % for j = 1:360
            %     if contains(char(temp(j)), 'C')
            %         fprintf("Clipped\n");
            %         unclipped = char(temp(j));
            %         unclipped = unclipped(1:end-1);
            %         baseline(j) = str2num(unclipped);
            %     else
            %         baseline(j) = str2num(temp(j));
            %     end
            % end
        elseif checkpoints(2)
            WriteToFusion('2');
            pause(2);
            % temp = split(readline(device),",");
            % for j = 1:360
            %     if contains(char(temp(j)), 'C')
            %         fprintf("Clipped\n");
            %         unclipped = char(temp(j));
            %         unclipped = unclipped(1:end-1);
            %         baseline(j) = str2num(unclipped);
            %     else
            %         baseline(j) = str2num(temp(j));
            %     end
            % end
        elseif checkpoints(1)
            WriteToFusion('1');
            pause(2);
        %     temp = split(readline(device),",");
        %     for j = 1:360
        %         if contains(char(temp(j)), 'C')
        %             fprintf("Clipped\n");
        %             unclipped = char(temp(j));
        %             unclipped = unclipped(1:end-1);
        %             baseline(j) = str2num(unclipped);
        %         else
        %             baseline(j) = str2num(temp(j));
        %         end
        %     end
        end

        % axis off
        % plot(data); ylim([0 0.04])
        % title(string(i+1));
    % set(gcf, 'color', 'w', 'WindowState', 'fullscreen');
    % set(gcf, 'color', 'w');
    % colorbar('delete')


        drawnow();
end

% % Discrete mode: given baselines
% while 1
%     flush(device);
%     fprintf("Collecting baseline...\n");
%     readline(device);
%     temp = split(readline(device), ",");
%     for j = 1:360
%         if contains(char(temp(j)), 'C')
%             fprintf("Baseline Clipped\n");
%             unclipped = char(temp(j));
%             unclipped = unclipped(1:end-1);
%             baseline(j) = str2num(unclipped);
%         else
%             baseline(j) = str2num(temp(j));
%         end
%     end
% 
%     pause();
% 
%     flush(device);
%     fprintf("Collecting Data...\n");
%     readline(device);
%     temp = split(readline(device), ",");
%     for j = 1:360
%         if contains(char(temp(j)), 'C')
%             fprintf("Data Clipped\n");
%             unclipped = char(temp(j));
%             unclipped = unclipped(1:end-1);
%             data(j) = str2num(unclipped);
%         else
%             data(j) = str2num(temp(j));
%         end
%     end
% 
%     rec_img= inv_solve(inv2d, baseline.', data.');
% 
%     upperlimit = 0.00015; % Cut colorbar at zero
%     if max(rec_img.elem_data) < upperlimit
%         rec_img.calc_colours.ref_level = upperlimit/2;
%         rec_img.calc_colours.clim = upperlimit/2;
%     end
%     rec_img.elem_data = max(rec_img.elem_data, 0);
% 
% 
% 
%     f = show_fem(rec_img, [1 0 0]);
%     % set(gca, 'YDir', 'reverse', 'XDir', 'reverse'); % for video alignment
%     drawnow();
% 
%     pause();
% end


clear device

%%%




% f = show_fem(rec_img, [1 0 0]);
% eidors_colourbar(500,0);

