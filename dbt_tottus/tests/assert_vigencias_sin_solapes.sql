-- Falla si las vigencias de productos o sucursales se solapan.
with v as (
    select 'producto' as entidad, id_producto as id_entidad, valido_desde, valido_hasta
    from {{ ref('dim_producto') }}
    union all
    select 'sucursal', id_sucursal, valido_desde, valido_hasta
    from {{ ref('dim_sucursal') }}
), orden as (
    select *, lead(valido_desde) over (
        partition by entidad, id_entidad order by valido_desde
    ) as siguiente_desde
    from v
)
select * from orden
where siguiente_desde is not null and siguiente_desde < valido_hasta
