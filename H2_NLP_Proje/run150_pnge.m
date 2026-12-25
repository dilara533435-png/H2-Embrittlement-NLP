function [R, H, F, C] = run150_pnge()
% Development data only. Tests use explicit expected labels.
demo_pnge();
root = fileparts(mfilename('fullpath'));
T = readtable(fullfile(root, 'Development_150.csv'), 'TextType', 'string', ...
    'Encoding', 'UTF-8', 'Delimiter', ',');
assert(height(T) == 150 && numel(unique(T.ID)) == 150, 'Expected 150 unique records.');

[R, H] = addPNGE(T);
assert(~isempty(H), 'No matches. Check the CSV import.');
assert(isequal(H.ID, T.ID(H.DocIndex)));

for k = 2:height(H)
    if H.DocIndex(k) == H.DocIndex(k-1)
        assert(H.Start(k) > H.Finish(k-1), 'Overlapping matches.');
    end
end

U = unique(H(:, {'ID', 'Label', 'Canonical'}), 'rows');
F = countDocs(U, {'Label', 'Canonical'});

G = U(U.Label == "H2_BLEND_RATIO", {'ID', 'Canonical'});
M = U(U.Label == "GAS_IMPURITY", {'ID', 'Canonical'});
G.Properties.VariableNames{2} = 'H2_Blend';
M.Properties.VariableNames{2} = 'Impurity';
P = innerjoin(G, M, 'Keys', 'ID');
C = countDocs(P, {'H2_Blend', 'Impurity'});

out = fullfile(root, 'Results_PNGE');
if ~isfolder(out), mkdir(out); end
writetable(R(:, [1 end-2:end]), fullfile(out, 'Articles_PNGE.csv'), 'Encoding', 'UTF-8');
writetable(H, fullfile(out, 'Matches_PNGE.csv'), 'Encoding', 'UTF-8');
writetable(F, fullfile(out, 'Term_Frequency_PNGE.csv'), 'Encoding', 'UTF-8');
writetable(C, fullfile(out, 'Co_Occurrence_PNGE.csv'), 'Encoding', 'UTF-8');
disp(out);
end

function S = countDocs(A, keys)
if isempty(A)
    S = A(:, keys); S.Documents = zeros(0,1); S.IDs = strings(0,1);
    return
end
[g, S] = findgroups(A(:, keys));
S.Documents = accumarray(g, 1);
S.IDs = strings(height(S), 1);
for k = 1:height(S)
    S.IDs(k) = strjoin(string(A.ID(g==k)), "; ");
end
S = sortrows(S, 'Documents', 'descend');
end

