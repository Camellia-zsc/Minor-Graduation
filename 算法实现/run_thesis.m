function audit = run_thesis()
% Regenerate the formal data sets without modifying previous quick runs.
for stage = 1:5
    run_stage(stage,'formal');
end
audit = run_stage(6,'formal');
run_research('formal');
run_validation('formal');
end
