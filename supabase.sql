-- Horto Recanto da Fran — estrutura do banco no Supabase
-- Cole tudo no SQL Editor do projeto e clique em Run.
-- Antes de rodar, troque SEU-EMAIL@exemplo.com pelo e-mail do administrador.
-- Clientes (sem login) só leem o estoque; apenas o e-mail da tabela admins altera.

create table if not exists public.stock (
  id text primary key,
  data jsonb not null,
  updated_at timestamptz not null default now()
);

create table if not exists public.movs (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  data jsonb not null
);

create table if not exists public.admins (email text primary key);

create or replace function public.touch_updated_at() returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end $$;
drop trigger if exists stock_touch on public.stock;
create trigger stock_touch before update on public.stock for each row execute function public.touch_updated_at();

create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.admins where email = (auth.jwt()->>'email'))
$$;
grant execute on function public.is_admin() to anon, authenticated;

alter table public.stock enable row level security;
alter table public.movs enable row level security;
alter table public.admins enable row level security;

drop policy if exists "todos veem o estoque" on public.stock;
drop policy if exists "admin cria estoque" on public.stock;
drop policy if exists "admin altera estoque" on public.stock;
drop policy if exists "admin exclui estoque" on public.stock;
drop policy if exists "admin le movs" on public.movs;
drop policy if exists "admin registra movs" on public.movs;
drop policy if exists "admin ve o proprio registro" on public.admins;
create policy "todos veem o estoque" on public.stock for select to anon, authenticated using (true);
create policy "admin cria estoque" on public.stock for insert to authenticated with check (public.is_admin());
create policy "admin altera estoque" on public.stock for update to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "admin exclui estoque" on public.stock for delete to authenticated using (public.is_admin());
create policy "admin le movs" on public.movs for select to authenticated using (public.is_admin());
create policy "admin registra movs" on public.movs for insert to authenticated with check (public.is_admin());
create policy "admin ve o proprio registro" on public.admins for select to authenticated using (email = (auth.jwt()->>'email'));

grant usage on schema public to anon, authenticated;
grant select on public.stock to anon;
grant select, insert, update, delete on public.stock to authenticated;
grant select, insert on public.movs to authenticated;
grant select on public.admins to authenticated;

-- Atualização ao vivo para clientes e administrador
do $$ begin
  begin alter publication supabase_realtime add table public.stock; exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.movs; exception when duplicate_object then null; end;
end $$;

-- Administrador (troque o e-mail; para passar o horto a outra pessoa, mude esta linha)
insert into public.admins (email) values ('SEU-EMAIL@exemplo.com') on conflict (email) do nothing;

-- Estoque inicial de exemplo (166 plantas; unidades i = Inoã, b = Barroco, m = Carlos Marighella).
insert into public.stock (id, data) values
  ('jiboia', '{"q":{"i":5,"b":27,"m":30}}'),
  ('costela-de-adao', '{"q":{"i":3,"b":1,"m":3}}'),
  ('espada-sao-jorge', '{"q":{"i":20,"b":21,"m":32}}'),
  ('espada-santa-barbara', '{"q":{"i":20,"b":26,"m":35}}'),
  ('zamioculca', '{"q":{"i":4,"b":15,"m":8}}'),
  ('lirio-da-paz', '{"q":{"i":10,"b":2,"m":26}}'),
  ('samambaia', '{"q":{"i":5,"b":28,"m":1}}'),
  ('filodendro-brasil', '{"q":{"i":8,"b":15,"m":22}}'),
  ('pacova', '{"q":{"i":6,"b":23,"m":31}}'),
  ('guaimbe', '{"q":{"i":21,"b":24,"m":15}}'),
  ('anturio', '{"q":{"i":7,"b":5,"m":6}}'),
  ('maranta-pavao', '{"q":{"i":17,"b":14,"m":28}}'),
  ('calathea-zebrina', '{"q":{"i":12,"b":27,"m":15}}'),
  ('calathea-triostar', '{"q":{"i":5,"b":8,"m":20}}'),
  ('ficus-lyrata', '{"q":{"i":13,"b":17,"m":11}}'),
  ('falsa-seringueira', '{"q":{"i":15,"b":4,"m":26}}'),
  ('ficus-benjamina', '{"q":{"i":19,"b":7,"m":35}}'),
  ('aglaonema', '{"q":{"i":9,"b":28,"m":15}}'),
  ('comigo-ninguem-pode', '{"q":{"i":20,"b":8,"m":25}}'),
  ('peperomia', '{"q":{"i":0,"b":2,"m":5}}'),
  ('peperomia-melancia', '{"q":{"i":15,"b":1,"m":8}}'),
  ('pilea', '{"q":{"i":18,"b":17,"m":25}}'),
  ('hera', '{"q":{"i":13,"b":25,"m":16}}'),
  ('clorofito', '{"q":{"i":4,"b":22,"m":0}}'),
  ('dracena-marginata', '{"q":{"i":8,"b":5,"m":6}}'),
  ('pau-dagua', '{"q":{"i":8,"b":27,"m":12}}'),
  ('bambu-da-sorte', '{"q":{"i":13,"b":3,"m":36}}'),
  ('begonia-rex', '{"q":{"i":5,"b":3,"m":6}}'),
  ('begonia-maculata', '{"q":{"i":4,"b":8,"m":12}}'),
  ('singonio', '{"q":{"i":13,"b":6,"m":0}}'),
  ('fitonia', '{"q":{"i":20,"b":9,"m":20}}'),
  ('lambari', '{"q":{"i":13,"b":27,"m":16}}'),
  ('coracao-roxo', '{"q":{"i":3,"b":5,"m":16}}'),
  ('asplenio', '{"q":{"i":4,"b":20,"m":25}}'),
  ('avenca', '{"q":{"i":0,"b":16,"m":31}}'),
  ('chifre-de-veado', '{"q":{"i":18,"b":22,"m":21}}'),
  ('alocasia-amazonica', '{"q":{"i":20,"b":25,"m":15}}'),
  ('orelha-de-elefante', '{"q":{"i":14,"b":22,"m":5}}'),
  ('croton', '{"q":{"i":15,"b":11,"m":19}}'),
  ('hoya', '{"q":{"i":15,"b":29,"m":29}}'),
  ('ripsalis', '{"q":{"i":6,"b":8,"m":31}}'),
  ('cheflera', '{"q":{"i":14,"b":14,"m":29}}'),
  ('arvore-da-felicidade', '{"q":{"i":6,"b":30,"m":3}}'),
  ('dinheiro-em-penca', '{"q":{"i":1,"b":18,"m":15}}'),
  ('palmeira-rafis', '{"q":{"i":4,"b":10,"m":2}}'),
  ('areca-bambu', '{"q":{"i":6,"b":4,"m":1}}'),
  ('camedorea', '{"q":{"i":2,"b":12,"m":9}}'),
  ('palmeira-leque', '{"q":{"i":8,"b":6,"m":1}}'),
  ('fenix', '{"q":{"i":3,"b":12,"m":6}}'),
  ('palmeira-imperial', '{"q":{"i":4,"b":4,"m":10}}'),
  ('rabo-de-raposa', '{"q":{"i":6,"b":5,"m":2}}'),
  ('cica', '{"q":{"i":4,"b":5,"m":1}}'),
  ('orquidea-phalaenopsis', '{"q":{"i":1,"b":37,"m":31}}'),
  ('orquidea-dendrobium', '{"q":{"i":17,"b":26,"m":35}}'),
  ('orquidea-cattleya', '{"q":{"i":20,"b":23,"m":39}}'),
  ('orquidea-chuva-de-ouro', '{"q":{"i":13,"b":24,"m":20}}'),
  ('violeta-africana', '{"q":{"i":10,"b":33,"m":31}}'),
  ('kalanchoe', '{"q":{"i":12,"b":1,"m":29}}'),
  ('begonia-semperflorens', '{"q":{"i":27,"b":75,"m":25}}'),
  ('gerbera', '{"q":{"i":8,"b":20,"m":36}}'),
  ('crisantemo', '{"q":{"i":8,"b":38,"m":24}}'),
  ('azaleia', '{"q":{"i":26,"b":40,"m":42}}'),
  ('rosa-miniatura', '{"q":{"i":14,"b":15,"m":50}}'),
  ('roseira', '{"q":{"i":6,"b":38,"m":28}}'),
  ('hortensia', '{"q":{"i":13,"b":25,"m":25}}'),
  ('bromelia-guzmania', '{"q":{"i":3,"b":9,"m":18}}'),
  ('bromelia-imperial', '{"q":{"i":19,"b":6,"m":36}}'),
  ('bromelia-vriesea', '{"q":{"i":13,"b":31,"m":36}}'),
  ('lirio', '{"q":{"i":24,"b":6,"m":28}}'),
  ('amarilis', '{"q":{"i":3,"b":3,"m":3}}'),
  ('gardenia', '{"q":{"i":22,"b":25,"m":31}}'),
  ('primavera', '{"q":{"i":5,"b":2,"m":12}}'),
  ('hibisco', '{"q":{"i":8,"b":6,"m":25}}'),
  ('ixora', '{"q":{"i":8,"b":21,"m":22}}'),
  ('lavanda', '{"q":{"i":20,"b":11,"m":19}}'),
  ('petunia', '{"q":{"i":21,"b":28,"m":1}}'),
  ('maria-sem-vergonha', '{"q":{"i":3,"b":69,"m":25}}'),
  ('tagetes', '{"q":{"i":49,"b":61,"m":96}}'),
  ('amor-perfeito', '{"q":{"i":32,"b":76,"m":61}}'),
  ('boca-de-leao', '{"q":{"i":44,"b":72,"m":32}}'),
  ('geranio', '{"q":{"i":18,"b":16,"m":45}}'),
  ('vinca', '{"q":{"i":31,"b":3,"m":62}}'),
  ('onze-horas', '{"q":{"i":38,"b":1,"m":96}}'),
  ('agapanto', '{"q":{"i":24,"b":38,"m":35}}'),
  ('moreia', '{"q":{"i":11,"b":17,"m":26}}'),
  ('estrelitzia', '{"q":{"i":16,"b":38,"m":44}}'),
  ('heliconia', '{"q":{"i":28,"b":39,"m":20}}'),
  ('alpinia', '{"q":{"i":24,"b":36,"m":16}}'),
  ('jasmim-manga', '{"q":{"i":6,"b":8,"m":32}}'),
  ('manaca-de-cheiro', '{"q":{"i":8,"b":8,"m":11}}'),
  ('camelia', '{"q":{"i":23,"b":19,"m":39}}'),
  ('flor-de-maio', '{"q":{"i":13,"b":8,"m":40}}'),
  ('lisianthus', '{"q":{"i":22,"b":15,"m":26}}'),
  ('rosa-do-deserto', '{"q":{"i":1,"b":19,"m":44}}'),
  ('coroa-de-cristo', '{"q":{"i":10,"b":17,"m":26}}'),
  ('clivia', '{"q":{"i":24,"b":24,"m":1}}'),
  ('bico-de-papagaio', '{"q":{"i":40,"b":62,"m":69}}'),
  ('echeveria', '{"q":{"i":5,"b":11,"m":55}}'),
  ('planta-jade', '{"q":{"i":12,"b":17,"m":29}}'),
  ('babosa', '{"q":{"i":19,"b":37,"m":41}}'),
  ('haworthia', '{"q":{"i":22,"b":27,"m":15}}'),
  ('colar-de-perolas', '{"q":{"i":22,"b":26,"m":0}}'),
  ('rabo-de-burro', '{"q":{"i":20,"b":40,"m":8}}'),
  ('planta-fantasma', '{"q":{"i":17,"b":9,"m":46}}'),
  ('orelha-de-gato', '{"q":{"i":4,"b":44,"m":46}}'),
  ('agave', '{"q":{"i":10,"b":13,"m":14}}'),
  ('pata-de-elefante', '{"q":{"i":15,"b":23,"m":30}}'),
  ('mandacaru', '{"q":{"i":16,"b":44,"m":19}}'),
  ('orelha-de-coelho', '{"q":{"i":18,"b":38,"m":40}}'),
  ('mammillaria', '{"q":{"i":20,"b":37,"m":54}}'),
  ('cacto-bola', '{"q":{"i":14,"b":26,"m":50}}'),
  ('manjericao', '{"q":{"i":15,"b":66,"m":3}}'),
  ('alecrim', '{"q":{"i":49,"b":3,"m":75}}'),
  ('hortela', '{"q":{"i":42,"b":61,"m":2}}'),
  ('salsinha', '{"q":{"i":15,"b":58,"m":108}}'),
  ('cebolinha', '{"q":{"i":21,"b":54,"m":60}}'),
  ('tomilho', '{"q":{"i":18,"b":56,"m":38}}'),
  ('oregano', '{"q":{"i":29,"b":49,"m":81}}'),
  ('salvia', '{"q":{"i":25,"b":66,"m":35}}'),
  ('capim-limao', '{"q":{"i":61,"b":19,"m":62}}'),
  ('boldo', '{"q":{"i":53,"b":56,"m":92}}'),
  ('pimenta-dedo-de-moca', '{"q":{"i":31,"b":38,"m":25}}'),
  ('tomate-cereja', '{"q":{"i":38,"b":0,"m":3}}'),
  ('alface', '{"q":{"i":24,"b":63,"m":59}}'),
  ('rucula', '{"q":{"i":41,"b":2,"m":29}}'),
  ('morango', '{"q":{"i":18,"b":42,"m":24}}'),
  ('limao-taiti', '{"q":{"i":4,"b":8,"m":6}}'),
  ('jabuticabeira', '{"q":{"i":8,"b":3,"m":10}}'),
  ('pitangueira', '{"q":{"i":1,"b":13,"m":9}}'),
  ('acerola', '{"q":{"i":10,"b":11,"m":2}}'),
  ('amoreira', '{"q":{"i":6,"b":4,"m":8}}'),
  ('goiabeira', '{"q":{"i":4,"b":2,"m":12}}'),
  ('mangueira', '{"q":{"i":3,"b":1,"m":2}}'),
  ('bananeira', '{"q":{"i":6,"b":6,"m":4}}'),
  ('mexerica', '{"q":{"i":5,"b":7,"m":15}}'),
  ('roma', '{"q":{"i":1,"b":4,"m":2}}'),
  ('maracuja', '{"q":{"i":1,"b":11,"m":8}}'),
  ('buxinho', '{"q":{"i":2,"b":24,"m":36}}'),
  ('murta', '{"q":{"i":14,"b":28,"m":12}}'),
  ('pingo-de-ouro', '{"q":{"i":1,"b":10,"m":11}}'),
  ('tuia', '{"q":{"i":1,"b":28,"m":9}}'),
  ('podocarpo', '{"q":{"i":13,"b":8,"m":26}}'),
  ('clusia', '{"q":{"i":13,"b":27,"m":6}}'),
  ('cordiline', '{"q":{"i":21,"b":17,"m":2}}'),
  ('formio', '{"q":{"i":9,"b":25,"m":30}}'),
  ('ipe-amarelo', '{"q":{"i":10,"b":22,"m":6}}'),
  ('ipe-roxo', '{"q":{"i":4,"b":19,"m":24}}'),
  ('resede', '{"q":{"i":7,"b":20,"m":29}}'),
  ('pata-de-vaca', '{"q":{"i":17,"b":16,"m":36}}'),
  ('grama-esmeralda', '{"q":{"i":40,"b":0,"m":36}}'),
  ('grama-sao-carlos', '{"q":{"i":11,"b":25,"m":2}}'),
  ('grama-amendoim', '{"q":{"i":50,"b":23,"m":108}}'),
  ('grama-preta', '{"q":{"i":45,"b":81,"m":29}}'),
  ('aspargo-pendente', '{"q":{"i":34,"b":2,"m":111}}'),
  ('liriope', '{"q":{"i":1,"b":82,"m":1}}'),
  ('tumbergia-azul', '{"q":{"i":10,"b":7,"m":10}}'),
  ('sapatinho-de-judia', '{"q":{"i":4,"b":4,"m":0}}'),
  ('alamanda', '{"q":{"i":2,"b":9,"m":10}}'),
  ('jasmim-dos-poetas', '{"q":{"i":1,"b":12,"m":4}}'),
  ('unha-de-gato', '{"q":{"i":4,"b":6,"m":1}}'),
  ('lagrima-de-cristo', '{"q":{"i":7,"b":4,"m":3}}'),
  ('jasmim-estrela', '{"q":{"i":6,"b":3,"m":15}}'),
  ('papiro', '{"q":{"i":1,"b":9,"m":6}}'),
  ('ninfeia', '{"q":{"i":2,"b":9,"m":6}}'),
  ('dioneia', '{"q":{"i":0,"b":6,"m":8}}'),
  ('sarracenia', '{"q":{"i":2,"b":5,"m":10}}')
on conflict (id) do nothing;
