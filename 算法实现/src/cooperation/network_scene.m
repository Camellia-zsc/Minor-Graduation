function s = network_scene(c,seed)
% Nested ring: any prefix of length 1/2/4/8 is an equally spaced deployment.
assert(c.V==1 && c.N>=2 && ismember(c.M,[1 2 4 8]) && c.N<=64);
rng(seed);
idx=[0 4 2 6 1 5 3 7];
az=pi/4+idx*pi/4;
master=c; master.M=8; master.N=64; master.area_radius=0.75*c.ap_radius;
topo=deploy_topology(master);
topo.ap_pos=c.ap_radius*[cos(az);sin(az)];
topo.axis_angle=az+pi/2;
H=build_channel(master,topo);
s.H=H(1:c.M,1:c.N,:);
s.ap=topo.ap_pos(:,1:c.M);
s.axis=topo.axis_angle(1:c.M);
s.users=topo.ue_pos;
s.frame=ofdm_frame(c);
s.angle_draw=randn(1,8);
s.range_draw=randn(1,8);
s.phase_draw=randn(8,1);
% Independent matched noise per site, indexed identically in each comparison.
Z=complex_noise(c.K,64,8);
s.Z=Z(:,1:c.N,1:c.M);
s=set_target(c,s,topo.target_pos,c.prior_deg);
end
