-- 1. Выбрать все лаборатории 1 этажа, в которых есть проектное оборудование и число мест больше 20.
SELECT *
FROM "Lab"
WHERE nom_lab >= 100 AND nom_lab < 200
  AND nal_obor = true 
  AND kolv_mest >= 20;

-- 2. Выбрать дни недели и номера пар, на которых 106 лаборатория занята.
SELECT DISTINCT den_ned, nom_par
FROM public.rasp
WHERE nom_lab = 106;

-- 3. Создать таблицу, содержащую данные 2 запроса с указанием данных из таблицы «расписание».
DROP TABLE IF EXISTS tabli_18;
SELECT r.nom_gr,
       r.nom_lab,
       r.dist,
       r.den_ned,
       r.nom_par
INTO tabli_18
FROM public.rasp r
WHERE r.nom_lab = 106;

-- 4. Добавить в созданную таблицу расписание для всех лабораторий 1 этажа.
INSERT INTO tabli_18 (nom_gr, nom_lab, dist, den_ned, nom_par)
SELECT r.nom_gr, r.nom_lab, r.dist, r.den_ned, r.nom_par
FROM public.rasp r
JOIN public."Lab" l ON r.nom_lab = l.nom_lab
WHERE l.nom_lab >= 100 AND l.nom_lab < 200
  AND NOT EXISTS (
      SELECT 1
      FROM tabli_18 t
      WHERE t.nom_gr = r.nom_gr
        AND t.nom_lab = r.nom_lab
        AND t.den_ned = r.den_ned
        AND t.nom_par = r.nom_par
  );

-- 5. В созданной таблице для всех занятий, проводимых на 5 паре, поменять местами 104 и 106 лаборатории.
UPDATE tabli_18
SET nom_lab = CASE
    WHEN nom_lab = 104 THEN 106
    WHEN nom_lab = 106 THEN 104
    ELSE nom_lab
END
WHERE nom_par = 5;

-- 6. Из созданной таблицы удалить все записи для занятий, проводимых во вторник.
DELETE FROM tabli_18
WHERE den_ned = 'Вторник';

-- 7. Посчитать количество лабораторий на каждой кафедре, оснащённых проектным оборудованием и без него.
SELECT nom_kaf,
       SUM(CASE WHEN nal_obor = true THEN 1 ELSE 0 END) AS s_oborudovaniem,
       SUM(CASE WHEN nal_obor = false THEN 1 ELSE 0 END) AS bez_oborudovaniya
FROM "Lab"
GROUP BY nom_kaf
ORDER BY nom_kaf;
