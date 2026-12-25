function [R,H,F,C] = run150_metallurgy()
% Development data only. Tests use explicit expected labels.
demo_metallurgy();
root = fileparts(mfilename('fullpath'));
T = readtable(fullfile(root,'Development_150.csv'),'TextType','string',...
    'Encoding','UTF-8','Delimiter',',');
assert(height(T)==150 && numel(unique(T.ID))==150,'Expected 150 unique records.');
[R,H] = addMetallurgy(T);
assert(~isempty(H),'No matches. Check the CSV import.');
assert(isequal(H.ID,T.ID(H.DocIndex)));
for k = 2:height(H)
    if H.DocIndex(k)==H.DocIndex(k-1)
        assert(H.Start(k)>H.Finish(k-1),'Overlapping matches.');
    end
end
% Deduplicate terms per document before counting documents or pairing.
U = unique(H(:,{'ID','Label','Canonical'}),'rows');
F = countDocs(U,{'Label','Canonical'});
G = U(U.Label=="STEEL_GRADE",{'ID','Canonical'});
M = U(U.Label=="DAMAGE_MECHANISM",{'ID','Canonical'});
G.Properties.VariableNames{2} = 'Steel';
M.Properties.VariableNames{2} = 'Damage';
P = innerjoin(G,M,'Keys','ID');
C = countDocs(P,{'Steel','Damage'});
out = fullfile(root,'Results_Metallurgy');
if ~isfolder(out), mkdir(out); end
writetable(R(:,[1 end-2:end]),fullfile(out,'Articles.csv'),'Encoding','UTF-8');
writetable(H,fullfile(out,'Matches.csv'),'Encoding','UTF-8');
writetable(F,fullfile(out,'Term_Frequency.csv'),'Encoding','UTF-8');
writetable(C,fullfile(out,'Co_Occurrence.csv'),'Encoding','UTF-8');
disp(out)
end

function S = countDocs(A,keys)
if isempty(A)
    S = A(:,keys);
    S.Documents = zeros(0,1);
    S.IDs = strings(0,1);
    return
end
[g,S] = findgroups(A(:,keys));
S.Documents = accumarray(g,1);
S.IDs = strings(height(S),1);
for k = 1:height(S)
    S.IDs(k) = strjoin(string(A.ID(g==k)), "; ");
end
S = sortrows(S,'Documents','descend');
end

