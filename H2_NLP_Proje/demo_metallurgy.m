function demo_metallurgy()
% Synthetic examples only
samples = ["API 5L X70 showed quasi-cleavage in the CGHAZ.";
           "X-65 weld metal showed no ductility loss.";
           "L360MH contained M/A islands, MnS and Al₂O₃.";
           "We need help. X700 and fracture toughness were mentioned.";
           "X52 and X80 were compared. Only X80 showed fish-eyes."];
hits = metallurgyNER(samples);
assert(isequal(hits.Canonical, ["X70";"quasi-cleavage"; ...
    "coarse-grained heat-affected zone";"X65";"weld metal"; ...
    "ductility loss";"L360MH";"martensite-austenite constituent"; ...
    "MnS";"Al2O3";"X52";"X80";"X80";"fish-eye"]));
disp(hits)
assert(isempty(metallurgyNER(["";"X700 help"])))
T = table([2;9],["X52QS";"X52M"],["HELP";"GBF"],'VariableNames',{'ID','Title','Abstract'});
[R,H] = addMetallurgy(T);
assert(isequal(R.Nehir_STEEL_GRADE,["X52QS";"X52M"]));
assert(isequal(H.ID,[2;2;9;9]));
assert(R.Nehir_MICROSTRUCTURE(2)=="grain boundary ferrite");
assert(all(hits.Start >= 1 & hits.Finish >= hits.Start));
for k = 1:height(hits)
    t = char(samples(hits.DocIndex(k)));
    assert(strcmp(t(hits.Start(k):hits.Finish(k)),hits.Mention(k)));
end
disp('MATLAB demo checks passed.');
end

