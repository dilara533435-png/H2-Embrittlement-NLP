%% H2 Pipeline Embrittlement NLP - Rapor Grafikleri
%% H2 Pipeline Embrittlement NLP - Report Graphs
clear; clc; close all;

outDir = 'Report_Graphs';
if ~isfolder(outDir), mkdir(outDir); end

% --- 1. Chart: 50-Article Test Set Evaluation Metrics ---
evalFile = 'Evaluation_Metrics_50.csv';
E = readtable(evalFile, 'TextType', 'string');
E_plot = E(1:6, :); % Exclude OVERALL row

figure('Name', 'Evaluation Metrics', 'Color', 'w', 'Position', [100 100 900 450]);
vals = [E_plot.Precision, E_plot.Recall, E_plot.F1_Score];
b = bar(vals);
b(1).FaceColor = [0.20 0.45 0.70]; % Precision - Blue
b(2).FaceColor = [0.85 0.45 0.20]; % Recall - Orange
b(3).FaceColor = [0.25 0.65 0.45]; % F1-Score - Green

set(gca, 'XTickLabel', strrep(E_plot{:,1}, '_', '\_'), 'FontSize', 10);
ylim([0 1.05]);
ylabel('Score');
title('50-Article Test Set Evaluation Metrics (Rule-Based NER)');
legend({'Precision', 'Recall', 'F1-Score'}, 'Location', 'northeast');
grid on;
saveas(gcf, fullfile(outDir, '1_Evaluation_Metrics.png'));

% --- 2. Chart: Top 10 Steel Grades ---
fMet = readtable(fullfile('Results_Metallurgy', 'Term_Frequency.csv'), 'TextType', 'string');
topSteel = fMet(fMet.Label == "STEEL_GRADE", :);
topSteel = topSteel(1:min(10, height(topSteel)), :);

figure('Name', 'Top Steel Grades', 'Color', 'w', 'Position', [150 150 800 420]);
barh(flipud(topSteel.Documents), 'FaceColor', [0.25 0.45 0.65]);
set(gca, 'YTick', 1:height(topSteel), 'YTickLabel', flipud(topSteel.Canonical), 'FontSize', 10);
xlabel('Number of Unique Articles (out of 150)');
title('Most Frequently Studied Pipeline Steel Grades');
grid on;
saveas(gcf, fullfile(outDir, '2_Top_Steel_Grades.png'));

% --- 3. Chart: Top 10 Damage Mechanisms ---
topDmg = fMet(fMet.Label == "DAMAGE_MECHANISM", :);
topDmg = topDmg(1:min(10, height(topDmg)), :);

figure('Name', 'Top Damage Mechanisms', 'Color', 'w', 'Position', [200 200 850 420]);
barh(flipud(topDmg.Documents), 'FaceColor', [0.75 0.30 0.25]);
set(gca, 'YTick', 1:height(topDmg), 'YTickLabel', flipud(topDmg.Canonical), 'FontSize', 10);
xlabel('Number of Unique Articles (out of 150)');
title('Most Frequently Reported Hydrogen Damage Mechanisms');
grid on;
saveas(gcf, fullfile(outDir, '3_Top_Damage_Mechanisms.png'));

% --- 4. Chart: Top PNGE Parameters & Gas Impurities ---
fPnge = readtable(fullfile('Results_PNGE', 'Term_Frequency_PNGE.csv'), 'TextType', 'string');
topPnge = fPnge(1:min(12, height(fPnge)), :);

figure('Name', 'Top PNGE Terms', 'Color', 'w', 'Position', [250 250 850 450]);
barh(flipud(topPnge.Documents), 'FaceColor', [0.20 0.60 0.50]);
set(gca, 'YTick', 1:height(topPnge), 'YTickLabel', flipud(topPnge.Canonical), 'FontSize', 10);
xlabel('Number of Unique Articles (out of 150)');
title('Most Frequent PNGE Parameters & Gas Impurities');
grid on;
saveas(gcf, fullfile(outDir, '4_Top_PNGE_Terms.png'));

fprintf('All graphs have been saved to the %s folder!\n', outDir);
