-- AGG — sonda ejecutable de la migración de paridad (T1 | S13, S14, S15).
--
-- PROPÓSITO
-- Verificar de forma reproducible la migración `supabase/migrations/20261214_parity.sql`
-- sobre un PostgreSQL DESCARTABLE (postgres:16-alpine), NUNCA contra Supabase ni
-- contra un proyecto real. No usa credenciales externas ni red salvo el contenedor
-- local. Crea un stub mínimo de lo que Supabase aporta (`auth.users`, `auth.uid()`
-- y los roles `anon`, `authenticated`, `service_role`), aplica `supabase/schema.sql`
-- y la migración DOS veces, siembra dos usuarios con datos propios y ejecuta
-- aserciones con `RAISE EXCEPTION` (psql con ON_ERROR_STOP=1 devuelve código != 0
-- ante la primera falla).
--
-- COMANDOS EXACTOS (desde la raíz del repositorio, shell POSIX)
-- ---------------------------------------------------------------------------
--   PORT=$(shuf -n 1 -i 20000-45000)
--   docker run --rm -d --name agg-parity-probe \
--     -e POSTGRES_HOST_AUTH_METHOD=trust \
--     -p 127.0.0.1:${PORT}:5432 \
--     -v "$PWD:/work:ro" \
--     postgres:16-alpine
--   until docker exec agg-parity-probe pg_isready -U postgres >/dev/null 2>&1; do
--     sleep 1
--   done
--   docker exec agg-parity-probe psql -U postgres -d postgres -v ON_ERROR_STOP=1 \
--     -v schema_sql=/work/supabase/schema.sql \
--     -v migration_sql=/work/supabase/migrations/20261214_parity.sql \
--     -f /work/supabase/tests/parity_probe.sql
--   docker stop agg-parity-probe
--
-- En Git Bash (Windows), usar el montaje con ruta Windows y un puerto libre
-- explícito (por ejemplo 28743), por ejemplo:
--   docker run --rm -d --name agg-parity-probe \
--     -e POSTGRES_HOST_AUTH_METHOD=trust \
--     -p 127.0.0.1:28743:5432 \
--     -v "$(pwd -W):/work:ro" \
--     postgres:16-alpine
-- y el mismo `docker exec ... psql` indicado arriba. `--rm` + `docker stop`
-- elimina el contenedor descartable. No se escribe ningún archivo en el repo.
--
-- Si Docker no está disponible, el archivo se verifica sólo por lectura; no se
-- declara ejecutado.

\set ON_ERROR_STOP on

-- ---------------------------------------------------------------------------
-- 0. Stub mínimo de Supabase sobre un PostgreSQL descartable
-- ---------------------------------------------------------------------------

create schema if not exists auth;

create table if not exists auth.users (
  id uuid primary key
);

create or replace function auth.uid()
returns uuid
language sql
stable
as $$
  select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid
$$;

do $$
begin
  if not exists (select 1 from pg_roles where rolname = 'anon') then
    execute 'create role anon nologin';
  end if;
  if not exists (select 1 from pg_roles where rolname = 'authenticated') then
    execute 'create role authenticated nologin';
  end if;
  if not exists (select 1 from pg_roles where rolname = 'service_role') then
    execute 'create role service_role nologin';
  end if;
end;
$$;

grant usage on schema auth to anon, authenticated, service_role;
grant usage on schema public to anon, authenticated, service_role;
grant execute on function auth.uid() to anon, authenticated, service_role;

-- Emula los privilegios por defecto que Supabase concede a los roles de API:
-- DML sobre tablas de `public` (RLS sigue filtrando) y EXECUTE sobre funciones
-- creadas en `public` (por eso la migración debe revocarlo explícitamente tam-
-- bién de service_role).
alter default privileges in schema public
  grant select, insert, update, delete on tables
  to anon, authenticated;

alter default privileges in schema public
  grant execute on functions
  to anon, authenticated, service_role;

-- ---------------------------------------------------------------------------
-- 1. Aplicar el esquema base y la migración DOS veces
-- ---------------------------------------------------------------------------

\echo '=== Applying supabase/schema.sql ==='
\i :schema_sql

\echo '=== Applying migration run 1 ==='
\i :migration_sql

\echo '=== Applying migration run 2 (idempotency) ==='
\i :migration_sql

do $$
begin
  raise notice 'PASS: migration second run succeeded';
end;
$$;

-- ---------------------------------------------------------------------------
-- 2. Sembrar usuarios y datos de prueba (como postgres, RLS se saltea por dueño)
-- ---------------------------------------------------------------------------

-- A y B son usuarios nuevos: el trigger AFTER INSERT debe sembrar sus 13
-- categorías por defecto. C prueba explícitamente el mismo camino del trigger.
insert into auth.users (id) values
  ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'),
  ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb'),
  ('cccccccc-cccc-4ccc-8ccc-cccccccccccc');

insert into public.accounts (id, user_id, name) values
  ('a0000000-0000-4000-8000-000000000001', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', 'Cuenta A'),
  ('b0000000-0000-4000-8000-000000000001', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', 'Cuenta B');

insert into public.categories (id, user_id, name, type, icon_key, colour, is_default) values
  ('a0000000-0000-4000-8000-000000000002', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
   'Personal A', 'expense', 'OTHER', 4287669422, false),
  ('b0000000-0000-4000-8000-000000000002', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',
   'Personal B', 'expense', 'OTHER', 4287669422, false);

insert into public.movements (id, user_id, account_id, category_id, amount, type, description) values
  ('a0000000-0000-4000-8000-000000000003', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
   'a0000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000002',
   10.00, 'expense', 'Mov A'),
  ('b0000000-0000-4000-8000-000000000003', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',
   'b0000000-0000-4000-8000-000000000001', 'b0000000-0000-4000-8000-000000000002',
   20.00, 'expense', 'Mov B');

insert into public.budgets (id, user_id, category_id, limit_amount) values
  ('a0000000-0000-4000-8000-000000000004', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', null, 100.00),
  ('b0000000-0000-4000-8000-000000000004', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', null, 200.00);

insert into public.savings_goals (id, user_id, name, target_amount) values
  ('a0000000-0000-4000-8000-000000000005', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', 'Meta A', 500.00),
  ('b0000000-0000-4000-8000-000000000005', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', 'Meta B', 1000.00);

-- ---------------------------------------------------------------------------
-- 3. Aserciones de siembra: 13 defaults = 9 egresos + 4 ingresos por usuario
-- ---------------------------------------------------------------------------

do $$
declare
  n integer;
begin
  select count(*) into n
  from public.categories
  where user_id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa' and is_default;
  if n <> 13 then
    raise exception 'FAIL: user A default categories expected 13, got %', n;
  end if;

  select count(*) into n
  from public.categories
  where user_id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'
    and is_default and type = 'expense';
  if n <> 9 then
    raise exception 'FAIL: user A expense defaults expected 9, got %', n;
  end if;

  select count(*) into n
  from public.categories
  where user_id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'
    and is_default and type = 'income';
  if n <> 4 then
    raise exception 'FAIL: user A income defaults expected 4, got %', n;
  end if;

  select count(*) into n
  from public.categories
  where user_id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb' and is_default;
  if n <> 13 then
    raise exception 'FAIL: user B default categories expected 13, got %', n;
  end if;

  select count(*) into n
  from public.categories
  where user_id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb'
    and is_default and type = 'expense';
  if n <> 9 then
    raise exception 'FAIL: user B expense defaults expected 9, got %', n;
  end if;

  select count(*) into n
  from public.categories
  where user_id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb'
    and is_default and type = 'income';
  if n <> 4 then
    raise exception 'FAIL: user B income defaults expected 4, got %', n;
  end if;

  select count(*) into n
  from public.categories
  where user_id = 'cccccccc-cccc-4ccc-8ccc-cccccccccccc' and is_default;
  if n <> 13 then
    raise exception 'FAIL: trigger did not seed 13 defaults for new auth.users row C, got %', n;
  end if;

  raise notice 'PASS: 13 defaults (9 expense, 4 income) per user and trigger seeding';
end;
$$;

-- ---------------------------------------------------------------------------
-- 4. Pruebas de cliente autenticado como usuario A
-- ---------------------------------------------------------------------------

reset role;
select set_config('request.jwt.claim.sub', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', false);
set role authenticated;

-- 4.1 Aislamiento de SELECT: A no ve filas de B y sí ve las propias.
do $$
declare
  n integer;
begin
  select count(*) into n from public.accounts where user_id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
  if n <> 0 then raise exception 'FAIL: A sees % B accounts', n; end if;
  select count(*) into n from public.categories where user_id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
  if n <> 0 then raise exception 'FAIL: A sees % B categories', n; end if;
  select count(*) into n from public.movements where user_id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
  if n <> 0 then raise exception 'FAIL: A sees % B movements', n; end if;
  select count(*) into n from public.budgets where user_id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
  if n <> 0 then raise exception 'FAIL: A sees % B budgets', n; end if;
  select count(*) into n from public.savings_goals where user_id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
  if n <> 0 then raise exception 'FAIL: A sees % B savings_goals', n; end if;

  select count(*) into n from public.accounts where user_id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
  if n <> 1 then raise exception 'FAIL: A expected 1 own account, got %', n; end if;
  select count(*) into n from public.categories where user_id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
  if n <> 14 then raise exception 'FAIL: A expected 14 own categories (13 defaults + 1 custom), got %', n; end if;
  select count(*) into n from public.movements where user_id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
  if n <> 1 then raise exception 'FAIL: A expected 1 own movement, got %', n; end if;
  select count(*) into n from public.budgets where user_id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
  if n <> 1 then raise exception 'FAIL: A expected 1 own budget, got %', n; end if;
  select count(*) into n from public.savings_goals where user_id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
  if n <> 1 then raise exception 'FAIL: A expected 1 own savings_goal, got %', n; end if;

  raise notice 'PASS: user A SELECT isolation across all five tables';
end;
$$;

-- 4.2 Aislamiento de UPDATE/DELETE: A no modifica ni borra filas de B.
do $$
declare
  n integer;
begin
  update public.accounts set name = 'Hacked' where id = 'b0000000-0000-4000-8000-000000000001';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: A updated % B accounts', n; end if;

  delete from public.accounts where id = 'b0000000-0000-4000-8000-000000000001';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: A deleted % B accounts', n; end if;

  update public.categories set name = 'Hacked' where id = 'b0000000-0000-4000-8000-000000000002';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: A updated % B categories', n; end if;

  delete from public.categories where id = 'b0000000-0000-4000-8000-000000000002';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: A deleted % B categories', n; end if;

  update public.movements set description = 'Hacked' where id = 'b0000000-0000-4000-8000-000000000003';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: A updated % B movements', n; end if;

  delete from public.movements where id = 'b0000000-0000-4000-8000-000000000003';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: A deleted % B movements', n; end if;

  update public.budgets set limit_amount = 999.00 where id = 'b0000000-0000-4000-8000-000000000004';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: A updated % B budgets', n; end if;

  delete from public.budgets where id = 'b0000000-0000-4000-8000-000000000004';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: A deleted % B budgets', n; end if;

  update public.savings_goals set name = 'Hacked' where id = 'b0000000-0000-4000-8000-000000000005';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: A updated % B savings_goals', n; end if;

  delete from public.savings_goals where id = 'b0000000-0000-4000-8000-000000000005';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: A deleted % B savings_goals', n; end if;

  raise notice 'PASS: user A UPDATE/DELETE isolation across all five tables';
end;
$$;

-- 4.3 Aislamiento en INSERT: A no puede crear filas de B ni referenciar filas de B.
do $$
declare
  blocked boolean;
  v_state text;
  v_msg text;
begin
  blocked := false;
  begin
    insert into public.accounts (user_id, name)
    values ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', 'Cross account');
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '42501' then
    raise exception 'FAIL: A cross-user account insert not blocked by RLS (%)', coalesce(v_msg, 'inserted');
  end if;

  blocked := false;
  begin
    insert into public.categories (user_id, name, type, icon_key, colour, is_default)
    values ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', 'Cross cat', 'expense', 'OTHER', 1, false);
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '42501' then
    raise exception 'FAIL: A cross-user category insert not blocked by RLS (%)', coalesce(v_msg, 'inserted');
  end if;

  blocked := false;
  begin
    insert into public.movements (user_id, account_id, category_id, amount, type)
    values ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',
            'b0000000-0000-4000-8000-000000000001',
            'b0000000-0000-4000-8000-000000000002',
            1.00, 'expense');
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '42501' then
    raise exception 'FAIL: A cross-user movement insert not blocked by RLS (%)', coalesce(v_msg, 'inserted');
  end if;

  -- Movimiento con dueño A pero cuenta de B.
  blocked := false;
  begin
    insert into public.movements (user_id, account_id, category_id, amount, type)
    values ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
            'b0000000-0000-4000-8000-000000000001',
            'a0000000-0000-4000-8000-000000000002',
            1.00, 'expense');
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '42501' then
    raise exception 'FAIL: A movement with B account not blocked by RLS (%)', coalesce(v_msg, 'inserted');
  end if;

  -- Movimiento con dueño A pero categoría de B.
  blocked := false;
  begin
    insert into public.movements (user_id, account_id, category_id, amount, type)
    values ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
            'a0000000-0000-4000-8000-000000000001',
            'b0000000-0000-4000-8000-000000000002',
            1.00, 'expense');
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '42501' then
    raise exception 'FAIL: A movement with B category not blocked by RLS (%)', coalesce(v_msg, 'inserted');
  end if;

  blocked := false;
  begin
    insert into public.budgets (user_id, category_id, limit_amount)
    values ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', null, 1.00);
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '42501' then
    raise exception 'FAIL: A cross-user budget insert not blocked by RLS (%)', coalesce(v_msg, 'inserted');
  end if;

  -- Presupuesto de A sobre categoría de B.
  blocked := false;
  begin
    insert into public.budgets (user_id, category_id, limit_amount)
    values ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
            'b0000000-0000-4000-8000-000000000002', 1.00);
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '42501' then
    raise exception 'FAIL: A budget on B category not blocked by RLS (%)', coalesce(v_msg, 'inserted');
  end if;

  blocked := false;
  begin
    insert into public.savings_goals (user_id, name, target_amount)
    values ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', 'Cross goal', 1.00);
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '42501' then
    raise exception 'FAIL: A cross-user savings_goal insert not blocked by RLS (%)', coalesce(v_msg, 'inserted');
  end if;

  raise notice 'PASS: user A cross-user INSERT isolation and reference checks';
end;
$$;

-- 4.4 Cliente no puede insertar categorías con is_default = true.
do $$
declare
  blocked boolean := false;
  v_state text;
  v_msg text;
begin
  begin
    insert into public.categories (user_id, name, type, icon_key, colour, is_default)
    values ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
            'Default hack', 'expense', 'OTHER', 1, true);
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '42501' then
    raise exception 'FAIL: client inserted is_default=true category (%)', coalesce(v_msg, 'inserted');
  end if;
  raise notice 'PASS: client cannot insert category with is_default=true';
end;
$$;

-- 4.5 is_default no se puede cambiar; type es inmutable para toda categoría.
do $$
declare
  blocked boolean;
  v_state text;
  v_msg text;
begin
  -- Personalizada A: false -> true.
  blocked := false;
  begin
    update public.categories set is_default = true
    where id = 'a0000000-0000-4000-8000-000000000002';
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '42501' then
    raise exception 'FAIL: client flipped is_default false->true (%)', coalesce(v_msg, 'updated');
  end if;

  -- Default: true -> false.
  blocked := false;
  begin
    update public.categories set is_default = false
    where user_id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'
      and is_default and name = 'Comida';
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '42501' then
    raise exception 'FAIL: client flipped is_default true->false (%)', coalesce(v_msg, 'updated');
  end if;

  -- Tipo inmutable en categoría personalizada.
  blocked := false;
  begin
    update public.categories set type = 'income'
    where id = 'a0000000-0000-4000-8000-000000000002';
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '42501' then
    raise exception 'FAIL: client changed type of custom category (%)', coalesce(v_msg, 'updated');
  end if;

  -- Tipo inmutable en categoría por defecto.
  blocked := false;
  begin
    update public.categories set type = 'income'
    where user_id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'
      and is_default and name = 'Comida';
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '42501' then
    raise exception 'FAIL: client changed type of default category (%)', coalesce(v_msg, 'updated');
  end if;

  raise notice 'PASS: is_default is immutable and type is immutable for every category';
end;
$$;

-- 4.6 Nombre, icon_key y colour de una categoría por defecto son inmutables.
do $$
declare
  blocked boolean;
  v_state text;
  v_msg text;
begin
  blocked := false;
  begin
    update public.categories set name = 'Renamed'
    where user_id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'
      and is_default and name = 'Comida';
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '42501' then
    raise exception 'FAIL: client renamed default category (%)', coalesce(v_msg, 'updated');
  end if;

  blocked := false;
  begin
    update public.categories set icon_key = 'HACKED'
    where user_id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'
      and is_default and name = 'Comida';
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '42501' then
    raise exception 'FAIL: client changed icon_key of default category (%)', coalesce(v_msg, 'updated');
  end if;

  blocked := false;
  begin
    update public.categories set colour = 0
    where user_id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'
      and is_default and name = 'Comida';
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '42501' then
    raise exception 'FAIL: client changed colour of default category (%)', coalesce(v_msg, 'updated');
  end if;

  raise notice 'PASS: default category name, icon_key and colour are immutable';
end;
$$;

-- 4.7 No se puede borrar una categoría por defecto.
do $$
declare
  n integer;
begin
  delete from public.categories
  where user_id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'
    and is_default and name = 'Comida';
  get diagnostics n = row_count;
  if n <> 0 then
    raise exception 'FAIL: client deleted % default categories', n;
  end if;

  select count(*) into n
  from public.categories
  where user_id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'
    and is_default and name = 'Comida';
  if n <> 1 then
    raise exception 'FAIL: default category Comida missing after delete attempt';
  end if;

  raise notice 'PASS: client cannot delete a default category';
end;
$$;

-- 4.8 Sanity: las categorías personalizadas sí se pueden crear/editar/borrar
-- (sin tocar type/is_default).
do $$
declare
  n integer;
begin
  insert into public.categories (id, user_id, name, type, icon_key, colour, is_default)
  values ('a0000000-0000-4000-8000-0000000000f1',
          'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
          'Temporal A', 'expense', 'OTHER', 4287669422, false);

  update public.categories
  set name = 'Temporal A editada', icon_key = 'FOOD', colour = 4294288931
  where id = 'a0000000-0000-4000-8000-0000000000f1';
  get diagnostics n = row_count;
  if n <> 1 then
    raise exception 'FAIL: custom category edit affected % rows', n;
  end if;

  delete from public.categories where id = 'a0000000-0000-4000-8000-0000000000f1';
  get diagnostics n = row_count;
  if n <> 1 then
    raise exception 'FAIL: custom category delete affected % rows', n;
  end if;

  raise notice 'PASS: custom categories remain creatable/editable/deletable';
end;
$$;

-- 4.9 El tipo del movimiento debe coincidir con el tipo de su categoría.
do $$
declare
  blocked boolean;
  v_state text;
  v_msg text;
  v_income_cat uuid;
  v_type text;
begin
  select id into v_income_cat
  from public.categories
  where user_id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'
    and is_default and name = 'Sueldo';
  if v_income_cat is null then
    raise exception 'FAIL: user A default income category Sueldo missing';
  end if;

  -- Insert con type=income sobre categoría de egreso -> bloqueado.
  blocked := false;
  begin
    insert into public.movements (user_id, account_id, category_id, amount, type)
    values ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
            'a0000000-0000-4000-8000-000000000001',
            'a0000000-0000-4000-8000-000000000002',
            5.00, 'income');
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '42501' then
    raise exception 'FAIL: mismatched movement insert not blocked (%)', coalesce(v_msg, 'inserted');
  end if;

  -- Update del movimiento existente a type=income con categoría de egreso -> bloqueado.
  blocked := false;
  begin
    update public.movements set type = 'income'
    where id = 'a0000000-0000-4000-8000-000000000003';
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '42501' then
    raise exception 'FAIL: mismatched movement update not blocked (%)', coalesce(v_msg, 'updated');
  end if;

  select type into v_type
  from public.movements
  where id = 'a0000000-0000-4000-8000-000000000003';
  if v_type <> 'expense' then
    raise exception 'FAIL: movement type changed despite RLS check (now %)', v_type;
  end if;

  -- Sanity: income + categoría de ingreso sí se acepta.
  insert into public.movements (user_id, account_id, category_id, amount, type)
  values ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
          'a0000000-0000-4000-8000-000000000001',
          v_income_cat, 7.00, 'income');

  raise notice 'PASS: movement type must match category type on INSERT and UPDATE';
end;
$$;

-- 4.10 Presupuestos: unicidad (general y por categoría) y rechazo de categorías
-- de ingreso.
do $$
declare
  blocked boolean;
  v_state text;
  v_msg text;
  v_expense_cat uuid;
  v_income_cat uuid;
  n integer;
begin
  select id into v_expense_cat
  from public.categories
  where user_id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'
    and is_default and name = 'Transporte';
  select id into v_income_cat
  from public.categories
  where user_id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'
    and is_default and name = 'Sueldo';
  if v_expense_cat is null or v_income_cat is null then
    raise exception 'FAIL: expected default categories Transporte/Sueldo missing for A';
  end if;

  -- Segundo presupuesto general (A ya tiene uno sembrado) -> unique violation.
  blocked := false;
  begin
    insert into public.budgets (id, user_id, category_id, limit_amount)
    values ('a0000000-0000-4000-8000-0000000000f2',
            'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', null, 50.00);
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '23505' then
    raise exception 'FAIL: duplicate general budget not rejected by unique index (%)', coalesce(v_msg, 'inserted');
  end if;

  -- Primer presupuesto de categoría -> OK.
  insert into public.budgets (id, user_id, category_id, limit_amount)
  values ('a0000000-0000-4000-8000-0000000000f3',
          'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', v_expense_cat, 75.00);

  -- Segundo presupuesto de la misma categoría -> unique violation.
  blocked := false;
  begin
    insert into public.budgets (id, user_id, category_id, limit_amount)
    values ('a0000000-0000-4000-8000-0000000000f4',
            'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', v_expense_cat, 80.00);
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '23505' then
    raise exception 'FAIL: duplicate category budget not rejected by unique index (%)', coalesce(v_msg, 'inserted');
  end if;

  -- Presupuesto sobre categoría de ingreso -> RLS lo rechaza.
  blocked := false;
  begin
    insert into public.budgets (id, user_id, category_id, limit_amount)
    values ('a0000000-0000-4000-8000-0000000000f5',
            'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', v_income_cat, 90.00);
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '42501' then
    raise exception 'FAIL: budget on income category not rejected by RLS (%)', coalesce(v_msg, 'inserted');
  end if;

  select count(*) into n
  from public.budgets
  where user_id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa' and category_id is null;
  if n <> 1 then raise exception 'FAIL: expected 1 general budget for A, got %', n; end if;

  select count(*) into n
  from public.budgets
  where user_id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa' and category_id = v_expense_cat;
  if n <> 1 then raise exception 'FAIL: expected 1 budget for Transporte, got %', n; end if;

  select count(*) into n
  from public.budgets
  where user_id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa' and category_id = v_income_cat;
  if n <> 0 then raise exception 'FAIL: income-category budget exists (% rows)', n; end if;

  raise notice 'PASS: budget uniqueness (general and per-category) and income-category rejection';
end;
$$;

-- ---------------------------------------------------------------------------
-- 5. Pruebas de cliente autenticado como usuario B (simetría de aislamiento)
-- ---------------------------------------------------------------------------

reset role;
select set_config('request.jwt.claim.sub', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', false);
set role authenticated;

do $$
declare
  n integer;
  blocked boolean;
  v_state text;
  v_msg text;
begin
  select count(*) into n from public.accounts where user_id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
  if n <> 0 then raise exception 'FAIL: B sees % A accounts', n; end if;
  select count(*) into n from public.categories where user_id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
  if n <> 0 then raise exception 'FAIL: B sees % A categories', n; end if;
  select count(*) into n from public.movements where user_id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
  if n <> 0 then raise exception 'FAIL: B sees % A movements', n; end if;
  select count(*) into n from public.budgets where user_id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
  if n <> 0 then raise exception 'FAIL: B sees % A budgets', n; end if;
  select count(*) into n from public.savings_goals where user_id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
  if n <> 0 then raise exception 'FAIL: B sees % A savings_goals', n; end if;

  update public.accounts set name = 'Hacked' where id = 'a0000000-0000-4000-8000-000000000001';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: B updated % A accounts', n; end if;
  delete from public.accounts where id = 'a0000000-0000-4000-8000-000000000001';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: B deleted % A accounts', n; end if;

  update public.categories set name = 'Hacked' where id = 'a0000000-0000-4000-8000-000000000002';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: B updated % A categories', n; end if;
  delete from public.categories where id = 'a0000000-0000-4000-8000-000000000002';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: B deleted % A categories', n; end if;

  update public.movements set description = 'Hacked' where id = 'a0000000-0000-4000-8000-000000000003';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: B updated % A movements', n; end if;
  delete from public.movements where id = 'a0000000-0000-4000-8000-000000000003';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: B deleted % A movements', n; end if;

  update public.budgets set limit_amount = 999.00 where id = 'a0000000-0000-4000-8000-000000000004';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: B updated % A budgets', n; end if;
  delete from public.budgets where id = 'a0000000-0000-4000-8000-000000000004';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: B deleted % A budgets', n; end if;

  update public.savings_goals set name = 'Hacked' where id = 'a0000000-0000-4000-8000-000000000005';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: B updated % A savings_goals', n; end if;
  delete from public.savings_goals where id = 'a0000000-0000-4000-8000-000000000005';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: B deleted % A savings_goals', n; end if;

  -- Inserciones cruzadas de B hacia A en las cinco tablas.
  blocked := false;
  begin
    insert into public.accounts (user_id, name)
    values ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', 'Cross B account');
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '42501' then
    raise exception 'FAIL: B cross-user account insert not blocked (%)', coalesce(v_msg, 'inserted');
  end if;

  blocked := false;
  begin
    insert into public.categories (user_id, name, type, icon_key, colour, is_default)
    values ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', 'Cross B cat', 'expense', 'OTHER', 1, false);
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '42501' then
    raise exception 'FAIL: B cross-user category insert not blocked (%)', coalesce(v_msg, 'inserted');
  end if;

  blocked := false;
  begin
    insert into public.movements (user_id, account_id, category_id, amount, type)
    values ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
            'a0000000-0000-4000-8000-000000000001',
            'a0000000-0000-4000-8000-000000000002',
            1.00, 'expense');
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '42501' then
    raise exception 'FAIL: B cross-user movement insert not blocked (%)', coalesce(v_msg, 'inserted');
  end if;

  blocked := false;
  begin
    insert into public.budgets (user_id, category_id, limit_amount)
    values ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', null, 1.00);
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '42501' then
    raise exception 'FAIL: B cross-user budget insert not blocked (%)', coalesce(v_msg, 'inserted');
  end if;

  blocked := false;
  begin
    insert into public.savings_goals (user_id, name, target_amount)
    values ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', 'Cross B goal', 1.00);
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '42501' then
    raise exception 'FAIL: B cross-user savings_goal insert not blocked (%)', coalesce(v_msg, 'inserted');
  end if;

  raise notice 'PASS: user B isolation on SELECT/UPDATE/DELETE/INSERT across all five tables';
end;
$$;

-- ---------------------------------------------------------------------------
-- 6. anon no ve nada y no puede escribir
-- ---------------------------------------------------------------------------

reset role;
select set_config('request.jwt.claim.sub', '', false);
set role anon;

do $$
declare
  n integer;
  blocked boolean;
  v_state text;
  v_msg text;
begin
  select count(*) into n from public.accounts;
  if n <> 0 then raise exception 'FAIL: anon sees % accounts', n; end if;
  select count(*) into n from public.categories;
  if n <> 0 then raise exception 'FAIL: anon sees % categories', n; end if;
  select count(*) into n from public.movements;
  if n <> 0 then raise exception 'FAIL: anon sees % movements', n; end if;
  select count(*) into n from public.budgets;
  if n <> 0 then raise exception 'FAIL: anon sees % budgets', n; end if;
  select count(*) into n from public.savings_goals;
  if n <> 0 then raise exception 'FAIL: anon sees % savings_goals', n; end if;

  blocked := false;
  begin
    insert into public.accounts (user_id, name)
    values ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', 'Anon account');
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '42501' then
    raise exception 'FAIL: anon account insert not blocked (%)', coalesce(v_msg, 'inserted');
  end if;

  blocked := false;
  begin
    insert into public.categories (user_id, name, type, icon_key, colour, is_default)
    values ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', 'Anon cat', 'expense', 'OTHER', 1, false);
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '42501' then
    raise exception 'FAIL: anon category insert not blocked (%)', coalesce(v_msg, 'inserted');
  end if;

  blocked := false;
  begin
    insert into public.movements (user_id, account_id, category_id, amount, type)
    values ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
            'a0000000-0000-4000-8000-000000000001',
            'a0000000-0000-4000-8000-000000000002',
            1.00, 'expense');
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '42501' then
    raise exception 'FAIL: anon movement insert not blocked (%)', coalesce(v_msg, 'inserted');
  end if;

  blocked := false;
  begin
    insert into public.budgets (user_id, category_id, limit_amount)
    values ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', null, 1.00);
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '42501' then
    raise exception 'FAIL: anon budget insert not blocked (%)', coalesce(v_msg, 'inserted');
  end if;

  blocked := false;
  begin
    insert into public.savings_goals (user_id, name, target_amount)
    values ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', 'Anon goal', 1.00);
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '42501' then
    raise exception 'FAIL: anon savings_goal insert not blocked (%)', coalesce(v_msg, 'inserted');
  end if;

  update public.accounts set name = 'Anon hacked' where id = 'a0000000-0000-4000-8000-000000000001';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: anon updated % accounts', n; end if;
  delete from public.accounts where id = 'a0000000-0000-4000-8000-000000000001';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: anon deleted % accounts', n; end if;

  update public.categories set name = 'Anon hacked' where id = 'a0000000-0000-4000-8000-000000000002';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: anon updated % categories', n; end if;
  delete from public.categories where id = 'a0000000-0000-4000-8000-000000000002';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: anon deleted % categories', n; end if;

  update public.movements set description = 'Anon hacked' where id = 'a0000000-0000-4000-8000-000000000003';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: anon updated % movements', n; end if;
  delete from public.movements where id = 'a0000000-0000-4000-8000-000000000003';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: anon deleted % movements', n; end if;

  update public.budgets set limit_amount = 1.00 where id = 'a0000000-0000-4000-8000-000000000004';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: anon updated % budgets', n; end if;
  delete from public.budgets where id = 'a0000000-0000-4000-8000-000000000004';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: anon deleted % budgets', n; end if;

  update public.savings_goals set name = 'Anon hacked' where id = 'a0000000-0000-4000-8000-000000000005';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: anon updated % savings_goals', n; end if;
  delete from public.savings_goals where id = 'a0000000-0000-4000-8000-000000000005';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: anon deleted % savings_goals', n; end if;

  raise notice 'PASS: anon sees nothing and cannot write on all five tables';
end;
$$;

-- ---------------------------------------------------------------------------
-- 7. EXECUTE revocado en las funciones de siembra para
--    anon / authenticated / service_role
-- ---------------------------------------------------------------------------

reset role;
do $$
begin
  if has_function_privilege('anon', 'public.seed_default_categories(uuid)', 'EXECUTE') then
    raise exception 'FAIL: anon has EXECUTE on seed_default_categories(uuid)';
  end if;
  if has_function_privilege('authenticated', 'public.seed_default_categories(uuid)', 'EXECUTE') then
    raise exception 'FAIL: authenticated has EXECUTE on seed_default_categories(uuid)';
  end if;
  if has_function_privilege('service_role', 'public.seed_default_categories(uuid)', 'EXECUTE') then
    raise exception 'FAIL: service_role has EXECUTE on seed_default_categories(uuid)';
  end if;
  if has_function_privilege('anon', 'public.seed_default_categories_on_signup()', 'EXECUTE') then
    raise exception 'FAIL: anon has EXECUTE on seed_default_categories_on_signup()';
  end if;
  if has_function_privilege('authenticated', 'public.seed_default_categories_on_signup()', 'EXECUTE') then
    raise exception 'FAIL: authenticated has EXECUTE on seed_default_categories_on_signup()';
  end if;
  if has_function_privilege('service_role', 'public.seed_default_categories_on_signup()', 'EXECUTE') then
    raise exception 'FAIL: service_role has EXECUTE on seed_default_categories_on_signup()';
  end if;
  raise notice 'PASS: anon/authenticated/service_role lack EXECUTE on seeding functions';
end;
$$;

-- Intento real de EXECUTE como authenticated.
select set_config('request.jwt.claim.sub', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', false);
set role authenticated;
do $$
declare
  blocked boolean := false;
  v_state text;
  v_msg text;
begin
  begin
    perform public.seed_default_categories('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa');
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '42501' then
    raise exception 'FAIL: authenticated executed seed_default_categories (%)', coalesce(v_msg, 'executed');
  end if;
  raise notice 'PASS: authenticated cannot invoke seed_default_categories directly';
end;
$$;

-- Intento real de EXECUTE como service_role.
reset role;
select set_config('request.jwt.claim.sub', '', false);
set role service_role;
do $$
declare
  blocked boolean := false;
  v_state text;
  v_msg text;
begin
  begin
    perform public.seed_default_categories('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa');
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm; blocked := true;
  end;
  if not blocked or v_state <> '42501' then
    raise exception 'FAIL: service_role executed seed_default_categories (%)', coalesce(v_msg, 'executed');
  end if;
  raise notice 'PASS: service_role cannot invoke seed_default_categories directly';
end;
$$;

-- ---------------------------------------------------------------------------
-- 8. Integridad final como postgres: ninguna mutación cruzada ni de defaults
--    quedó aplicada y la siembra sigue intacta.
-- ---------------------------------------------------------------------------

reset role;
select set_config('request.jwt.claim.sub', '', false);

do $$
declare
  n integer;
begin
  -- Filas sembradas de B intactas tras los ataques de A.
  select count(*) into n from public.accounts
  where id = 'b0000000-0000-4000-8000-000000000001'
    and user_id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb' and name = 'Cuenta B';
  if n <> 1 then raise exception 'FAIL: B account altered or missing'; end if;

  select count(*) into n from public.categories
  where id = 'b0000000-0000-4000-8000-000000000002'
    and user_id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb'
    and name = 'Personal B' and type = 'expense' and is_default = false;
  if n <> 1 then raise exception 'FAIL: B category altered or missing'; end if;

  select count(*) into n from public.movements
  where id = 'b0000000-0000-4000-8000-000000000003'
    and user_id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb'
    and description = 'Mov B' and type = 'expense';
  if n <> 1 then raise exception 'FAIL: B movement altered or missing'; end if;

  select count(*) into n from public.budgets
  where id = 'b0000000-0000-4000-8000-000000000004'
    and user_id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb'
    and limit_amount = 200.00 and category_id is null;
  if n <> 1 then raise exception 'FAIL: B budget altered or missing'; end if;

  select count(*) into n from public.savings_goals
  where id = 'b0000000-0000-4000-8000-000000000005'
    and user_id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb'
    and name = 'Meta B' and target_amount = 1000.00;
  if n <> 1 then raise exception 'FAIL: B savings_goal altered or missing'; end if;

  -- Datos de A intactos (salvo las filas válidas agregadas a propósito).
  select count(*) into n from public.categories
  where user_id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'
    and is_default and name = 'Comida'
    and icon_key = 'FOOD' and colour = 4294288931 and type = 'expense';
  if n <> 1 then raise exception 'FAIL: default category Comida of A altered or missing'; end if;

  select count(*) into n from public.categories
  where user_id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa' and is_default;
  if n <> 13 then raise exception 'FAIL: A default category count changed to %', n; end if;

  select count(*) into n from public.categories
  where user_id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb' and is_default;
  if n <> 13 then raise exception 'FAIL: B default category count changed to %', n; end if;

  select count(*) into n from public.categories
  where user_id = 'cccccccc-cccc-4ccc-8ccc-cccccccccccc' and is_default;
  if n <> 13 then raise exception 'FAIL: C default category count changed to %', n; end if;

  select count(*) into n from public.movements
  where id = 'a0000000-0000-4000-8000-000000000003' and type = 'expense';
  if n <> 1 then raise exception 'FAIL: A movement type unexpectedly changed'; end if;

  -- No hay filas cruzadas agregadas a B.
  select count(*) into n from public.accounts
  where user_id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
  if n <> 1 then raise exception 'FAIL: B accounts count expected 1, got %', n; end if;
  select count(*) into n from public.categories
  where user_id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb' and not is_default;
  if n <> 1 then raise exception 'FAIL: B custom categories expected 1, got %', n; end if;
  select count(*) into n from public.movements
  where user_id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
  if n <> 1 then raise exception 'FAIL: B movements count expected 1, got %', n; end if;
  select count(*) into n from public.budgets
  where user_id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
  if n <> 1 then raise exception 'FAIL: B budgets count expected 1, got %', n; end if;
  select count(*) into n from public.savings_goals
  where user_id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
  if n <> 1 then raise exception 'FAIL: B savings_goals count expected 1, got %', n; end if;

  raise notice 'PASS: post-attack integrity and seed state preserved';
end;
$$;

\echo '=== ALL PARITY PROBE ASSERTIONS PASSED ==='
