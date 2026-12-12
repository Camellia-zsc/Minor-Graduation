function r = communication_experiments(c)
r.exp7 = waveform_demo(c);
r.exp8 = awgn_sweep(c);
r.exp9 = link_sweep(c);
end

function a = waveform_demo(c)
rng(c.rng_seed+70000);
c.M=1; c.N=1; c.U=1; c.V=0; c.sigma_u2=10^(-16/10);
f=ofdm_frame(c);
b=struct('Fcomm',1,'Fsens',zeros(1,1,0));
taps=zeros(max(c.tap_delays)+1,1);
taps(c.tap_delays+1)=complex_noise(numel(c.tap_db),1).*10.^(c.tap_db(:)/20);
taps=taps/norm(taps);
d=receive_link(c,f,1,b,taps);
fs=c.K*c.df;
freq=((-floor(c.K/2)):(ceil(c.K/2)-1))'*c.df/1e6;
wave=reshape(f.time,c.K+c.cp,c.L);
psd=fftshift(mean(abs(fft(wave(1:c.K,:),c.K,1)).^2,2))/c.K;
a=struct('time',wave,'taps',taps,'symbols',d,'frequency_MHz',freq,'psd',psd);
writetable(table(freq,psd,fftshift(abs(d.freq).^2),'VariableNames', ...
    {'freq_MHz','tx_power','channel_power'}),fullfile(c.outdir,'exp07.csv'));
fig=figure('Position',[30 30 1150 670]);
tiledlayout(2,2,'TileSpacing','compact');
nexttile; plot((0:size(wave,1)-1)/fs*1e6,real(wave(:,1)));
xline(c.cp/fs*1e6,'--','CP'); grid on; xlabel('时间 (μs)'); ylabel('实部'); title('含循环前缀的首个 OFDM 符号');
nexttile; plot(freq,10*log10([psd fftshift(abs(d.freq).^2)]),'LineWidth',1.2);
grid on; xlabel('基带频率 (MHz)'); ylabel('功率 (dB)'); legend('发射谱','五径信道增益','Location','best');
title('占用频带与频率选择性');
for j=1:2
    z=d.tx; if j==2, z=d.rx; end
    nexttile; plot(real(z),imag(z),'.','MarkerSize',5);
    axis equal; axis([-1.6 1.6 -1.6 1.6]); grid on; xlabel('I'); ylabel('Q');
    if j==1, title('发射 QPSK 星座'); else, title(sprintf('均衡后星座，BER = %.3g',d.ber)); end
end
export_panel(fig,c.figdir,'exp07_waveform'); close(fig);
end

function a = awgn_sweep(c)
c.M=1; c.N=1; c.U=1; c.V=0;
b=struct('Fcomm',1,'Fsens',zeros(1,1,0));
x=c.snr_db(:); errors=zeros(size(x)); bits=errors; frames=errors;
raw=cell(size(x));
for j=1:numel(x)
    rng(c.rng_seed+80000);
    c.sigma_u2=0.5*10^(-x(j)/10);
    while (errors(j)<c.min_errors || frames(j)<20) && bits(j)+2<=c.max_bits
        f=ofdm_frame(c);
        d=receive_link(c,f,1,b,1,c.max_bits-bits(j));
        bits(j)=bits(j)+d.bits; errors(j)=errors(j)+d.errors;
        frames(j)=frames(j)+1; raw{j}(frames(j),:)=[d.bits d.errors];
    end
end
[ber,lo,hi]=ber_ci(errors,bits);
theory=0.5*erfc(sqrt(10.^(x/10)));
T=table(x,frames,bits,errors,ber,lo,hi,theory,'VariableNames', ...
    {'EbNo_dB','frames','bits','errors','ber','lo95','hi95','theory'});
a=struct('summary',T,'counts',{raw});
writetable(T,fullfile(c.outdir,'exp08.csv'));
fig=figure('Position',[50 50 920 505]);
xx=linspace(min(x),max(x),301);
semilogy(xx,0.5*erfc(sqrt(10.^(xx/10))),'LineWidth',1.6,'DisplayName','理论 BER'); hold on;
use=errors>0;
errorbar(x(use),ber(use),ber(use)-lo(use),hi(use)-ber(use),'o','LineWidth',1.5,'DisplayName','仿真与 95% 区间');
semilogy(x(~use),hi(~use),'v','MarkerSize',8,'LineWidth',1.5,'DisplayName','零误码的 95% 上限');
ylim([1e-8 1]); xlabel('有效比特 E_b/N_0 (dB，不计 CP)'); ylabel('BER');
grid on; legend('Location','southwest'); title('单用户 QPSK 在复高斯白噪声下的误码率');
export_panel(fig,c.figdir,'exp08_awgn'); close(fig);
end

function a = link_sweep(c)
opts=baseline_schemes();
names=string({opts.name}); x=c.snr_db(:);
raw=zeros(c.n_trials,numel(x),5,4);
for t=1:c.n_trials
    rng(c.rng_seed+90000+t);
    [H,A]=build_channel(c,deploy_topology(c));
    f=ofdm_frame(c);
    for i=1:numel(x)
        % Input reference: all transmitted power through a unit gain, without array gain.
        c.sigma_u2=c.P_ap*c.M*10^(-x(i)/10);
        for j=1:5
            b=run_scheme(c,H,A,opts(j));
            d=receive_link(c,f,H,b,[],floor(c.max_bits/c.n_trials));
            raw(t,i,j,:)=[sum(d.errors),d.bits,b.comm.min_sinr,b.comm.sum_rate];
        end
    end
end
z=reshape(raw,c.n_trials,[],4);
[ber,lo,hi]=trial_ci(z(:,:,1)./z(:,:,2));
bits=sum(z(:,:,2)); errors=sum(z(:,:,1));
[~,~,upper]=ber_ci(errors,bits); hi(errors==0)=upper(errors==0);
[sinr,sl,sh]=trial_ci(z(:,:,3)); [rate,rl,rh]=trial_ci(z(:,:,4));
T=table(repmat(x,5,1),repelem(names',numel(x)),bits',errors',ber',max(0,lo'),hi', ...
    sinr',sl',sh',rate',rl',rh','VariableNames',{'SNR_dB','scheme','bits','errors','ber', ...
    'lo95','hi95','minSINR','sinr_lo95','sinr_hi95','rate','rate_lo95','rate_hi95'});
writetable(T,fullfile(c.outdir,'exp09.csv'));
a=struct('summary',T,'raw',raw);
fig=figure('Position',[20 20 1480 475]); tiledlayout(1,3,'TileSpacing','compact');
values={ber,10*log10(sinr),rate}; labels={'BER','最差用户 SINR (dB)','和速率 (bit/s/Hz)'};
for i=1:3
    nexttile; plot(x,reshape(values{i},[],5),'-o','LineWidth',1.5,'MarkerSize',4);
    if i==1, set(gca,'YScale','log'); legend(names,'Location','southwest'); end
    xlabel('总发射功率 / 噪声功率 (dB)'); ylabel(labels{i}); grid on; title(labels{i});
end
export_panel(fig,c.figdir,'exp09_link'); close(fig);
end
