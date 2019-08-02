insert into objects (title, description, lat, lon, year_lost)
select 'Sukharev Tower', 'Baroque tower on Sretenka square, pulled down in 1934.', 55.77226, 37.63651, 1934
where not exists (select 1 from objects where title = 'Sukharev Tower');

insert into objects (title, description, lat, lon, year_lost)
select 'Kazan Cathedral', 'Cathedral on the corner of Red Square, destroyed in 1936.', 55.75654, 37.62148, 1936
where not exists (select 1 from objects where title = 'Kazan Cathedral');

insert into objects (title, description, lat, lon, year_lost)
select 'Iberian Gate', 'Gate with two towers next to Red Square, removed in 1931.', 55.75738, 37.61569, 1931
where not exists (select 1 from objects where title = 'Iberian Gate');

insert into objects (title, description, lat, lon, year_lost)
select 'Chudov Monastery', 'Old monastery inside the Kremlin, demolished in 1929.', 55.75105, 37.61783, 1929
where not exists (select 1 from objects where title = 'Chudov Monastery');

