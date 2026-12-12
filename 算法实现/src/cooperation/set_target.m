function s = set_target(c,s,xy,sd)
v=xy-s.ap;
s.xy=xy;
s.range=sqrt(sum(v.^2,1));
s.angle=mod(atan2(v(2,:),v(1,:))-s.axis,2*pi);
assert(all(s.angle>0 & s.angle<pi),'Target must lie in the common front sector.');
s.trueA=steer_ula(s.angle,c.N,c.d_over_lambda).';
th=max(0,min(pi,s.angle+deg2rad(sd)*s.angle_draw(1:c.M)));
s.predAngle=th;
s.A=steer_ula(th,c.N,c.d_over_lambda).';
s.predRange=max(1,s.range+c.prior_range_sd*s.range_draw(1:c.M));
end
