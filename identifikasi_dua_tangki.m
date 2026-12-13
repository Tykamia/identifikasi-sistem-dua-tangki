function hasil = identifikasi_dua_tangki(folderHasil)
%IDENTIFIKASI_DUA_TANGKI Replikasi perbandingan ARX dan NARX MathWorks.
% Jalankan: hasil = identifikasi_dua_tangki;
% Memerlukan System Identification Toolbox dan dataset twotankdata.mat.

if nargin == 0
    folderHasil = fullfile(pwd, 'hasil');
end
fileData = which('twotankdata.mat');
assert(~isempty(fileData), ...
    'twotankdata.mat tidak ditemukan. Periksa instalasi System Identification Toolbox.');
data = load(fileData, 'u', 'y');
u = data.u(:);
y = data.y(:);
Ts = 0.2;
assert(numel(u) == 3000 && numel(y) == 3000 ...
    && all(isfinite(u)) && all(isfinite(y)), 'Data dua tangki tidak sesuai.');
if ~isfolder(folderHasil)
    mkdir(folderHasil);
end
z = iddata(y, u, Ts, 'Name', 'Two tank system');
z.InputUnit = {'V'};
z.OutputUnit = {'m'};
z.TimeUnit = 's';
blok = {z(1:1000), z(1001:2000), z(2001:3000)};
namaBlok = {'Estimasi'; 'Validasi_1'; 'Validasi_2'};
orde = [5 1 3];

% Orde ditetapkan mengikuti konfigurasi studi rujukan.
mlin = arx(blok{1}, orde);
mw2 = nlarx(blok{1}, orde, idWaveletNetwork(8));
kuadrat = polynomialRegressor({'y1','u1'}, {1:2, 0:3}, 2);
seedMw3 = mw2;
seedMw3.Regressors = [mw2.Regressors; kuadrat];
mw3 = nlarx(blok{1}, seedMw3);
model = {mlin, mw2, mw3};
namaModel = {'ARX', 'NARX_W8', 'NARX_W8_Kuadrat'};

fit = zeros(3, 3);
rmse = zeros(3, 3);
for i = 1:numel(blok)
    acuan = blok{i}.OutputData;
    indeks = (i - 1) * 1000 + (1:1000)';
    waktu = (indeks - 1) * Ts;
    respons = zeros(numel(acuan), numel(model));
    for j = 1:numel(model)
        % Inf: simulasi. Kondisi awal mengikuti opsi bawaan compare.
        [simulasi, fit(i,j)] = compare(blok{i}, model{j}, Inf);
        respons(:,j) = simulasi.OutputData;
        rmse(i,j) = sqrt(mean((acuan - respons(:,j)).^2));
    end
    seri = array2table([waktu, u(indeks), acuan, respons], ...
        'VariableNames', [{'Waktu_s','Tegangan_V','Level_m'}, namaModel]);
    writetable(seri, fullfile(folderHasil, ['respons_' namaBlok{i} '.csv']));

    fig = figure('Visible','off','Name',namaBlok{i},'Color','w');
    plot(waktu, [acuan respons], 'LineWidth', 1.1);
    grid on
    xlabel('Waktu (s)');
    ylabel('Level tangki bawah (m)');
    title(strrep(namaBlok{i}, '_', ' '));
    legend([{'Data acuan'}, strrep(namaModel,'_',' ')], 'Location','best');
    exportgraphics(fig, fullfile(folderHasil, ['respons_' namaBlok{i} '.png']), ...
        'Resolution',160);
    close(fig);
end

fitRujukan = [54.7 80.6 85.6; 50.0 79.0 83.1; 65.6 89.7 59.1];
hasil = table(namaBlok, fit(:,1), fit(:,2), fit(:,3), ...
    fit(:,2)-fit(:,1), fit(:,3)-fit(:,1), rmse(:,1), rmse(:,2), rmse(:,3), ...
    'VariableNames', {'Blok', 'Fit_ARX_pct', 'Fit_NARX_W8_pct', ...
    'Fit_NARX_W8_Kuadrat_pct', 'Delta_W8_pp', 'Delta_Kuadrat_pp', ...
    'RMSE_ARX_m', 'RMSE_NARX_W8_m', 'RMSE_NARX_W8_Kuadrat_m'});
disp(hasil);
writetable(hasil, fullfile(folderHasil, 'metrik_replikasi.csv'));
writetable(array2table([fit fitRujukan fit-fitRujukan], ...
    'VariableNames', {'Run_ARX','Run_W8','Run_Kuadrat', ...
    'Ref_ARX','Ref_W8','Ref_Kuadrat','Diff_ARX','Diff_W8','Diff_Kuadrat'}, ...
    'RowNames',namaBlok), fullfile(folderHasil,'cek_terhadap_rujukan.csv'), ...
    'WriteRowNames',true);

% Panjang A dan B dapat berbeda. Ekspor masing-masing dalam tabel terpisah.
writematrix(mlin.A(:), fullfile(folderHasil,'koefisien_ARX_A.csv'));
writematrix(mlin.B(:), fullfile(folderHasil,'koefisien_ARX_B.csv'));
writematrix(getpvec(mw2), fullfile(folderHasil,'parameter_NARX_W8.csv'));
writematrix(getpvec(mw3), fullfile(folderHasil,'parameter_NARX_W8_Kuadrat.csv'));
save(fullfile(folderHasil,'model_dua_tangki.mat'), 'mlin','mw2','mw3','orde','Ts');

fig = figure('Visible','off','Color','w');
resid(blok{2}, mlin, mw2, mw3);
savefig(fig, fullfile(folderHasil,'residu_validasi_1.fig'));
close(fig);
end
