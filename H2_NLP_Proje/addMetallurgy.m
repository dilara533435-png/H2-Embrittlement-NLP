function [result, hits] = addMetallurgy(T)
% Keep original columns. Add three canonical candidate lists per document.
% T must have ID, Title, Abstract. Example: [R,H] = addMetallurgy(T);
assert(all(ismember({'ID','Title','Abstract'},T.Properties.VariableNames)));
assert(numel(unique(T.ID))==height(T) && ~any(ismissing(T.ID)));
names = ["Nehir_STEEL_GRADE","Nehir_MICROSTRUCTURE","Nehir_DAMAGE_MECHANISM"];
assert(~any(ismember(names,string(T.Properties.VariableNames))));
a = string(T.Title); b = string(T.Abstract);
a(ismissing(a)) = ""; b(ismissing(b)) = "";
hits = metallurgyNER(a + string(newline) + b);
hits.ID = T.ID(hits.DocIndex,:);
result = T;
for name = names
    col = strings(height(T),1);
    for n = 1:height(T)
        keep = hits.DocIndex==n & hits.Label==extractAfter(name,"Nehir_");
        if any(keep)
            col(n) = strjoin(unique(hits.Canonical(keep),'stable'),"; ");
        end
    end
    result.(char(name)) = col;
end
end

