# ABD PCE: Dayanıklı Tüketim Malları Öngörü Projesi

[cite_start]Bu depo, Çanakkale Onsekiz Mart Üniversitesi **Ekonometri IV: Öngörü Teknikleri** dersi kapsamında gerçekleştirilen ileri düzey zaman serisi öngörü projesini içermektedir[cite: 1, 2, 3].

## 📌 Proje Özeti
[cite_start]Projenin amacı, Amerika Birleşik Devletleri ekonomisinin önemli bir göstergesi olan Dayanıklı Tüketim Mallarına Yönelik Kişisel Tüketim Harcamaları (2010 Q1 - 2025 Q2) zaman serisinin trend, mevsimsellik ve döngüsel bileşenlerini analiz ederek gelecek 2 yıl (8 çeyrek) için etkin talep tahminleri üretmektir[cite: 4, 5, 7].

## 🛠️ Metodoloji ve Modeller
[cite_start]Çeyreklik frekanstaki veri seti **FRED (Kod: NA000346Q)** üzerinden elde edilmiştir[cite: 6, 7]. [cite_start]Serideki çarpımsal mevsimsellik ve COVID-19 pandemisi kaynaklı (2020 Q2) yapısal kırılmalar gelişmiş ayrıştırma teknikleriyle ele alınmıştır[cite: 22, 24, 25]:
* [cite_start]**STL & X11 Ayrıştırma Yöntemleri** (Trend ve mevsimsel bileşenlerin izolasyonu için)[cite: 114, 202].
* [cite_start]**Holt-Winters (Çarpımsal Üstel Düzeltme)**[cite: 264].
* [cite_start]**SARIMA(1,0,0)(0,1,1)[4] with drift**[cite: 370, 375].
* [cite_start]**Yapay Sinir Ağları (NNAR)** (Makine Öğrenmesi Yaklaşımı)[cite: 556, 559].

## 📊 Bulgular ve Model Performansı
* [cite_start]**En Başarılı Model:** Çarpımsal Holt-Winters Modeli[cite: 276, 626].
* [cite_start]**Hata Ölçütleri:** Model %1.91 MAPE, 0.37 MASE ve 12.86 RMSE değerleri ile yüksek tahmin gücü sergilemiştir[cite: 274].
* [cite_start]**İstatistiksel Geçerlilik:** Tahminlerin rasyonelliği ve koşullu etkinliği **Mincer-Zarnowitz** regresyon analizi ($R^2$: %98.4, sistematik sapma bulunmadığı kanıtlanmıştır) ve **Ljung-Box** beyaz gürültü testi (p-value: 0.8519) ile bilimsel olarak onaylanmıştır[cite: 634, 655, 659, 687, 689].

## 📂 Depo Yapısı
* [cite_start]`US-PCE-Durable-Goods-Forecasting.R` - R analiz ve modelleme kodları[cite: 112].
* [cite_start]`*.csv` - FRED'den alınan ham veri seti[cite: 6].
* [cite_start]`*.pdf` - Kapsamlı ekonometrik proje raporu ve grafik çıktıları[cite: 8, 20, 112].

[cite_start]_Yazar: Betül Sena Çin_ [cite: 19]
