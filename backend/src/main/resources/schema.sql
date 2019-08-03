create table if not exists objects (
    id serial primary key,
    title varchar(200) not null,
    description text not null,
    lat double precision not null,
    lon double precision not null,
    year_lost int,
    model_file varchar(200)
);

alter table objects add column if not exists likes int not null default 0;
