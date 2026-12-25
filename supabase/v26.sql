select count(*) filter (where used_by is null) as bos_kod_sayisi from public.pro_codes;
