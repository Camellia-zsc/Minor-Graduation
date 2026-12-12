function data = run_research(mode,action)
% RUN_RESEARCH('quick'|'formal','all'|'simulate'|'report') runs Exp22-25.
if nargin<1, mode='quick'; end
if nargin<2, action='all'; end
mode=validatestring(mode,{'quick','formal'});
action=validatestring(action,{'all','simulate','report'});
root=fileparts(mfilename('fullpath'));
addpath(fullfile(root,'src')); setup_paths();
c=default_params();
c.n_trials=20;
if strcmp(mode,'formal'), c.n_trials=500; end
c.outdir=fullfile(root,'results',mode,'research');
c.figdir=fullfile(root,'figures',mode,'research');
if ~isfolder(c.outdir), mkdir(c.outdir); end
if ~isfolder(c.figdir), mkdir(c.figdir); end
file=fullfile(c.outdir,'observations.mat');
state=rng; restore=onCleanup(@() rng(state));
test_research();
if strcmp(action,'report')
    tmp=load(file,'data');
    data=tmp.data;
    assert(isequaln(data.cfg,rmfield(c,{'outdir','figdir'})),'Stale research configuration.');
else
    data=research_experiments(c);
    data.cfg=rmfield(c,{'outdir','figdir'});
    save(file,'data','-v7');
end
if ~strcmp(action,'simulate')
    old=get(groot,'defaultFigureVisible');
    reset=onCleanup(@()set(groot,'defaultFigureVisible',old));
    set(groot,'defaultFigureVisible','off');
    research_report(c,data);
end
fprintf('Exp22-25 %s / %s: %s\n',mode,action,c.outdir);
end
