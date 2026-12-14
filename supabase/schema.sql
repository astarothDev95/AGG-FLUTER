-- AGG — esquema remoto (Supabase) para la etapa F4.
--
-- Especificaciones que cubre: S3 (dos entidades maestras —accounts, categories— y
-- una transaccional —movements— relacionada con ambas) y S6 (servicio remoto
-- Supabase con esquema y RLS acotados al usuario autenticado).
-- Trazabilidad: `odd/tasks/agg-remote.md` (T1, S3, S6) y `docs/PLAN.md` secciones 4
-- y 6.
--
-- FORMA FINAL: este archivo es la referencia base del proyecto de Supabase
-- (accounts, categories, movements). La forma final del esquema —columnas nuevas
-- de categories y movements, tablas budgets y savings_goals, siembra de las 13
-- categorías por defecto por usuario, políticas RLS de select/insert/update/delete
-- y verificación— se define en la migración idempotente
-- `supabase/migrations/20261214_parity.sql`, que es la referencia de la forma final
-- y se aplica sobre estas tablas ya creadas. Este archivo no duplica la migración.
--
-- No se ejecutó contra ningún proyecto: no hay proyecto creado, ni credenciales, ni
-- conexión en esta etapa. Se aplica a mano en el editor SQL de Supabase cuando
-- exista proyecto; luego se ejecuta la migración de paridad una vez.
--
-- Alcance deliberado: sólo las columnas que S3 y `docs/PLAN.md` justifican, más
-- `created_at` y el dueño de cada fila. Las columnas y operaciones que la
-- especificación deja abiertas se listan como comentarios `PENDIENTE` al final de
-- cada tabla; la migración de paridad las resuelve para la forma final.
--
-- Todo dueño se compara contra `auth.uid()`, el identificador del usuario del JWT
-- de Supabase: la sesión se restaura desde almacenamiento seguro (S2) y el cliente
-- nunca decide el dueño de la fila.

-- ---------------------------------------------------------------------------
-- Entidades maestras
-- ---------------------------------------------------------------------------

-- Cuenta (entidad maestra 1). S3: la cuenta deja de ser un campo de texto del
-- movimiento para ser una entidad consultable.
create table if not exists public.accounts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  name text not null check (btrim(name) <> ''),
  created_at timestamptz not null default now()
  -- PENDIENTE (docs/PLAN.md, decisión 4): atributos adicionales de la cuenta
  -- (tipo, moneda, saldo inicial) no están definidos por la especificación.
);

-- Categoría (entidad maestra 2). Misma forma que `accounts`: S3 no distingue sus
-- atributos y `docs/PLAN.md` (decisión 4) deja esa decisión abierta.
create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  name text not null check (btrim(name) <> ''),
  created_at timestamptz not null default now()
  -- PENDIENTE (docs/PLAN.md, decisión 4): atributos adicionales de la categoría
  -- (color, tipo ingreso/egreso) no están definidos por la especificación.
);

-- ---------------------------------------------------------------------------
-- Entidad transaccional
-- ---------------------------------------------------------------------------

-- Movimiento (entidad transaccional). S3: relacionado con una cuenta y una
-- categoría existentes.
create table if not exists public.movements (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  account_id uuid not null references public.accounts (id) on delete restrict,
  category_id uuid not null references public.categories (id) on delete restrict,
  -- Importe en numeric(12,2), nunca en float/double: `float` no puede representar
  -- exactamente valores decimales, así que sumar y comparar importes acumula error
  -- (0.1 + 0.2 <> 0.3) y el valor guardado no es el registrado. `numeric` es
  -- decimal exacto con escala fija: 12 dígitos en total y 2 decimales, es decir
  -- hasta 9 999 999 999,99. La aplicación envía el importe como texto decimal con
  -- dos decimales para que el valor llegue sin redondeo intermedio.
  amount numeric(12, 2) not null check (amount > 0),
  -- Fecha del movimiento (el `date` del dominio, ver `docs/PLAN.md` sección 3).
  -- `timestamptz` conserva el instante real; el orden de la consulta es por esta
  -- columna.
  occurred_at timestamptz not null default now(),
  created_at timestamptz not null default now()
  -- PENDIENTE (docs/PLAN.md, decisión 5): moneda, tipo (ingreso/egreso) y nota del
  -- movimiento siguen sin definir; no se agregan hasta que se decidan.
);

-- ---------------------------------------------------------------------------
-- Índices sobre las columnas de dueño
-- ---------------------------------------------------------------------------

-- Toda consulta filtra por `user_id` (RLS lo agrega a cada sentencia), así que el
-- índice sobre el dueño es el que evita leer la tabla completa de otros usuarios.
create index if not exists accounts_user_id_idx on public.accounts (user_id);
create index if not exists categories_user_id_idx on public.categories (user_id);
create index if not exists movements_user_id_idx on public.movements (user_id);

-- ---------------------------------------------------------------------------
-- Row Level Security
-- ---------------------------------------------------------------------------
--
-- Sin políticas, RLS habilitado niega todo. Se habilitan sólo las operaciones que
-- S3 exige: consultar las dos maestras y registrar y consultar movimientos.
-- PENDIENTE: actualización y borrado de maestras y de movimientos quedan fuera de
-- esta etapa (S3: «las demás operaciones ... se definirán»); no se habilitan sin
-- decisión y sin pruebas que las cubran.

alter table public.accounts enable row level security;
alter table public.categories enable row level security;
alter table public.movements enable row level security;

-- `to authenticated`: `anon` (sin sesión) no tiene ninguna política y no ve nada,
-- que es la restricción de S2 («los datos protegidos solo serán accesibles a
-- usuarios autenticados»).
create policy accounts_select_own on public.accounts
  for select to authenticated
  using (user_id = auth.uid());

create policy accounts_insert_own on public.accounts
  for insert to authenticated
  with check (user_id = auth.uid());

create policy categories_select_own on public.categories
  for select to authenticated
  using (user_id = auth.uid());

create policy categories_insert_own on public.categories
  for insert to authenticated
  with check (user_id = auth.uid());

create policy movements_select_own on public.movements
  for select to authenticated
  using (user_id = auth.uid());

-- Un movimiento sólo puede referenciar una cuenta y una categoría del mismo
-- usuario: la clave foránea garantiza que existen, y estas condiciones garantizan
-- que son propias. Sin ellas, un cliente podría insertar un movimiento con
-- `account_id` de otro usuario y filtrar datos ajenos por la vía de la relación.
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
      where c.id = category_id and c.user_id = auth.uid()
    )
  );
