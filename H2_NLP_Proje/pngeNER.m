function hits = pngeNER(texts)
% One string per article. Start and Finish are inclusive MATLAB indices.
file = fullfile(fileparts(mfilename('fullpath')), 'PNGE_Dictionary.csv');
D = readtable(file, 'TextType', 'string', 'Encoding', 'UTF-8', 'Delimiter', ',');
texts = string(texts);
A = zeros(0, 4);

for n = 1:numel(texts)
    if ismissing(texts(n)), continue; end
    s = char(texts(n));
    s(ismember(double(s), [160 8199 8201 8239])) = ' ';
    B = zeros(0, 3);
    for k = 1:height(D)
        patBody = char(D.Pattern(k));
        if D.Status(k) == "review"
            p = ['(?<![A-Za-z0-9])(?:' patBody ')(?![A-Za-z0-9])'];
        else
            p = ['(?i)(?<![A-Za-z0-9])(?:' patBody ')(?![A-Za-z0-9])'];
        end
        [st, fi] = regexp(s, p, 'start', 'end');
        for j = 1:numel(st)
            B(end+1, :) = [st(j), fi(j), k]; %#ok<AGROW>
        end
    end
    if isempty(B), continue; end
    [~, idx] = sortrows([B(:,1)-B(:,2), B(:,1)]);
    used = false(1, numel(s));
    for j = idx'
        span = B(j,1):B(j,2);
        if any(used(span)), continue; end
        used(span) = true;
        A(end+1, :) = [n, B(j,:)]; %#ok<AGROW>
    end
end

A = sortrows(A, [1 2]);
hits = array2table(A(:,1:3), 'VariableNames', {'DocIndex', 'Start', 'Finish'});
hits = [hits, D(A(:,4), {'Label', 'Subtype', 'Canonical', 'Status'})];
hits.Mention = strings(height(hits), 1);
hits.Context = strings(height(hits), 1);

for j = 1:height(hits)
    s = char(texts(A(j,1)));
    hits.Mention(j) = string(s(A(j,2):A(j,3)));
    hits.Context(j) = string(s(max(1, A(j,2)-75):min(end, A(j,3)+75)));
end
end

