function d = run_validation(mode,action)
% A second, held-out study. Reuse identical *uncompressed* receiver noise.
if nargin<1, mode='quick'; end
if nargin<2, action='all'; end
mode=validatestring(mode,{'quick','formal'});
action=validatestring(action,{'all','simulate','report'});
root=fileparts(mfilename('fullpath'));
addpath(fullfile(root,'src')); setup_paths();
c=default_params(); c.n_trials=20;
if strcmp(mode,'formal'), c.n_trials=1000; end
out=fullfile(root,'results',mode,'validation');
figdir=fullfile(root,'figures',mode,'validation');
if ~isfolder(out), mkdir(out); end
if ~isfolder(figdir), mkdir(figdir); end
file=fullfile(out,'validation.mat');
state=rng; restore=onCleanup(@() rng(state));
test_research();
if strcmp(action,'report')
    saved=load(file,'d');
    d=saved.d;
    assert(isequaln(c,d.cfg),'Stale validation configuration.');
else
    d=validate_receiver(c);
    save(file,'d','-v7');
end
if ~strcmp(action,'simulate')
    old=get(groot,'defaultFigureVisible');
    reset=onCleanup(@()set(groot,'defaultFigureVisible',old));
    set(groot,'defaultFigureVisible','off');
    validation_report(d,out,figdir);
end
fprintf('Exp26-27 %s / %s: %s\n',mode,action,out);
end
