-- Cantidades positivas y montos no negativos; cero es valido.
select 'Silver' as capa, id_devolucion, cantidad, cast(null as number(14,2)) as monto_estimado
from {{ ref('stg_devoluciones') }}
where cantidad is null or cantidad <= 0
union all
select 'Gold', id_devolucion, cantidad, monto_estimado
from {{ ref('fact_devoluciones') }}
where cantidad is null or cantidad <= 0 or monto_estimado is null or monto_estimado < 0
