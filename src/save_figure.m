function save_figure(figHandle, filePath)
%SAVE_FIGURE Save figures in both MATLAB and Octave.
if exist('exportgraphics', 'file') == 2
    exportgraphics(figHandle, filePath, 'Resolution', 200);
else
    print(figHandle, filePath, '-dpng', '-r200');
end
end
