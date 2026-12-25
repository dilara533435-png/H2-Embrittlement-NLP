%% Precision, Recall and F1-Score Evaluation on 50-Article Test Set
clear; clc;

% 1. Load Ground Truth (Manually Labeled 50 Articles)
gtFile = 'Test_Set_50_Merged.xlsx';
assert(isfile(gtFile), 'Test_Set_50_Merged.xlsx not found! Please place it in H2_NLP_Proje.');
GT = readtable(gtFile, 'TextType', 'string');

% 2. Run Models (Both Metallurgy and PNGE)
[Pred, ~] = addMetallurgy(GT(:, {'ID', 'Title', 'Abstract'}));
[Pred, ~] = addPNGE(Pred);

% 3. 6-Label Mapping for Comparison
gtCols   = ["STEEL_GRADE", "MICROSTRUCTURE", "DAMAGE_MECHANISM", ...
            "H2_BLEND_RATIO", "OPERATING_COND", "GAS_IMPURITY"];
predCols = ["Nehir_STEEL_GRADE", "Nehir_MICROSTRUCTURE", "Nehir_DAMAGE_MECHANISM", ...
            "PNGE_H2_BLEND_RATIO", "PNGE_OPERATING_COND", "PNGE_GAS_IMPURITY"];

nLabels = numel(gtCols);
TP_all = zeros(nLabels, 1);
FP_all = zeros(nLabels, 1);
FN_all = zeros(nLabels, 1);
Prec   = zeros(nLabels, 1);
Rec    = zeros(nLabels, 1);
F1     = zeros(nLabels, 1);

% 4. Flexible TP / FP / FN Calculation (Partial Match Supported)
for c = 1:nLabels
    tp = 0; fp = 0; fn = 0;
    for i = 1:height(GT)
        gRaw = GT.(char(gtCols(c)))(i);
        pRaw = Pred.(char(predCols(c)))(i);
        
        gList = cleanSplit(gRaw);
        pList = cleanSplit(pRaw);
        
        matchedG = false(numel(gList), 1);
        for p = 1:numel(pList)
            hit = false;
            for g = 1:numel(gList)
                if ~matchedG(g) && (contains(gList(g), pList(p)) || contains(pList(p), gList(g)))
                    hit = true;
                    matchedG(g) = true;
                    break;
                end
            end
            if hit
                tp = tp + 1;
            else
                fp = fp + 1;
            end
        end
        fn = fn + sum(~matchedG);
    end
    
    TP_all(c) = tp; FP_all(c) = fp; FN_all(c) = fn;
    Prec(c) = tp / max(tp + fp, 1);
    Rec(c)  = tp / max(tp + fn, 1);
    F1(c)   = 2 * (Prec(c) * Rec(c)) / max(Prec(c) + Rec(c), eps);
end

% 5. Build and Save Results Table
EvalTable = table(gtCols', TP_all, FP_all, FN_all, round(Prec, 3), round(Rec, 3), round(F1, 3), ...
    'VariableNames', {'Label', 'TP', 'FP', 'FN', 'Precision', 'Recall', 'F1_Score'});

% Overall (Micro) Average
tpT = sum(TP_all); fpT = sum(FP_all); fnT = sum(FN_all);
pMicro = tpT / max(tpT + fpT, 1);
rMicro = tpT / max(tpT + fnT, 1);
f1Micro = 2 * (pMicro * rMicro) / max(pMicro + rMicro, eps);
MicroRow = {"OVERALL (Micro)", tpT, fpT, fnT, round(pMicro, 3), round(rMicro, 3), round(f1Micro, 3)};
EvalTable = [EvalTable; MicroRow];

disp('--- 50-ARTICLE TEST SET EVALUATION RESULTS ---');
disp(EvalTable);
writetable(EvalTable, 'Evaluation_Metrics_50.csv');

% Yardımcı Fonksiyon: ";" ile ayır, küçük harfe çevir, boşlukları temizle
function arr = cleanSplit(strVal)
    if ismissing(strVal) || strlength(strtrim(strVal)) == 0
        arr = strings(0);
        return;
    end
    s = lower(strtrim(strVal));
    % "(boş)" veya "(boş - ...)" yazan notlari bos kabul et
    if startsWith(s, "(boş") || startsWith(s, "(bos")
        arr = strings(0);
        return;
    end
    % Tum tire turlerini standart '-' yap ve gorunmez bosluklari temizle
    s = regexprep(s, '[–—−‐‑]', '-');
    s = regexprep(s, '[\s\xA0\u2007\u2009\u202F]+', ' ');
    
    parts = split(s, ";");
    parts = strtrim(parts);
    arr = parts(parts ~= "");
end
