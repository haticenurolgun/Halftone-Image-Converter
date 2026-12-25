function halftone_gui()

    % EE409 - Error Diffusion Halftone GUI
    state.gray = [];

    state.out = [];

    fig = uifigure('Name', 'EE409 - Error Diffusion Halftone Converter', ...
        'Position', [100, 100, 1100, 620]);

    p = uipanel(fig, 'Title', 'Controls', 'Position', [20, 20, 290, 580]);


    uibutton(p, 'Text', 'Load Image', 'Position', [20, 510, 250, 36], ...
        'ButtonPushedFcn', @(~, ~) onLoad());



    lblFile = uilabel(p, 'Text', 'No image loaded', ...
        'Position', [20, 474, 250, 26], 'WordWrap', 'on');



    lblThresh = uilabel(p, 'Text', 'Threshold (T): 128', ...
        'Position', [20, 424, 250, 22]);
    
    sldThresh = uislider(p, 'Limits', [0, 255], 'Value', 128, ...
        'Position', [20, 409, 250, 3], ...
        'ValueChangingFcn', @(~, e) set(lblThresh, 'Text', sprintf('Threshold (T): %d', round(e.Value))), ...
        'ValueChangedFcn', @(~, e) set(lblThresh, 'Text', sprintf('Threshold (T): %d', round(e.Value))));


    cbSerp = uicheckbox(p, 'Text', 'Serpentine Scan', 'Value', true, ...
        'Position', [20, 342, 250, 24]);

    uibutton(p, 'Text', 'Run Error Diffusion', 'Position', [20, 282, 250, 40], ...
        'ButtonPushedFcn', @(~, ~) onRun());


    uibutton(p, 'Text', 'Save Output', 'Position', [20, 228, 250, 36], ...
        'ButtonPushedFcn', @(~, ~) onSave());


    lblInfo = uilabel(p, 'Text', {'Mean Gray In: - | Out: -', 'MSE: - | PSNR: - dB', 'Time: -'}, ...
        'Position', [20, 55, 250, 110], 'WordWrap', 'on');



    axIn = uiaxes(fig, 'Position', [335, 60, 360, 510]);

    title(axIn, 'Grayscale Input', 'Interpreter', 'none'); axis(axIn, 'off');

    axOut = uiaxes(fig, 'Position', [715, 60, 360, 510]);

    title(axOut, 'Error Diffusion Output', 'Interpreter', 'none'); axis(axOut, 'off');


    function onLoad()
        [f, d] = uigetfile({'*.png;*.jpg;*.jpeg;*.bmp;*.tif;*.tiff', 'Image Files'}, 'Select an Image');
            %dosya seçme penceresi açar.

        if isequal(f, 0), return; end
     %Dosya seçme penceresi iptal edilirse MATLAB, f değişkenine 0 atar.
        
     img = imread(fullfile(d, f));
     
%Klasör yolunu ve dosya adını birleştirir.
% Görüntü dosyasını okur ve piksel değerlerinden oluşan matrisi döndürür.

        if size(img, 3) == 3    
            %görüntünün kanal sayısına bakıyoruz. Üç kanallıysa
            % RGB olarak kabul ediyoruz ve veri tipini double yapıyoruz.

            c = double(img);

            state.gray = 0.299*c(:,:,1) + 0.587*c(:,:,2) + 0.114*c(:,:,3);

%Grayscale dönüşümü
        else
            state.gray = double(img);


        end

%Yeni görüntü yüklendiğinde önceki görüntünün halftone sonucunu siliyoruz.
        state.out = [];


        lblFile.Text = sprintf('File: %s', f);

       %Görüntünün ekranda gösterilmesi

        imshow(uint8(state.gray), 'Parent', axIn);

        title(axIn, 'Grayscale Input', 'Interpreter', 'none');

        cla(axOut); title(axOut, 'Error Diffusion Output', 'Interpreter', 'none');
%belirtilen görüntü alanındaki eski içeriği temizler.


        lblInfo.Text = {sprintf('Mean Gray In: %.2f | Out: -', mean(state.gray(:))), ...
            'MSE: - | PSNR: - dB', 'Time: -'};
   
    end



    function onRun()


        if isempty(state.gray)  %henüz görüntü yüklenmediyse bu koşul doğru olur.


            uialert(fig, 'Please load an image first.', 'No Image'); return;

        end


        T = round(sldThresh.Value);
        
        serp = logical(cbSerp.Value);  %Kullanıcının belirlediği threshold ve tarama yöntemini okuruz.

        tic;

        out = runErrorDiffusion(state.gray, T, serp);  

        %Fonksiyon dönüştürülmüş görüntüyü geri döndürür ve 
        % biz onu out değişkenine kaydederiz.

        dt = toc;

        state.out = out;

        %Çıktıyı ana fonksiyonun erişebildiği yapı içerisinde saklarız. 
        % Böylece onSave() fonksiyonu da bu görüntüyü kullanabilir.

        imshow(out, 'Parent', axOut);

        title(axOut, sprintf('Error Diffusion (T=%d, Serp=%d)', T, serp), 'Interpreter', 'none');

        mseVal = mean((state.gray(:) - double(out(:))).^2);

        psnrVal = 10 * log10((255^2) / max(mseVal, eps));

        lblInfo.Text = { ...
            sprintf('Mean Gray In: %.2f | Out: %.2f', mean(state.gray(:)), mean(double(out(:)))), ...
            sprintf('MSE: %.1f | PSNR: %.2f dB', mseVal, psnrVal), ...
            sprintf('Time: %.4f s', dt)};
  
    end



    function onSave()  %Görüntünün kaydedilmesi


        if isempty(state.out)
         
            uialert(fig, 'Please run Error Diffusion conversion first.', 'No Output'); return;
        
        end
        
        [f, d] = uiputfile({'*.png', 'PNG Image (*.png)'; '*.jpg', 'JPEG Image (*.jpg)'}, ...
            'Save Halftone Output', 'error_diffusion_out.png');
        
        if ~isequal(f, 0), imwrite(state.out, fullfile(d, f)); end

        %Kullanıcı iptal etmedi mi? İptal etmediyse:imwrite() görüntü matrisini bir dosyaya kaydeder.
    
    end

end


function out = runErrorDiffusion(gray, T, serp) 

%gray, T, serp burada fonksiyonun girdi parametreleridir. 
% Fonksiyonun çalışması tamamlandığında out değişkeni geri döndürülür.


    w = double(gray);  %w, üzerinde hata dağıtımı yapacağımız çalışma matrisidir.

%Neden doğrudan gray üzerinde işlem yapmıyoruz?

%Orijinal görüntüyü referans olarak koruyup işlemleri ayrı bir matris üzerinde yapmak istiyoruz.

    [h, cols] = size(w);

    out = uint8(zeros(h, cols));

    kernel = [0 1 7/16; 1 -1 3/16; 1 0 5/16; 1 1 1/16];

    %Birinci sütun satır değişimini, ikinci sütun sütun değişimini,
%üçüncü sütun hata dağıtım katsayısını gösteriyor.

    for y = 1:h

        if serp && mod(y, 2) == 0  %Burada iki koşul var:
%1. serp: Serpentine Scan açık mı?
%2. mod(y,2)==0: Satır numarası çift mi?


            xs = cols:-1:1; dir = -1; %sütunlar sağdan sola taranır.

        else
            xs = 1:cols; dir = 1;


        end


        for x = xs   %Belirlenen tarama yönüne göre bütün sütunları gezer.

            oldV = w(y, x);  %Pikselin güncel değerini oku

            
           newV = 255 * (oldV >= T); %Siyah veya beyaza dönüştür
           
           out(y, x) = uint8(newV);  %Çıkış matrisine yaz
           
           err = oldV - newV; 
           
           
           for k = 1:4  %ı hesaplanan hatanın dört komşu piksele dağıtıldığı
               
               ny = y + kernel(k, 1);   %Komşunun satır numarası.

                nx = x + kernel(k, 2) * dir;  %sütun

                if ny >= 1 && ny <= h && nx >= 1 && nx <= cols

                    w(ny, nx) = w(ny, nx) + err * kernel(k, 3);  %Komşulara hatayı dağıt
                    
                end
            end
        end
    end
end
