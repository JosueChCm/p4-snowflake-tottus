-- Conciliacion por ID y canal. Bronze completo solo en prod.
with s as (
    select id_devolucion, canal from {{ ref('stg_devoluciones') }}
), g as (
    select id_devolucion, canal from {{ ref('fact_devoluciones') }}
)
{% if target.name == 'prod' %}
, b as (
    select cast(d.id_devolucion as integer) as id_devolucion,
           coalesce({{ texto('d.canal') }}, 'Tienda') as canal
    from {{ source('bronze', 'DEVOLUCIONES') }} d
    where d.id_devolucion is not null
    qualify row_number() over (
        partition by d.id_devolucion order by d.updated_at desc, d._load_ts desc
    ) = 1
)
select 'Bronze-Silver' as tramo, coalesce(b.id_devolucion,s.id_devolucion) as id_devolucion,
       b.canal as canal_origen, s.canal as canal_destino
from b full outer join s on b.id_devolucion = s.id_devolucion
where b.id_devolucion is null or s.id_devolucion is null or b.canal is distinct from s.canal
union all
{% endif %}
select 'Silver-Gold', coalesce(s.id_devolucion,g.id_devolucion), s.canal, g.canal
from s full outer join g on s.id_devolucion = g.id_devolucion
where s.id_devolucion is null or g.id_devolucion is null or s.canal is distinct from g.canal
