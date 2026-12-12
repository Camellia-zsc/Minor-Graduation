function export_panel(fig, folder, name)
% Use the same scene for print and screen.
if ~isfolder(folder), mkdir(folder); end
set(fig,'Color','w','InvertHardcopy','off');
set(findall(fig,'Type','axes'),'FontName','Microsoft YaHei','FontSize',10, ...
    'Box','off','GridAlpha',0.15,'TickDir','out');
set(findall(fig,'Type','legend'),'FontName','Microsoft YaHei','Box','off');
exportgraphics(fig,fullfile(folder,[name '.png']),'Resolution',150);
exportgraphics(fig,fullfile(folder,[name '.pdf']),'ContentType','vector');
end
