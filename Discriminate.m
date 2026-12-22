% n = 200; % How many top ranked channels?
repeats = 10;

accumulateresults = zeros([36 repeats]);

for n_f = 1:36
n = n_f*10

%% Part 1: Create and train model
% Load info from 6000 presses
load("Data\AmodoRandomsBcond\AmodoBcondExtracted.mat");
condresponse = responseobject;
load("Data\AmodoRandomsBins\AmodoBinsExtracted.mat");
insresponse = responseobject;
startresponses = [insresponse.responses; condresponse.responses];
types = [zeros([3000 1]); ones([3000 1])];

% % Alternatively, load info from 200 folded presses
% load("Data/Discrimination/200combined.mat");
% startresponses = datas - baselines;

class1 = 0;
class2 = 0;
classtotal = 0;
for i = 1:repeats
    i
    
    [idx,scores] = fscmrmr(startresponses, types);
    allresponses = startresponses(:, idx(1:n));

    % Clip then scale
    allresponses = filloutliers(allresponses, "clip");
    allresponses = (allresponses.'./vecnorm(allresponses.')).';

    
    % Randomly partition data
    cv = cvpartition(types, 'HoldOut', 0.1); % 10% test set
    % cv = cvpartition(types, 'HoldOut', 0.2); % 20% test set
    
    % Extract training and test sets
    Xtrain = allresponses(training(cv), :);
    Ytrain = types(training(cv));
    Xtest = allresponses(test(cv), :);
    Ytest = types(test(cv));
    
    % Train classifier

    % Option 1: linear comparison
    % Mdl = fitclinear(Xtrain, Ytrain);

    % Option 2: with hyperparameter optimization
    % Mdl = fitcsvm(Xtrain, Ytrain, "Verbose", 0, 'KernelFunction', 'rbf', ...
    %     'Standardize', false, ...
    %     'OptimizeHyperparameters', 'auto', ...
    %     'HyperparameterOptimizationOptions', ...
    %     struct('Kfold', 5, ...
    %            'MaxObjectiveEvaluations', 40, ...
    %            'ShowPlots', repeats==1));

    % Option 3: no hyperparameter optimization
    Mdl = fitcsvm(Xtrain, Ytrain, ...
        'KernelFunction', 'rbf', ...
        'Standardize', false, ...
        'KernelScale', 'auto', ...
        'BoxConstraint', 1);

    % Option 4: ensemble of decision trees
    % Mdl = fitcensemble(Xtrain, Ytrain, ...
    % 'Method', 'Bag', ...
    % 'NumLearningCycles', 100, ...
    % 'Learners', templateTree('MaxNumSplits', 20));

    % Predict test set classifications
    Ypred = predict(Mdl, Xtest);
    
    % Return accuracies
    C = confusionmat(Ytest, Ypred);
    classAccuracy = 100 * diag(C) ./ sum(C, 2);
    class1 = class1 + classAccuracy(1);
    class2 = class2 + classAccuracy(2);
    classtotal = classtotal + 100*(length(find(Ypred==Ytest))/length(Ypred));
    accumulateresults(n_f, i) = 100*(length(find(Ypred==Ytest))/length(Ypred));

end

% Output accuracy to command line
% class1/repeats
% class2/repeats
% classtotal/repeats;
end


% Confusion matrix
figure;
confusionchart(Ytest, Ypred);
title('Linear Classifier Confusion Matrix');

return
%% Part 2: test on different flat set

% Flat configuration
load("Data/FoldingProcessFilmed/MultimodalExtracted.mat");
readings = readings(8:end, :); readingtimes = readingtimes(8:end);
periods = 1 + [6 10; 13 15; 17 19; 21 23; 25 27; 29 32; 34 36; 38 40;...
    42 44; 47 50; 52 54; 56 58; 62 67];
filmedresponses = readings(periods(:, 1), :) - readings(periods(:, 2), :);
testtypes = [1; 1; 0; 0; 1; 0; 1; 0; 1; 0; 1; 0; 0];

filmedresponses = filmedresponses(:, idx(1:n));
filmedresponses = filloutliers(filmedresponses, "clip");
filmedresponses = (filmedresponses.'./vecnorm(filmedresponses.')).';
filmedpred = predict(Mdl, filmedresponses);
length(find(filmedpred==testtypes))/0.13