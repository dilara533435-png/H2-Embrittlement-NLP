function demo_pnge()
% Synthetic examples only for unit testing PNGE NER
samples = [
    "X70 steel tested in 10% H2 at 6.3 MPa and 25 °C with CO2.";
    "Pure gaseous hydrogen at 81 bar with 1000 vppm O2 inhibitor.";
    "No gas impurity or pressure here, just eco and co-worker."
];
hits = pngeNER(samples);
assert(any(hits.Label == "H2_BLEND_RATIO"));
assert(any(hits.Label == "OPERATING_COND"));
assert(any(hits.Label == "GAS_IMPURITY" & hits.Canonical == "CO2"));
assert(~any(hits.Mention == "co")); % 'co' in 'co-worker' or 'eco' must not match CO
assert(all(hits.Start >= 1 & hits.Finish >= hits.Start));
disp(hits);
disp('MATLAB PNGE demo checks passed.');
end

