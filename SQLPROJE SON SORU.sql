select top 1 * from Ulasim_Yeni
select * from nufus_toplam

--nüfusu en az 10 ilçe
select top 10 Toplam_Nufus,Ilce from nufus_toplam 
order by Toplam_Nufus asc

 --Nüfusu küçük ama yolculuk sayýsý büyük olan ilçeler?
select top 10 town,SUM(number_of_passage) as'toplam yolcu' from Ulasim_Yeni  u
inner join (select top 5 Toplam_Nufus,Ilce from nufus_toplam 
where Yil=2024
order by Toplam_Nufus asc)a
on a.Ilce=u.town
group by town 




--hafta sonu mu columnu ekledim
ALTER TABLE Ulasim_Yeni
ADD IsWeekend AS 
    CASE WHEN DATEPART(WEEKDAY, transition_date) IN (1,7) THEN 1 ELSE 0 END;

--  Hafta içi ve hafta sonu ilçe bazlý kullaným karþýlaþtýrmasý
select town,sum(number_of_passage)as 'Toplam_yolcu',IsWeekend as 'hafta sonu mu' from Ulasim_Yeni
where IsWeekend=1
group by town,IsWeekend


select town,sum(number_of_passage)as 'Toplam_yolcu',IsWeekend as 'hafta sonu mu' from Ulasim_Yeni
where IsWeekend=0
group by town,IsWeekend


select N.town,Y.Toplam_yolcu_ortalama-N.Toplam_yolcu_ortalama as 'Hafta içi ortalama yolcu- hafta sonu  ortalama yolcu' from (select town,sum(number_of_passage)/5as 'Toplam_yolcu_ortalama',IsWeekend as 'hafta sonu mu' from Ulasim_Yeni
where IsWeekend=0
group by town,IsWeekend) Y
inner join (select town,sum(number_of_passage)/2 as 'Toplam_yolcu_ortalama',IsWeekend as 'hafta sonu mu' from Ulasim_Yeni
where IsWeekend=1
group by town,IsWeekend
) N
on N.town=Y.town

--KOD GÜZELLÝÐÝÝ
--SELECT 
--    town,
--    SUM(CASE WHEN IsWeekend = 0 THEN number_of_passage ELSE 0 END) 
--    - SUM(CASE WHEN IsWeekend = 1 THEN number_of_passage ELSE 0 END) 
--    AS [Hafta içi - Hafta sonu yolcu farký]
--FROM Ulasim_Yeni
--GROUP BY town;


-- Toplu taþýma kullanýmýnýn nüfus artýþýyla gelecekteki kapasiteyi öngörmek.   son 4 yýla göre nüfus artýþ oranýný alýcam.
--yüzdelik nüfus artýþýný listeledim

SELECT
    t2024.Ilce,
 
    100*(t2024.Toplam_Nufus - t2020.Toplam_Nufus)/t2020.Toplam_Nufus AS '4 senelik YuzdeArtis'
FROM nufus_toplam t2024
INNER JOIN nufus_toplam t2020
    ON t2024.Ilce = t2020.Ilce
WHERE t2024.Yil = 2024
  AND t2020.Yil = 2020
order by '4 senelik YuzdeArtis' desc



SELECT 
    town,
    NufusYuzdeArtis,
    CAST(Ulasim_Yuzde_artis AS DECIMAL(10,2)) AS Ulasim_Yuzde_artis
FROM (
    SELECT 
        t2024.Ilce,
        CAST(100.0 * (t2024.Toplam_Nufus - t2020.Toplam_Nufus) / t2020.Toplam_Nufus AS DECIMAL(10,2)) AS NufusYuzdeArtis
    FROM nufus_toplam t2024
    INNER JOIN nufus_toplam t2020 ON t2024.Ilce = t2020.Ilce
    WHERE t2024.Yil = 2024 AND t2020.Yil = 2020
) tableNufus
INNER JOIN (
    SELECT 
        Ulasim2024.town,
        CAST(100.0 * (Ulasim2024.YolcuSayi2024 - Ulasim2020.YolcuSayi2020) / Ulasim2020.YolcuSayi2020 AS DECIMAL(10,2)) AS Ulasim_Yuzde_artis
    FROM (
        SELECT SUM(number_of_passage) AS YolcuSayi2024, town 
        FROM Ulasim_Yeni 
        GROUP BY town
    ) AS Ulasim2024
    INNER JOIN (
        SELECT SUM(number_of_passage) AS YolcuSayi2020, town 
        FROM Yeni_Ulasim_2020 
        GROUP BY town
    ) AS Ulasim2020 ON Ulasim2020.town = Ulasim2024.town
) tableUlasim 
    ON tableUlasim.town = tableNufus.Ilce
ORDER BY NufusYuzdeArtis DESC;

-- Ýlçelerde yolcu akýþý ayný anda mý artýyor? Hangi ilçeler birbiriyle baðlantýlý?


select town,
sum(number_of_passage) as total_passengers,
transition_hour
from Ulasim_Yeni
where transition_hour
in
(
select top 6 transition_hour
from Ulasim_Yeni
where transition_date='2024-08-30'
group by transition_hour
order by sum(number_of_passage) desc
)
and
transition_date='2024-08-30'
group by town,transition_hour
order by total_passengers desc;

SELECT 
    town,
    transition_hour,
    SUM(number_of_passenger) AS Yolcu_Sayisi
FROM Ulasim_Yeni
WHERE road_type LIKE '%RAYLI%'   -- veya road_type='MARMARAY'
GROUP BY town, transition_hour
ORDER BY town, transition_hour;



SELECT 
    k.transition_hour,
    k.Yolcu_Sayisi AS Kadikoy_Marmaray,
    b.Yolcu_Sayisi AS Bakirkoy_Marmaray
FROM (
    SELECT transition_hour, SUM(number_of_passenger) AS Yolcu_Sayisi
    FROM Ulasim_Yeni
    WHERE town = 'Kadýköy' AND road_type LIKE '%RAYLI%' 
    GROUP BY transition_hour
) k
JOIN (
    SELECT transition_hour, SUM(number_of_passenger) AS Yolcu_Sayisi
    FROM Ulasim_Yeni
    WHERE town = 'Bakýrköy' AND road_type LIKE '%RAYLI%' 
    GROUP BY transition_hour
) b
ON k.transition_hour = b.transition_hour
ORDER BY k.transition_hour;


SELECT 
    transition_hour,
    SUM(CASE WHEN town = 'Kadýköy' THEN number_of_passenger END) AS Kadikoy_Marmaray,
    SUM(CASE WHEN town = 'Bakýrköy' THEN number_of_passenger END) AS Bakirkoy_Marmaray,
    SUM(CASE WHEN town = 'Üsküdar' THEN number_of_passenger END) AS Uskudar_Marmaray,
    SUM(CASE WHEN town = 'Maltepe' THEN number_of_passenger END) AS Maltepe_Marmaray,
    SUM(CASE WHEN town = 'Kartal' THEN number_of_passenger END) AS Kartal_Marmaray
    -- Marmaray hattýnýn geçtiði diðer ilçeleri buraya ekle
FROM Ulasim_Yeni
WHERE road_type LIKE '%RAYLI%'   -- Marmaray için filtre
GROUP BY transition_hour
ORDER BY transition_hour;




