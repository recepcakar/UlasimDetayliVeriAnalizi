select distinct transaction_type_desc from Ulasim_Yeni


--en çok kullanýlma saati
select top 3 transition_hour as 'en çok kullanýlma saati'  from (select Count(transition_hour) as 'Sayi',transition_hour from Ulasim_Yeni 
group by transition_hour) as t
order by t.Sayi desc 

--en az kullanýlma saati


--select distinct transport_type_id  from Ulasim -- 3 farklký ulaþým aracý var 


select distinct road_type as'Yol tipleri 'from Ulasim_Yeni   -- otoyol deniz raylý

-- en çok iþlem yapan ilçe
select top 5 t.town as'en çok iþlem yapan ilçe' from (select count(town)as 'Sayi',town from Ulasim_Yeni
group by town) as t 
order by t.Sayi desc

--en az iþlem gören ilçe

select top 5 t.town as'en az iþlem yapan ilçe' from (select count(town)as 'Sayi',town from Ulasim_Yeni
group by town) as t 
order by t.Sayi asc




select * from Ulasim_yeni where town is NULL

--YENÝ TABLO EKLE
--SELECT *
--INTO Ulasim_Yeni
--FROM Ulasim
--WHERE town IS NOT NULL;


select top 10 * from Ulasim_Yeni

--en az tam bilet kullanan deniz seferi 
select top 3 count(line_name)'en az tam bilet kullanan deniz seferi, sayýsý',line_name,road_type from Ulasim_Yeni where product_kind = 'TAM' and road_type='DENZ'
group by line_name,road_type
order by count(line_name) asc

--en çok tam bilet kullanan deniz seferi 
select top 3 count(line_name)'en çok tam bilet kullanan deniz seferi ,sayýsý',line_name,road_type from Ulasim_Yeni where product_kind = 'TAM' and road_type='DENZ'
group by line_name,road_type
order by count(line_name) desc

--en az tam bilet kullanan deniz seferi 
select top 3 count(line_name)'en az tam bilet kullanan otoyol seferi ,sayýsý',line_name,road_type from Ulasim_Yeni where product_kind = 'TAM' and road_type='OTOYOL'
group by line_name,road_type
order by count(line_name) asc

--EN AZ TAM BÝLET BASAN OTOYOL SEFER
SELECT TOP 3 SUM(number_of_passage)'Aylýk EN AZ Tam OTOYOL Yolcu Sayýsý',line_name,road_type from Ulasim_Yeni 
where  road_type='OTOYOL' and product_kind ='TAM'
group by line_name,road_type 
order by SUM(number_of_passage) asc

--EN ÇOK TAM BÝLET BASAN OTOYOL SEFER
SELECT TOP 3 SUM(number_of_passage)'Aylýk Tam OTOYOL Yolcu Sayýsý',line_name,road_type from Ulasim_Yeni 
where  road_type='OTOYOL' and product_kind ='TAM'
group by line_name,road_type 
order by SUM(number_of_passage) DESC

SELECT TOP 3 SUM(number_of_passage)'Aylýk en çok Tam Deniz Yolcu Sayýsý',line_name,road_type from Ulasim_Yeni 
where  road_type='DENZ' and product_kind ='TAM'
group by line_name,road_type 
order by SUM(number_of_passage) DESC


SELECT TOP 3 SUM(number_of_passage)'Aylýk en az Tam deniz Yolcu Sayýsý',line_name,road_type from Ulasim_Yeni 
where  road_type='DENZ' and product_kind ='TAM'
group by line_name,road_type 
order by SUM(number_of_passage) ASC

SELECT TOP 3 SUM(number_of_passage)'Aylýk en az Tam RAYLI Yolcu Sayýsý',line_name,road_type from Ulasim_Yeni 
where  road_type='RAYLI' and product_kind ='TAM'
group by line_name,road_type 
order by SUM(number_of_passage) ASC

SELECT TOP 3 SUM(number_of_passage)'Aylýk en ÇOK Tam RAYLI Yolcu Sayýsý',line_name,road_type from Ulasim_Yeni 
where  road_type='RAYLI' and product_kind ='TAM'
group by line_name,road_type 
order by SUM(number_of_passage) DESC




select top 1 * from Ulasim_Yeni

SELECT TOP 3 SUM(number_of_passage)'Aylýk en az Tam Yolcu Sayýsý',line_name,road_type from Ulasim_Yeni 
group by line_name,road_type 
order by SUM(number_of_passage) ASC

SELECT TOP 3 SUM(number_of_passage)'Aylýk en ÇOK Tam  Yolcu Sayýsý',line_name,road_type from Ulasim_Yeni 
group by line_name,road_type 
order by SUM(number_of_passage) DESC



--SELECT *
--INTO tbl_Nufus
--FROM Projem.dbo.nufus_toplam

--30 aðustos zafer bayramýnda nüfusundan çok iþlem yapan ilçeler
select Ilce,Toplam,town,sum(number_of_passage)as 'Toplam kullanýlma' from tbl_Nufus  n
inner join Ulasim_Yeni u
on u.town=n.Ilce 
where u.transition_date='2024-08-30'
group by Ilce,town ,Toplam
having sum(number_of_passage)>Toplam




--en az abonman kullananlar
select sum(number_of_passage),town from Ulasim_Yeni 
where transaction_type_desc like '%Abonman%'
group by town
order by sum(number_of_passage) asc

--en fazla abonman kullanýlan ilçe
select top 1 sum(number_of_passenger),town from Ulasim_Yeni 
where transaction_type_desc like '%Abonman%'
group by town
order by sum(number_of_passenger) desc

----en fazla abonman kullanýlan ilçe deniz aracýnda
select top 3 sum(number_of_passenger),town from Ulasim_Yeni 
where transaction_type_desc like '%Abonman%' and road_type='DENZ'
group by town
order by sum(number_of_passenger) DESC

----en AZ abonman kullanýlan ilçe deniz aracýnda
select top 3 sum(number_of_passenger),town from Ulasim_Yeni 
where transaction_type_desc like '%Abonman%' and road_type='DENZ'
group by town
order by sum(number_of_passenger) ASC


select * from Ulasim_Yeni

--en çok ismi geçen hatlar
select top 3 line_name,count(line_name) from Ulasim_Yeni
group by line_name
order by count(line_name) desc
--en az ismi geçen hatlar
select line_name,count(line_name) from Ulasim_Yeni
group by line_name
order by count(line_name) asc


--ÝLÇE NÜFUSUNDAN AZ VE ÇOK ÝÞLEM MGÖREN ÞEHÝRLERÝN SORGUSU
select Toplam,town,sum(number_of_passage)as 'Toplam kullanýlma' from tbl_Nufus  n
inner join Ulasim_Yeni u
on u.town=n.Ilce 
group by town ,Toplam
having sum(number_of_passage)<Toplam

select Toplam,town,sum(number_of_passage)as 'Toplam kullanýlma' from tbl_Nufus  n
inner join Ulasim_Yeni u
on u.town=n.Ilce 
group by town ,Toplam
having sum(number_of_passage)>Toplam