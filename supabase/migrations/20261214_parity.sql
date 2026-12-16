-- AGG — migración consolidada de paridad (T1 | S13, S14, S15).
--
-- Objetivo: llevar el esquema remoto ya creado (ver `supabase/schema.sql`) a la
-- forma final que necesitan las pantallas equivalentes a la app original:
--   * categories: type, icon_key, colour (ARGB), is_default y unicidad de las
--     categorías por defecto por usuario.
--   * Siembra de las 13 categorías predefinidas (9 egresos + 4 ingresos) por
--     usuario: función SECURITY DEFINER con search_path fijado, trigger en
--     auth.users para nuevos registros y backfill para los usuarios existentes.
--   * movements: type y description.
--   * budgets y savings_goals (tablas nuevas).
--   * RLS habilitado y políticas select/insert/update/delete para `authenticated`
--     acotadas a auth.uid() en todas las tablas.
--   * Sección final de verificación (consultas comentadas, no destructivas).
--
-- Idempotencia: el script está pensado para ejecutarse una o más veces sobre las
-- tablas ya existentes sin perder ni reescribir datos. Usa `add column if not
-- exists`, `create table if not exists`, `create index if not exists`,
-- `create or replace function`, `drop trigger/policy if exists` y
-- `on conflict do nothing`. Los `drop` son sólo de triggers y políticas (metadatos),
-- nunca de columnas, tablas, filas ni datos.
--
-- Atomicidad: todo el script está envuelto en `begin; ... commit;` para aplicarse
-- de forma atómica en cualquier runner (SQL Editor, psql, etc.).
--
-- Importes: todas las columnas de dinero son numeric(12,2), nunca float/double
-- (S15): decimal exacto con 2 decimales, sin error de redondeo binario.
--
-- Este archivo se ejecutó dos veces sobre un PostgreSQL 16 descartable con la
-- sonda `supabase/tests/parity_probe.sql` (18 aserciones aprobadas) y se aplicó
-- una vez en el proyecto real de Supabase desde el SQL Editor. No contiene
-- credenciales ni conexión.

begin;

-- ---------------------------------------------------------------------------
-- 1. Categorías: columnas nuevas y unicidad de categorías por defecto
-- ---------------------------------------------------------------------------

-- Se agregan con defaults seguros para las filas existentes:
--   type       -> 'expense' (todas las categorías previas se conservan como egreso)
--   icon_key   -> 'OTHER' (icono genérico)
--   colour     -> 4287669422 = 0xFF90A4AE (gris de CategoryIcon.OTHER)
--   is_default -> false (las categorías creadas antes de la migración siguen
--                 siendo del usuario, no se marcan ni se reescriben)
alter table public.categories
  add column if not exists type text not null default 'expense',
  add column if not exists icon_key text not null default 'OTHER',
  add column if not exists colour bigint not null default 4287669422,
  add column if not exists is_default boolean not null default false;

-- Restricciones nombradas, agregadas sólo si faltan (idempotente). `colour` guarda
-- el ARGB como entero sin signo de 32 bits (0x00000000 .. 0xFFFFFFFF): el mismo
-- valor Long `colorArgb` que usa la app original (`Category.kt`).
do $$
begin
  if not exists (
    select 1
    from pg_catalog.pg_constraint
    where conname = 'categories_type_check'
      and conrelid = 'public.categories'::regclass
  ) then
    alter table public.categories
      add constraint categories_type_check
      check (type in ('income', 'expense'));
  end if;

  if not exists (
    select 1
    from pg_catalog.pg_constraint
    where conname = 'categories_colour_argb_check'
      and conrelid = 'public.categories'::regclass
  ) then
    alter table public.categories
      add constraint categories_colour_argb_check
      check (colour between 0 and 4294967295);
  end if;
end;
$$;

-- Evita categorías por defecto duplicadas por usuario: para cada usuario no puede
-- haber dos filas `is_default` con el mismo type y el mismo nombre (sin distinguir
-- mayúsculas). Es un índice único parcial, así que no restringe las categorías
-- personalizadas (is_default = false) y permite las 13 predefinidas por usuario.
-- La siembra (sección 2) usa `on conflict do nothing`, por lo que este índice
-- también actúa como garantía extra de idempotencia.
create unique index if not exists categories_default_unique
  on public.categories (user_id, type, lower(name))
  where is_default;

-- Protección de categorías en UPDATE (trigger BEFORE UPDATE, SECURITY INVOKER).
-- Reglas que no se pueden expresar con un CHECK de columna y que deben valer para
-- toda modificación de un cliente:
--   * `is_default` nunca cambia (ni false -> true ni true -> false);
--   * `type` es inmutable después de crear la categoría (cambiarlo dejaría
--     huérfanos presupuestos y movimientos que dependen del tipo);
--   * en una categoría por defecto (`is_default = true`), `name`, `icon_key` y
--     `colour` son inmutables.
-- SECURITY INVOKER a propósito: la función sólo inspecciona OLD/NEW y lanza un
-- error; no accede a tablas ni necesita privilegios elevados, así que no debe
-- ejecutarse como dueño. `set search_path = ''` evita el secuestro de objetos.
create or replace function public.guard_category_updates()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if new.is_default is distinct from old.is_default then
    raise exception 'categories.is_default is immutable' using errcode = '42501';
  end if;

  if new.type is distinct from old.type then
    raise exception 'categories.type is immutable' using errcode = '42501';
  end if;

  if old.is_default and (
    new.name is distinct from old.name
    or new.icon_key is distinct from old.icon_key
    or new.colour is distinct from old.colour
  ) then
    raise exception 'default categories name, icon_key and colour are immutable'
      using errcode = '42501';
  end if;

  return new;
end;
$$;

revoke all on function public.guard_category_updates() from public;
revoke all on function public.guard_category_updates() from anon;
revoke all on function public.guard_category_updates() from authenticated;
revoke all on function public.guard_category_updates() from service_role;

drop trigger if exists categories_guard_updates on public.categories;
create trigger categories_guard_updates
  before update on public.categories
  for each row
  execute function public.guard_category_updates();

-- ---------------------------------------------------------------------------
-- 2. Siembra de las 13 categorías por defecto por usuario
-- ---------------------------------------------------------------------------

-- Valores tomados de `../AGG/app/src/main/java/com/agg/app/data/local/DefaultCategories.kt`
-- (9 egresos + 4 ingresos). `colour` es el ARGB decimal (0xFFRRGGBB) del original.
--
-- ¿Por qué SECURITY DEFINER?
-- El trigger sobre `auth.users` y el backfill deben insertar filas en
-- `public.categories` para un usuario concreto (NEW.id o cada usuario existente).
-- Sin SECURITY DEFINER, la inserción correría con los privilegios y las políticas
-- RLS del rol que la invoca (el flujo de registro o el rol autenticado), que no
-- necesariamente puede insertar en `public.categories` para ese user_id. Con
-- SECURITY DEFINER la función se ejecuta como su dueño (el rol que la crea en el
-- SQL Editor, dueño de la tabla, que además saltea RLS por ser dueño) y puede
-- sembrar las categorías por defecto del usuario indicado.
--
-- ¿Qué puede y qué no puede hacer?
--   * Puede: insertar únicamente las 13 filas predefinidas en `public.categories`
--     para el `target_user_id` recibido, y nada más. Devuelve void (no lee ni
--     expone datos). Respeta NOT NULL, CHECK, FOREIGN KEY y el índice único.
--   * No puede: leer ni devolver filas ajenas, modificar ni borrar filas
--     existentes, escribir en otras tablas, ni saltear constraints. No recibe SQL
--     dinámico. `set search_path = ''` con todos los objetos calificados por
--     esquema evita el secuestro de objetos vía search_path (hardening).
--   * El privilegio EXECUTE se revoca a public/anon/authenticated/service_role:
--     un cliente no puede invocarla directamente (sólo se ejecuta desde el trigger
--     y desde el backfill como dueño). El dueño conserva sus privilegios
--     implícitos y el disparo del trigger no requiere EXECUTE del rol que hace el
--     registro, por lo que el camino del trigger y el backfill siguen funcionando.
create or replace function public.seed_default_categories(target_user_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if target_user_id is null then
    raise exception 'target_user_id is required';
  end if;

  insert into public.categories (user_id, name, type, icon_key, colour, is_default)
  select
    target_user_id,
    d.name,
    d.type,
    d.icon_key,
    d.colour,
    true
  from (values
    -- 9 categorías de egreso (orden original)
    ('Comida',          'expense', 'FOOD',          4294288931::bigint),
    ('Transporte',      'expense', 'TRANSPORT',     4282557941::bigint),
    ('Entretenimiento', 'expense', 'ENTERTAINMENT', 4286470082::bigint),
    ('Servicios',       'expense', 'SERVICES',      4294688813::bigint),
    ('Supermercado',    'expense', 'SHOPPING',      4294930499::bigint),
    ('Salud',           'expense', 'HEALTH',        4293874512::bigint),
    ('Educación',       'expense', 'EDUCATION',     4280723098::bigint),
    ('Hogar',           'expense', 'HOME',          4287458915::bigint),
    ('Otros gastos',    'expense', 'OTHER',         4287669422::bigint),
    -- 4 categorías de ingreso (orden original)
    ('Sueldo',          'income',  'SALARY',        4280192590::bigint),
    ('Reembolso',       'income',  'WALLET',        4280723098::bigint),
    ('Regalo',          'income',  'GIFT',          4293673082::bigint),
    ('Otros ingresos',  'income',  'OTHER',         4287669422::bigint)
  ) as d(name, type, icon_key, colour)
  where not exists (
    select 1
    from public.categories c
    where c.user_id = target_user_id
      and c.is_default
      and c.type = d.type
      and lower(c.name) = lower(d.name)
  )
  -- No es redundante: `not exists` evita duplicados secuenciales de forma
  -- idempotente, y `on conflict do nothing` absorbe además la carrera concurrente
  -- (dos triggers/backfill simultáneos que pasan ambos el `not exists` y chocan
  -- contra categories_default_unique) sin abortar el registro.
  on conflict do nothing;
end;
$$;

revoke all on function public.seed_default_categories(uuid) from public;
revoke all on function public.seed_default_categories(uuid) from anon;
revoke all on function public.seed_default_categories(uuid) from authenticated;
revoke all on function public.seed_default_categories(uuid) from service_role;

-- Función de trigger: envuelve la siembra para el usuario recién creado en
-- auth.users. También es SECURITY DEFINER con search_path fijado para que la
-- inserción en categories corra como dueño de la función.
create or replace function public.seed_default_categories_on_signup()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform public.seed_default_categories(new.id);
  return new;
end;
$$;

revoke all on function public.seed_default_categories_on_signup() from public;
revoke all on function public.seed_default_categories_on_signup() from anon;
revoke all on function public.seed_default_categories_on_signup() from authenticated;
revoke all on function public.seed_default_categories_on_signup() from service_role;

-- Trigger AFTER INSERT en auth.users: cada registro nuevo recibe sus 13 categorías.
-- `drop trigger if exists` sólo recrea el trigger (metadato), no toca datos.
drop trigger if exists on_auth_user_created_seed_categories on auth.users;
create trigger on_auth_user_created_seed_categories
  after insert on auth.users
  for each row
  execute function public.seed_default_categories_on_signup();

-- Backfill único para todos los usuarios ya existentes: recorre auth.users y llama
-- a la siembra, que inserta sólo las categorías que falten. Es idempotente: si se
-- ejecuta de nuevo no duplica nada (el `not exists` y el índice único lo impiden).
do $$
declare
  existing_user record;
begin
  for existing_user in
    select u.id from auth.users u
  loop
    perform public.seed_default_categories(existing_user.id);
  end loop;
end;
$$;

-- ---------------------------------------------------------------------------
-- 3. Movimientos: tipo y descripción opcional
-- ---------------------------------------------------------------------------

-- Filas existentes: type queda en 'expense' (default requerido por NOT NULL) y
-- description en NULL; no se modifican importes, fechas, cuentas ni categorías.
alter table public.movements
  add column if not exists type text not null default 'expense',
  add column if not exists description text null;

do $$
begin
  if not exists (
    select 1
    from pg_catalog.pg_constraint
    where conname = 'movements_type_check'
      and conrelid = 'public.movements'::regclass
  ) then
    alter table public.movements
      add constraint movements_type_check
      check (type in ('income', 'expense'));
  end if;
end;
$$;

-- ---------------------------------------------------------------------------
-- 4. Nuevas tablas: budgets y savings_goals
-- ---------------------------------------------------------------------------

-- Presupuesto mensual por usuario: uno general (category_id IS NULL) y uno por
-- categoría de egreso. `limit_amount` en numeric(12,2) > 0, nunca float.
create table if not exists public.budgets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  category_id uuid null
    references public.categories (id) on delete cascade,
  limit_amount numeric(12, 2) not null
    constraint budgets_limit_amount_positive check (limit_amount > 0)
);

-- Unicidad pedida: un presupuesto por usuario y categoría, y un único presupuesto
-- general por usuario. En SQL `unique (user_id, category_id)` no alcanza porque
-- NULL se considera distinto de NULL en un índice único; por eso se usan dos
-- índices únicos parciales:
--   * categoría concreta: (user_id, category_id) WHERE category_id IS NOT NULL
--   * presupuesto general: (user_id) WHERE category_id IS NULL
create unique index if not exists budgets_user_category_unique
  on public.budgets (user_id, category_id)
  where category_id is not null;

create unique index if not exists budgets_user_general_unique
  on public.budgets (user_id)
  where category_id is null;

create index if not exists budgets_user_id_idx
  on public.budgets (user_id);

-- Meta de ahorro: nombre no en blanco y objetivo positivo en numeric(12,2).
-- `created_at` queda con now() por defecto.
create table if not exists public.savings_goals (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  name text not null
    constraint savings_goals_name_non_blank check (btrim(name) <> ''),
  target_amount numeric(12, 2) not null
    constraint savings_goals_target_amount_positive check (target_amount > 0),
  created_at timestamptz not null default now()
);

create index if not exists savings_goals_user_id_idx
  on public.savings_goals (user_id);

-- ---------------------------------------------------------------------------
-- 5. Row Level Security y políticas para role authenticated
-- ---------------------------------------------------------------------------
--
-- RLS habilitado en las cinco tablas. Sin políticas, RLS niega todo. Cada política
-- se crea para `to authenticated` y acota las filas a `user_id = auth.uid()`: un
-- usuario autenticado sólo ve y modifica lo propio y `anon` no ve nada.
--
-- `drop policy if exists` + `create policy` sólo reemplaza políticas (metadatos);
-- es idempotente y no toca filas ni datos.

alter table public.accounts enable row level security;
alter table public.categories enable row level security;
alter table public.movements enable row level security;
alter table public.budgets enable row level security;
alter table public.savings_goals enable row level security;

-- accounts: select / insert / update / delete propias.
drop policy if exists accounts_select_own on public.accounts;
create policy accounts_select_own on public.accounts
  for select to authenticated
  using (user_id = auth.uid());

drop policy if exists accounts_insert_own on public.accounts;
create policy accounts_insert_own on public.accounts
  for insert to authenticated
  with check (user_id = auth.uid());

drop policy if exists accounts_update_own on public.accounts;
create policy accounts_update_own on public.accounts
  for update to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

drop policy if exists accounts_delete_own on public.accounts;
create policy accounts_delete_own on public.accounts
  for delete to authenticated
  using (user_id = auth.uid());

-- categories: select / insert / update / delete propias.
-- El insert no permite crear categorías por defecto (`is_default = false`): las
-- 13 predefinidas sólo las siembra la función SECURITY DEFINER de la sección 2,
-- que corre como dueño y no queda sujeta a estas políticas. Las modificaciones
-- de is_default/type y de los campos de una categoría por defecto las bloquea el
-- trigger categories_guard_updates (sección 1).
-- El borrado excluye las categorías por defecto (is_default = true), como en la
-- app original («Las categorías predefinidas no se pueden eliminar.»). El caso de
-- categoría en uso lo impide la clave foránea de movements (on delete restrict).
drop policy if exists categories_select_own on public.categories;
create policy categories_select_own on public.categories
  for select to authenticated
  using (user_id = auth.uid());

drop policy if exists categories_insert_own on public.categories;
create policy categories_insert_own on public.categories
  for insert to authenticated
  with check (user_id = auth.uid() and is_default = false);

drop policy if exists categories_update_own on public.categories;
create policy categories_update_own on public.categories
  for update to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

drop policy if exists categories_delete_own on public.categories;
create policy categories_delete_own on public.categories
  for delete to authenticated
  using (user_id = auth.uid() and not is_default);

-- movements: select / insert / update / delete propios.
-- Insert y update exigen que la cuenta y la categoría referenciadas sean del
-- mismo usuario y que el tipo de la categoría coincida con el tipo del movimiento
-- (la app original sólo acepta categorías del tipo elegido). Update y delete
-- conservan además las comprobaciones de propiedad que insert ya tenía en
-- `schema.sql`, para que un movimiento no pueda apuntar a filas ajenas al
-- editarse ni borrarse.
drop policy if exists movements_select_own on public.movements;
create policy movements_select_own on public.movements
  for select to authenticated
  using (user_id = auth.uid());

drop policy if exists movements_insert_own on public.movements;
create policy movements_insert_own on public.movements
  for insert to authenticated
  with check (
    user_id = auth.uid()
    and exists (
      select 1 from public.accounts a
      where a.id = account_id and a.user_id = auth.uid()
    )
    and exists (
      select 1 from public.categories c
      where c.id = category_id
        and c.user_id = auth.uid()
        and c.type = movements.type
    )
  );

drop policy if exists movements_update_own on public.movements;
create policy movements_update_own on public.movements
  for update to authenticated
  using (
    user_id = auth.uid()
    and exists (
      select 1 from public.accounts a
      where a.id = account_id and a.user_id = auth.uid()
    )
    and exists (
      select 1 from public.categories c
      where c.id = category_id and c.user_id = auth.uid()
    )
  )
  with check (
    user_id = auth.uid()
    and exists (
      select 1 from public.accounts a
      where a.id = account_id and a.user_id = auth.uid()
    )
    and exists (
      select 1 from public.categories c
      where c.id = category_id
        and c.user_id = auth.uid()
        and c.type = movements.type
    )
  );

drop policy if exists movements_delete_own on public.movements;
create policy movements_delete_own on public.movements
  for delete to authenticated
  using (
    user_id = auth.uid()
    and exists (
      select 1 from public.accounts a
      where a.id = account_id and a.user_id = auth.uid()
    )
    and exists (
      select 1 from public.categories c
      where c.id = category_id and c.user_id = auth.uid()
    )
  );

-- budgets: select / insert / update / delete propios.
-- La app original sólo acepta límites para categorías de egreso: las políticas
-- exigen que category_id sea NULL (presupuesto general) o una categoría del mismo
-- usuario y de type = 'expense'. Lo que queda en la app: la validación de que el
-- importe sea positivo con el mensaje exacto, el cálculo de gastado/disponible y
-- que no se cree un presupuesto para una categoría de ingreso antes de enviarlo
-- (en SQL se refuerza la propiedad y el tipo, y `limit_amount > 0` por CHECK).
-- El dueño de tabla/servicio y la función SECURITY DEFINER no quedan cubiertos por
-- estas políticas (RLS no aplica al dueño ni a roles con bypass).
drop policy if exists budgets_select_own on public.budgets;
create policy budgets_select_own on public.budgets
  for select to authenticated
  using (user_id = auth.uid());

drop policy if exists budgets_insert_own on public.budgets;
create policy budgets_insert_own on public.budgets
  for insert to authenticated
  with check (
    user_id = auth.uid()
    and (
      category_id is null
      or exists (
        select 1 from public.categories c
        where c.id = category_id
          and c.user_id = auth.uid()
          and c.type = 'expense'
      )
    )
  );

drop policy if exists budgets_update_own on public.budgets;
create policy budgets_update_own on public.budgets
  for update to authenticated
  using (user_id = auth.uid())
  with check (
    user_id = auth.uid()
    and (
      category_id is null
      or exists (
        select 1 from public.categories c
        where c.id = category_id
          and c.user_id = auth.uid()
          and c.type = 'expense'
      )
    )
  );

drop policy if exists budgets_delete_own on public.budgets;
create policy budgets_delete_own on public.budgets
  for delete to authenticated
  using (user_id = auth.uid());

-- savings_goals: select / insert / update / delete propias.
drop policy if exists savings_goals_select_own on public.savings_goals;
create policy savings_goals_select_own on public.savings_goals
  for select to authenticated
  using (user_id = auth.uid());

drop policy if exists savings_goals_insert_own on public.savings_goals;
create policy savings_goals_insert_own on public.savings_goals
  for insert to authenticated
  with check (user_id = auth.uid());

drop policy if exists savings_goals_update_own on public.savings_goals;
create policy savings_goals_update_own on public.savings_goals
  for update to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

drop policy if exists savings_goals_delete_own on public.savings_goals;
create policy savings_goals_delete_own on public.savings_goals
  for delete to authenticated
  using (user_id = auth.uid());

commit;

-- ---------------------------------------------------------------------------
-- 6. Verificación (consultas comentadas; el humano puede copiarlas y ejecutarlas
--    después de aplicar la migración. Son sólo SELECT, no destructivas.)
-- ---------------------------------------------------------------------------
--
-- 6.1 Columnas esperadas en categories y movements (y nuevas tablas).
-- select table_name, column_name, data_type, is_nullable, column_default
-- from information_schema.columns
-- where table_schema = 'public'
--   and table_name in ('categories', 'movements', 'budgets', 'savings_goals')
-- order by table_name, ordinal_position;
--
-- 6.2 13 categorías por defecto por usuario (9 egresos + 4 ingresos), sin duplicados.
-- select user_id,
--        count(*) filter (where is_default) as default_categories,
--        count(*) filter (where is_default and type = 'expense') as expense_defaults,
--        count(*) filter (where is_default and type = 'income') as income_defaults
-- from public.categories
-- group by user_id
-- order by user_id;
-- Esperado: 13 = 9 + 4 para cada usuario.
--
-- 6.3 Categorías por defecto faltantes por usuario (esperado: 0 filas).
-- with expected(name, type) as (
--   values
--     ('Comida', 'expense'), ('Transporte', 'expense'),
--     ('Entretenimiento', 'expense'), ('Servicios', 'expense'),
--     ('Supermercado', 'expense'), ('Salud', 'expense'),
--     ('Educación', 'expense'), ('Hogar', 'expense'),
--     ('Otros gastos', 'expense'), ('Sueldo', 'income'),
--     ('Reembolso', 'income'), ('Regalo', 'income'),
--     ('Otros ingresos', 'income')
-- )
-- select u.id as user_id, e.name, e.type
-- from auth.users u
-- cross join expected e
-- where not exists (
--   select 1 from public.categories c
--   where c.user_id = u.id
--     and c.is_default
--     and c.type = e.type
--     and lower(c.name) = lower(e.name)
-- )
-- order by u.id, e.type, e.name;
--
-- 6.4 Políticas existentes por tabla y operación.
-- select schemaname, tablename, policyname, cmd, roles, qual, with_check
-- from pg_policies
-- where schemaname = 'public'
--   and tablename in ('accounts', 'categories', 'movements', 'budgets', 'savings_goals')
-- order by tablename, cmd, policyname;
-- Esperado: 4 políticas por tabla (select, insert, update, delete), todas para
-- `authenticated`.
--
-- 6.5 RLS habilitado en todas las tablas.
-- select c.relname as table_name,
--        c.relrowsecurity as rls_enabled,
--        c.relforcerowsecurity as rls_forced
-- from pg_class c
-- join pg_namespace n on n.oid = c.relnamespace
-- where n.nspname = 'public'
--   and c.relname in ('accounts', 'categories', 'movements', 'budgets', 'savings_goals')
-- order by c.relname;
-- Esperado: rls_enabled = true en las cinco tablas.
--
-- 6.6 Privilegios EXECUTE de las funciones de siembra y del trigger de
--     categorías (no debe figurar PUBLIC/anon/authenticated/service_role).
-- select routine_name, grantee, privilege_type
-- from information_schema.routine_privileges
-- where routine_schema = 'public'
--   and routine_name in (
--     'seed_default_categories',
--     'seed_default_categories_on_signup',
--     'guard_category_updates'
--   )
-- order by routine_name, grantee;
--
-- 6.7 Restricciones e índices clave (unicidad de defaults, presupuestos, límites).
-- select conrelid::regclass as table_name, conname, pg_get_constraintdef(oid) as definition
-- from pg_constraint
-- where connamespace = 'public'::regnamespace
--   and conrelid in (
--     'public.categories'::regclass,
--     'public.movements'::regclass,
--     'public.budgets'::regclass,
--     'public.savings_goals'::regclass
--   )
-- order by table_name, conname;
--
-- select tablename, indexname, indexdef
-- from pg_indexes
-- where schemaname = 'public'
--   and tablename in ('categories', 'movements', 'budgets', 'savings_goals')
-- order by tablename, indexname;
