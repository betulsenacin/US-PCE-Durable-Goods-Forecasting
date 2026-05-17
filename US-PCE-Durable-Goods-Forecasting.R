install.packages("tseries")
install.packages("zoo")
install.packages("fpp2")
install.packages("seasonal")
install.packages("TTR")
install.packages("forecast")
install.packages("readxl")
install.packages("ggplot2")
library("tseries")
library("zoo")
library("fpp2")
library("seasonal")
library("TTR")
library("forecast")
library("readxl")
library("ggplot2")


library(forecast)
library(fpp2)     
library(ggplot2)  


dosya_yolu<-file.choose()
veri<-read.csv(dosya_yolu,sep=";")


names(veri)[2] <- "PCE_DEGERI"

# Çeyreklik seriyi tanımlama (Başlangıç: 2010 Q1, Frekans: 4)
PCE_Durable_ts <- ts(veri$PCE_DEGERI, start=c(2010, 1), frequency=4)

autoplot(PCE_Durable_ts) + 
  ggtitle("ABD PCE: Dayanıklı Tüketim Malları (2010 Q1 - 2025 Q2)") + 
  xlab("Yıl") + 
  ylab("Harcama (Milyar Dolar)")


library(forecast)
library(fpp2)
library(ggplot2)

# --- 1. ZAMAN SAÇILIM GRAFİĞİ (Trend ve Döngü Tespiti) ---
# Serinin zaman içindeki genel seyrini gösterir.
autoplot(PCE_Durable_ts) +
  ggtitle("Zaman Saçılım Grafiği: ABD PCE Dayanıklı Tüketim Malları Harcamaları") +
  xlab("Yıl") +
  ylab("Harcama (Milyar Dolar)")

# --- 2. MEVSİMSEL GRAFİK (Mevsimsellik Tespiti) ---
# Her yılın çeyrek değerlerini üst üste çizerek mevsimsel kalıbı netleştirir.
# Çeyrek dönemlik (frequency=4) veri için idealdir.
ggseasonplot(PCE_Durable_ts, year.labels=TRUE, year.labels.left=TRUE) +
  ylab("Harcama (Milyar Dolar)") +
  ggtitle("Mevsimsel Grafik: Dayanıklı Tüketim Malları Harcamaları")

# --- 3. MEVSİMSEL ALT SERİ GRAFİKLERİ (Mevsimselliği Detaylandırma) ---
# Her çeyreğin (mevsimin) kendi içindeki trendini gösterir.
ggsubseriesplot(PCE_Durable_ts) +
  ylab("Harcama (Milyar Dolar)") +
  ggtitle("Mevsimsel Alt Seri Grafikleri")

# --- 4. KLASİK AYRIŞTIRMA GRAFİĞİ (Tüm Bileşenleri Tek Grafikte Gösterme) ---
# Serinizde genel olarak yükselen bir trend olduğu için Çarpımsal (multiplicative) model önerilir.
# NOT: Eğer trend veya mevsimsellik gözle görülür şekilde artıyorsa, çarpımsal model daha uygun olacaktır.
PCE_Durable_ts %>%
  decompose(type="multiplicative") %>%
  autoplot() +
  ggtitle("Klasik Çarpımsal Ayrıştırma")





# Adım 1: Mevsimsel Naif Tahmin Uygulaması
# Hata ölçütleri, tahmin değerleri ve güven aralıklarını almak için
tahmin_snaive <- snaive(PCE_Durable_ts, h = 8)
print("Mevsimsel Naif Tahmin Özeti:")
print(summary(tahmin_snaive))

# Adım 2: Kalıntıların Kontrolü
# checkresiduals, Kalıntı Grafiği, ACF grafiği ve Ljung-Box testini sağlar.
print("Kalıntı Analizi (checkresiduals):")
checkresiduals(tahmin_snaive)

# Adım 3: Normallik Testi (Shapiro-Wilk)
kalintilar <- residuals(tahmin_snaive)
kalintilar <- na.omit(kalintilar)
print("Shapiro-Wilk Normallik Testi:")
shapiro.test(kalintilar)

# Tahmin grafiği (Rapor için gereklidir)
autoplot(tahmin_snaive,include=32) +
  ggtitle("Mevsimsel Naif Tahmin (snaive) Grafiği") +
  ylab("Harcama (Milyar Dolar)")






library(forecast) # seasadj() ve autoplot() fonksiyonları için
library(seasonal) # seas() (X11) fonksiyonu için
library(fpp2)     # Ek plot fonksiyonları için


# 1. Klasik Çarpımsal Ayrıştırma
ayristirma_klasik <- decompose(PCE_Durable_ts, type = "multiplicative")

# a. Trend-Döngü Değerleri
trend_degerleri <- ayristirma_klasik$trend
print("Klasik Yöntemle Çarpımsal Model Ayrıştırması - Trend Değerleri (İlk 10):")
print(head(trend_degerleri, 10))

# b. Mevsimsel İndeksler
mevsimsel_indeksler <- ayristirma_klasik$seasonal
print("Klasik Yöntemle Çarpımsal Model Ayrıştırması - Mevsimsel İndeksler:")
print(mevsimsel_indeksler)

# c. Mevsimsellikten Arındırılmış Veri ve Grafiği
mevsimsellikten_arindirilmis_veri <- seasadj(ayristirma_klasik)
autoplot(mevsimsellikten_arindirilmis_veri) +
  ggtitle("Klasik Yöntem Sonrası Mevsimsellikten Arındırılmış Veri") +
  ylab("Harcama (Milyar Dolar, Mevsimsellikten Arındırılmış)")


# 2. X11 Ayrıştırma Yöntemi (Aykırı Değer Tespiti)
ayristirma_x11 <- seas(PCE_Durable_ts, x11 = "")

# X11'in aykırı değer raporunu incelemek için
summary_x11 <- summary(ayristirma_x11)
print("X11 Ayrıştırması - Summary Output (Aykırı Değerler için):")
print(summary_x11)

# X11 ayrıştırma sonuçlarını autoplot ile görselleştir
autoplot(ayristirma_x11) +
  ggtitle("X11 Ayrıştırması: PCE Dayanıklı Tüketim Malları")



# STL Ayrıştırması (Robust ve Aykırı Değerlere Karşı Dayanıklı)
tahmin_stl_model <- stl(PCE_Durable_ts, s.window = "periodic", robust = TRUE)

# 1. method="naive" ile tahmin
tahmin_naive <- forecast(tahmin_stl_model, method="naive", h=8)
print("STL + Naive Tahmin Özeti (Hata Ölçütleri İçin):")
print(accuracy(tahmin_naive))

# 2. method="rwdrift" ile tahmin
tahmin_drift <- forecast(tahmin_stl_model, method="rwdrift", h=8)
print("STL + Drift Tahmin Özeti (Hata Ölçütleri İçin):")
print(accuracy(tahmin_drift))

# Her iki tahminin karşılaştırmalı grafiğini çizelim.
autoplot(PCE_Durable_ts) +
  autolayer(tahmin_naive, series="STL + Naive", PI=FALSE) +
  autolayer(tahmin_drift, series="STL + Drift", PI=FALSE) +
  ggtitle("STL Tahminleri Karşılaştırması: Naive vs. Drift") +
  ylab("Harcama (Milyar Dolar)") +
  guides(colour=guide_legend(title="Tahmin Yöntemi"))




# SES, trend veya mevsimsellik içermeyen veriler için tasarlanmıştır.

tahmin_ses <- ses(PCE_Durable_ts, h = 4)

# Düzeltme sabiti (alpha) ve başlangıç değerlerini görmek için summary
print("Basit Üstel Düzeltme (SES) Özeti ve Parametreleri:")
print(summary(tahmin_ses))

# Tahmin grafiği (SES'in yatay tahmin ürettiğini göstermek için)
autoplot(tahmin_ses) +
  ggtitle("Basit Üstel Düzeltme Tahmini (SES)") +
  ylab("Harcama (Milyar Dolar)")






# Holt-Winters Çarpımsal Model (Seri hem Trend hem de Çarpımsal Mevsimsellik içerdiği için)
tahmin_hw_multi <- ets(PCE_Durable_ts, model="MAM", damped=NULL)

# Hata ölçütlerini alalım
print("Holt-Winters Çarpımsal Model (MAM) Hata Ölçütleri:")
print(accuracy(tahmin_hw_multi))

# Tahminleri (h=4) alalım
tahmin_hw_forecast <- forecast(tahmin_hw_multi, h=4)
print("Holt-Winters Çarpımsal Model Tahmin Özeti:")
print(summary(tahmin_hw_forecast))

# Optimal Parametreleri alalım
print("Holt-Winters Çarpımsal Model (MAM) Parametreleri:")
print(tahmin_hw_multi$par)

# Tahmin grafiği
autoplot(tahmin_hw_forecast) +
  ggtitle("Holt-Winters Çarpımsal Tahmini") +
  ylab("Harcama (Milyar Dolar)")






# 1. Holt-Winters Çarpımsal Model Uygulaması
tahmin_hw_9 <- hw(PCE_Durable_ts, seasonal = "multiplicative", h = 8)

# 2. Gelecek 2 yıllık (8 dönem) tahmin değerlerini tablo olarak görme
print("Gelecek 2 Yıl (8 Dönem) Tahminleri:")
print(tahmin_hw_9)

# 3. Modelin başarısını ölçen "Kalıntı Analizi" (Residual Analysis)
checkresiduals(tahmin_hw_9)

# 4. Tahmin grafiğini çizdirme
autoplot(tahmin_hw_9,include=32) +
  ggtitle("Holt-Winters Çarpımsal Yöntemi: 2 Yıllık Gelecek Tahmini") +
  ylab("Harcama (Milyar Dolar)")





library(forecast)
library(ggplot2)

# 1. ACF (Otokorelasyon Fonksiyonu) Grafiği
p1 <- ggAcf(PCE_Durable_ts) + 
  ggtitle("ACF Grafiği: PCE Dayanıklı Tüketim Malları") +
  theme_minimal()

# 2. PACF (Kısmi Otokorelasyon Fonksiyonu) Grafiği
p2 <- ggPacf(PCE_Durable_ts) + 
  ggtitle("PACF Grafiği: PCE Dayanıklı Tüketim Malları") +
  theme_minimal()

# Grafiklerin yazdırılması
print(p1)
print(p2)




# 1. Otomatik ARIMA model seçimi (Mevsimsel etkileri de dikkate alır)
uygun_arima <- auto.arima(PCE_Durable_ts, stepwise = FALSE, approximation = FALSE)

# 2. Seçilen modelin detaylarını ve katsayılarını görme
print("Seçilen En Uygun ARIMA Modeli:")
summary(uygun_arima)

# 3. Seçilen modelin kalıntı analizi (Beyaz gürültü kontrolü)
checkresiduals(uygun_arima)





# 1. 2 Yıllık (8 Çeyrek) Tahminlerin Oluşturulması
tahmin_arima_2yil <- forecast(uygun_arima, h = 8)

# 2. Tahmin değerlerini ve güven aralıklarını tablo olarak görme
print("ARIMA(1,0,0)(0,1,1)[4] 2 Yıllık Tahmin Tablosu:")
print(tahmin_arima_2yil)

# 3. Tahmin Grafiği
autoplot(tahmin_arima_2yil,include=32) +
  ggtitle("ARIMA Modeli ile 2 Yıllık Gelecek Tahmini") +
  ylab("Harcama (Milyar Dolar)")




# 1. ARIMA Tahminlerini h=8 (2 yıl) için
tahmin_final <- forecast(uygun_arima, h = 8)

# 2. Tahminlerin ve Güven Aralıklarının Tablosu (Point Forecast, Lo, Hi)
print("Gelecek 2 Yıl İçin ARIMA Tahmin Değerleri ve Güven Aralıkları:")
print(tahmin_final)

# 3. Serinin, Tahminlerin ve Tahmin Aralıklarının (Shadows) Grafiği
autoplot(tahmin_final,include=40) +
  ggtitle("ARIMA(1,0,0)(0,1,1)[4] with drift: 2 Yıllık Tahmin Grafiği") +
  xlab("Zaman") +
  ylab("Harcama (Milyar Dolar)") +
  theme_minimal()





# 1. auto.arima() çıktısını tekrar alalım (Doğrulama için)
model_auto <- auto.arima(PCE_Durable_ts, stepwise = FALSE, approximation = FALSE)

# 2. Manuel olarak başka bir model deneyelim 
model_manuel <- Arima(PCE_Durable_ts, order=c(1,1,1))

# 3. İki modelin Bilgi Kriterlerini (AICc) karşılaştıralım
print("Otomatik Model AICc Değeri:")
print(model_auto$aicc)

print("Manuel Model AICc Değeri:")
print(model_manuel$aicc)

# 4. Hata oranlarını karşılaştıralım
print("Modellerin Hata Ölçütleri Karşılaştırması:")
accuracy(model_auto)
accuracy(model_manuel)



# 1. Sinir Ağları Modelinin Kurulması (nnetar fonksiyonu otomatik model seçer)
model_ann <- nnetar(PCE_Durable_ts)

# 2. Gelecek 2 yıl (h=8) için tahminlerin yapılması
tahmin_ann <- forecast(model_ann, h = 8)

# 3. Tahminlerin Grafiğinin Çizilmesi
autoplot(tahmin_ann) +
  ggtitle("Yapay Sinir Ağları (NNAR) ile 2 Yıllık Gelecek Tahmini") +
  xlab("Zaman") +
  ylab("Harcama (Milyar Dolar)") +
  theme_minimal()

# 4. Model özetini ve tahmin değerlerini görmek için
print("Yapay Sinir Ağları Model Özeti:")
print(model_ann)
print("ANN Tahmin Değerleri:")
print(tahmin_ann)
,



# 1. Her üç modelin hata istatistiklerini alalım
hata_hw    <- accuracy(tahmin_hw_9)    
hata_arima <- accuracy(uygun_arima)       
hata_ann   <- accuracy(model_ann)         


karsilastirma_tablosu <- rbind(hata_hw, hata_arima, hata_ann)
rownames(karsilastirma_tablosu) <- c("Holt-Winters", "ARIMA", "Yapay Sinir Ağları")


print("Tüm Modellerin Performans Karşılaştırması:")
print(karsilastirma_tablosu)







# 1. Gerçek değerler ile en iyi modelin (Holt-Winters) uyumlandırılmış değerlerini alalım
gercek_y <- as.numeric(PCE_Durable_ts)
tahmin_y <- as.numeric(fitted(tahmin_hw_9))

# 2. Mincer-Zarnowitz Regresyonu: Gerçek = alpha + beta * Tahmin + e
mz_regresyon <- lm(gercek_y ~ tahmin_y)

summary(mz_regresyon)

# 4. Koşullu Etkinlik: Hataların (residuals) geçmiş hatalarla ilişkisiz olması gerekir
checkresiduals(tahmin_hw_9)

