function [result, hits] = addPNGE(T)
% Keep original columns. Add three PNGE candidate lists per document.
% T must have ID, Title, Abstract. Example: [R,H] = addPNGE(T);
assert(all(ismember({'ID','Title','Abstract'}, T.Properties.VariableNames)));
assert(numel(unique(T.ID)) == height(T) && ~any(ismissing(T.ID)));
names = ["PNGE_H2_BLEND_RATIO", "PNGE_OPERATING_COND", "PNGE_GAS_IMPURITY"];
assert(~any(ismember(names, string(T.Properties.VariableNames))));

a = string(T.Title); b = string(T.Abstract);
a(ismissing(a)) = ""; b(ismissing(b)) = "";
hits = pngeNER(a + string(newline) + b);
hits.ID = T.ID(hits.DocIndex, :);

result = T;
for name = names
    col = strings(height(T), 1);
    targetLabel = extractAfter(name, "PNGE_");
    for n = 1:height(T)
        keep = hits.DocIndex == n & hits.Label == targetLabel;
        if any(keep)
            col(n) = strjoin(unique(hits.Mention(keep), 'stable'), "; ");
        end
    end
    result.(char(name)) = col;
end
end

