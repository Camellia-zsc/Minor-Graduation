function results = run_stage(k,mode,override)
% RUN_STAGE(1..5,'quick'|'formal') runs experiments. Stage 6 audits all outputs.
if nargin < 2, mode = 'quick'; end
if nargin < 3, override = struct(); end
validateattributes(k,{'numeric'},{'integer','scalar','>=',1,'<=',6});
mode = validatestring(mode,{'quick','formal'});
root = fileparts(mfilename('fullpath'));
addpath(fullfile(root,'src')); setup_paths();
cfg = default_params();
cfg.n_trials = 20;
if strcmp(mode,'formal'), cfg.n_trials = 500; end
cfg.mode = mode;
names = fieldnames(override);
for j=1:numel(names)
    assert(isfield(cfg,names{j}) && ~strcmp(names{j},'mode'),'Unknown configuration field.');
    cfg.(names{j}) = override.(names{j});
end
if ~isempty(names), mode = ['custom_' mode]; end
cfg.figdir = fullfile(root,'figures',mode);
cfg.outdir = fullfile(root,'results',mode);
if ~isfolder(cfg.outdir), mkdir(cfg.outdir); end
ensure_fig_dir(cfg);
old = get(groot,'defaultFigureVisible');
restore = onCleanup(@() set(groot,'defaultFigureVisible',old));
set(groot,'defaultFigureVisible','off');
orig = findall(groot,'Type','figure');
cleanup = onCleanup(@() close(setdiff(findall(groot,'Type','figure'),orig)));
assert(test_algorithms(false));
if k==6
    results = audit_experiments(cfg);
    return
end
if k>1, test_link(cfg); end
if k>=4, test_design(cfg); end
fprintf('Stage %d, %s, trials = %d\n',k,mode,cfg.n_trials);
switch k
    case 1
        [~,r.exp0] = exp0_topology(cfg);
        r.exp1 = exp1_baseline_compare(cfg);
        r.exp2 = exp2_power_split_tradeoff(cfg);
        r.exp3 = exp3_antenna_scaling(cfg);
        r.exp4 = exp4_target_separation(cfg);
        [~,r.exp5] = exp5_beampattern(cfg);
        r.exp6 = exp6_power_sweep(cfg);
        baseline_tables(cfg,r);
    case 2
        r = communication_experiments(cfg);
    case 3
        r = sensing_experiments(cfg);
    case 4
        r = cooperation_experiments(cfg);
    case 5
        r = design_experiments(cfg);
end
results = r;
results.cfg = cfg;
save(fullfile(cfg.outdir,sprintf('stage%d.mat',k)),'results','-v7');
fprintf('Stage %d complete: %s\n',k,cfg.outdir);
end
